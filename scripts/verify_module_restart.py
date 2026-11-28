"""Restart an isolated ENet module probe; never opens a production world file."""
import argparse,json,pathlib,subprocess,tempfile,time
p=argparse.ArgumentParser()
p.add_argument('--godot',required=True)
p.add_argument('--logs',required=True)
a=p.parse_args()
root=pathlib.Path(__file__).resolve().parents[1]
logs=pathlib.Path(a.logs);logs.mkdir(parents=True,exist_ok=True)
tmp=tempfile.TemporaryDirectory(prefix='vestige-module-restart-')
path=pathlib.Path(tmp.name)/'modules.json'
children=[];handles=[]
result={'status':'FAIL','checks':[]}
def start(name,args):
    f=(logs/(name+'.txt')).open('w');handles.append(f)
    proc=subprocess.Popen([a.godot,'--headless','--path',str(root/'desktop'),'--log-file',str(logs/(name+'-engine.txt')),'--script','tests/network_module_restart.gd','--']+args,cwd=root,stdout=f,stderr=subprocess.STDOUT)
    children.append(proc);return proc
def ready(name):
    deadline=time.monotonic()+10
    while time.monotonic()<deadline:
        if 'MODULE_SERVER_READY' in (logs/(name+'.txt')).read_text(): return
        time.sleep(.1)
    raise RuntimeError(name+' startup failed')
try:
    server=start('server-first',['--probe-server','--file='+str(path)])
    ready('server-first')
    assert start('client-first',['--phase=write']).wait(timeout=20)==0,'initial client failed'
    before=json.loads(path.read_text())
    assert before['modules']['test.observation']['processed_event_ids']==['one']
    server.kill();server.wait(timeout=5)
    result['checks'].append('acknowledged state saved before abrupt server termination')
    server=start('server-restarted',['--probe-server','--restore','--file='+str(path)])
    ready('server-restarted')
    assert start('client-reconnected',['--phase=restart']).wait(timeout=20)==0,'reconnected client failed'
    after=json.loads(path.read_text())['modules']['test.observation']
    assert after['state']['observed']==['first','second']
    assert after['processed_event_ids']==['one','two']
    result['checks'].append('fresh server restored state, rejected duplicate and committed new event')
    server.terminate();server.wait(timeout=5)
    for name in ['server-first','server-restarted','client-first','client-reconnected']:
        text=(logs/(name+'.txt')).read_text()
        assert 'SCRIPT ERROR' not in text and 'Unable to send packet' not in text, name+' engine error'
    result['status']='PASS'
except Exception as exc: result['error']=str(exc)
finally:
    for proc in children:
        if proc.poll() is None:
            proc.kill();proc.wait()
    for f in handles: f.close()
    tmp.cleanup()
    (logs/'report.json').write_text(json.dumps(result,indent=2))
    print(json.dumps(result))
raise SystemExit(0 if result['status']=='PASS' else 1)
