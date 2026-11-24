"""Inject real server save failure; verify two peers and a late joiner receive recovery."""
import argparse,json,os,pathlib,subprocess,tempfile,time
p=argparse.ArgumentParser()
p.add_argument('--godot',required=True)
p.add_argument('--logs',required=True)
p.add_argument('--simultaneous',action='store_true')
p.add_argument('--disconnect-pending',action='store_true')
a=p.parse_args()
if a.disconnect_pending and not a.simultaneous: p.error('--disconnect-pending requires --simultaneous')
root=pathlib.Path(__file__).resolve().parents[1]
logs=pathlib.Path(a.logs);logs.mkdir(parents=True,exist_ok=True)
children=[];handles=[]
def start(name,args):
    f=(logs/(name+'.log')).open('w');handles.append(f)
    proc=subprocess.Popen([a.godot,'--headless','--path',str(root/'desktop'),'--log-file',str(logs/(name+'-engine.log'))]+args,cwd=root,stdout=f,stderr=subprocess.STDOUT)
    children.append(proc);return proc
def wait_for(name,marker,timeout=30):
    until=time.monotonic()+timeout
    while time.monotonic()<until:
        if marker in (logs/(name+'.log')).read_text(): return
        time.sleep(.1)
    raise RuntimeError(name+' missing '+marker)
result={'status':'FAIL','simultaneous':a.simultaneous,'disconnect_pending':a.disconnect_pending,'checks':[]}
try:
    with tempfile.TemporaryDirectory(prefix='vestige-save-net-') as directory:
        fixture=pathlib.Path(directory)/'world.json'
        control=pathlib.Path(directory)/'inspect'
        script=['--script','res://tests/network_save_status.gd','--']
        if a.disconnect_pending: script.append('--exit-on-failure')
        assert start('fixture',script+['--fixture='+str(fixture)]).wait(timeout=20)==0
        server=start('server',['--','--server','--world-file='+str(fixture)])
        wait_for('server','Vestige server ready')
        clients={}
        for who in ['a','b']:
            clients[who]=start(who,script+['--who='+who,'--control='+str(control)])
            wait_for(who,'SAVE_CLIENT_READY')
        original=fixture.read_bytes()
        pathlib.Path(str(fixture)+'.tmp').mkdir()
        control.touch()
        for who in ['a','b']: wait_for(who,'SAVE_FAILURE_RECEIVED')
        assert fixture.read_bytes()==original,'failed checkpoint changed primary'
        result['checks'].append('two peers notified; durable primary unchanged')
        clients['c']=start('c',script+['--who=c','--control='+str(control)])
        wait_for('c','SAVE_FAILURE_RECEIVED')
        result['checks'].append('late joiner notified of pending save')
        pathlib.Path(str(fixture)+'.tmp').rmdir()
        if not a.disconnect_pending:
            for who,proc in clients.items():
                wait_for(who,'SAVE_RECOVERY_RECEIVED')
                wait_for(who,'PASS: network save')
        if a.simultaneous:
            for who in clients: pathlib.Path(str(control)+'.exit-'+who).touch()
        for who,proc in clients.items():
            if not a.simultaneous: pathlib.Path(str(control)+'.exit-'+who).touch()
            assert proc.wait(timeout=10)==0, who+' client failed'
            if not a.simultaneous: time.sleep(.5)
        # Observe cleanup after all exits, not just the clients' pass markers.
        until=time.monotonic()+8
        while time.monotonic()<until:
            data=json.loads(fixture.read_text())
            if all(person['offline'] for person in data['people'].values()): break
            time.sleep(.1)
        assert all(person['offline'] for person in data['people'].values()), 'server did not persist all disconnects'
        data=json.loads(fixture.read_text())
        assert len(data['people']['a'*48]['story']['evidence'])==1
        assert data['version']==23
        result['checks'].append('disconnect checkpoint committed and all peers offline' if a.disconnect_pending else 'autosave recovery delivered to all peers; evidence preserved once in v23')
        rejoin=start('rejoin',script+['--who=a','--reconnect','--control='+str(control)])
        wait_for('rejoin','PASS: reconnect after concurrent disconnect')
        assert rejoin.wait(timeout=10)==0, 'rejoin failed'
        time.sleep(.5)
        result['checks'].append('same identity reconnect succeeds with evidence and clean session')
        server.terminate();server.wait(timeout=5)
        for name in ['a','b','c','rejoin','server']:
            text=(logs/(name+'.log')).read_text()
            assert 'SCRIPT ERROR' not in text and 'Invalid packet' not in text and 'Unable to send packet' not in text, name+' engine error'
        result['status']='PASS'
except Exception as exc:
    result['error']=str(exc)
finally:
    for proc in children:
        if proc.poll() is None:
            proc.terminate()
            try: proc.wait(timeout=5)
            except subprocess.TimeoutExpired: proc.kill();proc.wait()
    for f in handles: f.close()
    (logs/'report.json').write_text(json.dumps(result,indent=2))
    print(json.dumps(result))
raise SystemExit(0 if result['status']=='PASS' else 1)
