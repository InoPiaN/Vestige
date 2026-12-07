"""Isolated real server + two clients, restart/reconnect and successor-life probe."""
import argparse,json,os,subprocess,tempfile,time
from pathlib import Path
p=argparse.ArgumentParser();p.add_argument('--godot',required=True);p.add_argument('--logs',required=True);a=p.parse_args()
root=Path(__file__).resolve().parents[1];logs=Path(a.logs);logs.mkdir(parents=True,exist_ok=True)
report={'status':'FAIL','checks':{}}
with tempfile.TemporaryDirectory(prefix='vestige-story-game-',dir='/tmp') as tmp:
 base=[a.godot,'--headless','--path',str(root/'desktop'),'--script','res://tests/network_story_game.gd','--','--world-file='+tmp+'/world.json']
 env=os.environ.copy();env.update(HOME=tmp,XDG_DATA_HOME=tmp+'/data',XDG_CONFIG_HOME=tmp+'/config',XDG_CACHE_HOME=tmp+'/cache')
 children=[];handles=[]
 def launch(name,args):
  f=(logs/(name+'.txt')).open('w');handles.append(f)
  child=subprocess.Popen(base+args,cwd=root,env=env,stdout=f,stderr=subprocess.STDOUT);children.append(child);return child
 def collect(name,child):
  code=child.wait(timeout=45);output=(logs/(name+'.txt')).read_text()
  report['checks'][name]={'code':code,'pass':'STORY_GAME_ENET_PASS' in output,'errors':'ERROR:' in output}
 try:
  server=launch('server',['--fixture-server']);time.sleep(1.5)
  primary=launch('primary',[]);observer=launch('observer',['--observer'])
  collect('primary',primary);collect('observer',observer)
  server.terminate();server.wait(timeout=5)
  server=launch('server-restarted',['--fixture-server']);time.sleep(1.5)
  collect('reconnect',launch('reconnect',['--reconnect']))
  collect('reborn',launch('reborn',['--reborn']))
  server.terminate();server.wait(timeout=5)
  server=launch('server-product',['--fixture-server','--product-multiplayer']);time.sleep(1.5)
  collect('product-denied',launch('product-denied',['--denied']))
  report['server_errors']=any('ERROR:' in (logs/(n+'.txt')).read_text() for n in ['server','server-restarted','server-product'])
  if all(c['code']==0 and c['pass'] and not c['errors'] for c in report['checks'].values()) and not report['server_errors']:report['status']='PASS'
 except Exception as exc:report['error']=str(exc)
 finally:
  for c in children:
   if c.poll() is None:
    c.terminate()
    try:c.wait(timeout=5)
    except subprocess.TimeoutExpired:c.kill();c.wait()
  for f in handles:f.close()
(logs/'report.json').write_text(json.dumps(report,indent=2));print(json.dumps(report));raise SystemExit(report['status']!='PASS')
