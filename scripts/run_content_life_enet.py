"""Real ENet life-transition fixture; all saves are isolated temporary files."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import tempfile
import time

p = argparse.ArgumentParser()
p.add_argument('--godot', required=True)
p.add_argument('--logs', required=True)
a = p.parse_args()
root = Path(__file__).resolve().parents[1]
logs = Path(a.logs)
logs.mkdir(parents=True, exist_ok=True)
report = {'status': 'FAIL', 'checks': {}}
with tempfile.TemporaryDirectory(prefix='vestige-life-enet-') as temp:
    base = [a.godot, '--headless', '--path', str(root/'desktop'), '--script',
            'res://tests/network_content_life.gd', '--', '--world-file='+temp+'/world.json',
            '--receipt='+temp+'/receipt.txt']
    server = None
    try:
        with (logs/'server.txt').open('w') as out:
            server = subprocess.Popen(base+['--fixture-server'], cwd=root, stdout=out, stderr=subprocess.STDOUT)
            time.sleep(1.5)
            if server.poll() is not None:
                raise RuntimeError('server startup failed')
            for name, args in [('initial', []), ('reconnect', ['--reconnect'])]:
                with (logs/(name+'.txt')).open('w') as dest:
                    result = subprocess.run(base+args, cwd=root, stdout=dest, stderr=subprocess.STDOUT, timeout=30)
                output = (logs/(name+'.txt')).read_text()
                report['checks'][name] = {'code': result.returncode, 'pass': 'LIFE_ENET_PASS' in output,
                                          'errors': 'SCRIPT ERROR' in output or 'ERROR:' in output}
                if result.returncode or not report['checks'][name]['pass']:
                    break
                time.sleep(1)
    except (RuntimeError, subprocess.TimeoutExpired) as exc:
        report['error'] = str(exc)
    finally:
        if server is not None:
            server.terminate()
            try: server.wait(timeout=5)
            except subprocess.TimeoutExpired: server.kill(); server.wait()
    server_text = (logs/'server.txt').read_text()
    report['server_errors'] = 'ERROR:' in server_text
    if len(report['checks']) == 2 and all(c['code']==0 and c['pass'] and not c['errors'] for c in report['checks'].values()) and not report['server_errors']:
        report['status'] = 'PASS'
(logs/'report.json').write_text(json.dumps(report, indent=2))
print(json.dumps(report))
raise SystemExit(0 if report['status']=='PASS' else 1)
