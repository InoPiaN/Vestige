"""Execute engine validation and retain commands, exit codes, logs and renderer evidence."""
import argparse
import json
import os
from pathlib import Path
import subprocess
import time

parser = argparse.ArgumentParser()
parser.add_argument('--godot', required=True)
parser.add_argument('--melee-remaster', action='store_true', help='Include melee art routing and baseline comparison capture')
parser.add_argument('--walk-refinement', action='store_true', help='Include 02B subpose tests and isolated comparison capture')
parser.add_argument('--walk-remaster', action='store_true', help='Include walk candidate tests and real village motion capture')
parser.add_argument('--idle-remaster', action='store_true', help='Include idle candidate routing and comparison capture')
parser.add_argument('--output', type=Path, help='Separate evidence directory for a new QA iteration')
parser.add_argument('--only', nargs='+', default=[], help='Rerun named checks and retain the other measured results')
args = parser.parse_args()
root = Path(__file__).resolve().parents[1]
out = args.output.resolve() if args.output else root / 'artifacts/qa/dark-pixel-character'
out.mkdir(parents=True, exist_ok=True)
os.environ['VESTIGE_VISUAL_OUTPUT'] = str(out / 'rendered')
base = [args.godot, '--path', str(root / 'desktop')]
results = json.loads((out / 'engine-report.json').read_text()) if args.only and (out / 'engine-report.json').exists() else {}

def run(name, command, timeout=300):
    if args.only and name not in args.only:
        return
    start = time.monotonic()
    try:
        proc = subprocess.run(command, cwd=root, capture_output=True, text=True,
                              errors='replace', timeout=timeout)
        text = proc.stdout + proc.stderr
        code = proc.returncode
    except subprocess.TimeoutExpired as error:
        text = str(error)
        code = -1
    (out / (name + '.log')).write_text(text)
    unexpected_error = 'SCRIPT ERROR' in text or (name in ['import', 'capture', 'visual_character'] and 'ERROR:' in text)
    results[name] = {'status': 'PASS' if code == 0 and not unexpected_error else 'FAIL',
                     'code': code, 'seconds': round(time.monotonic()-start, 2),
                     'command': command, 'log': name + '.log', 'pass_markers': text.count('PASS:')}
    print(name, results[name]['status'], flush=True)
    (out / 'engine-report.json').write_text(json.dumps(results, indent=2))

run('import', base + ['--headless', '--editor', '--import', '--quit'])
# Editor import does not parse every unused test script. Check each explicitly.
parse = []
for path in (sorted((root / 'desktop').rglob('*.gd')) if not args.only or 'parse' in args.only else []):
    if '.godot' in path.parts:
        continue
    cmd = base + ['--headless', '--check-only', '--script', 'res://' + str(path.relative_to(root / 'desktop'))]
    try:
        p = subprocess.run(cmd, cwd=root, capture_output=True, text=True, timeout=30)
        log = p.stdout + p.stderr
        ok = p.returncode == 0 and 'SCRIPT ERROR' not in log
        parse.append({'file': str(path.relative_to(root)), 'status': 'PASS' if ok else 'FAIL', 'code': p.returncode})
        if not ok:
            (out / ('parse-' + path.name + '.log')).write_text(log)
    except subprocess.TimeoutExpired:
        parse.append({'file': str(path.relative_to(root)), 'status': 'FAIL', 'reason': 'timeout'})
if parse:
    (out / 'parse-report.json').write_text(json.dumps(parse, indent=2))
    print('PARSE', len(parse), 'FAIL', sum(x['status'] != 'PASS' for x in parse), flush=True)
for name in ['test_dark_pixel_animation', 'test_chapter1_placeholder_character_art']:
    run(name, base + ['--headless', '--script', 'res://tests/' + name + '.gd'])
if args.idle_remaster or args.walk_remaster or args.walk_refinement or args.melee_remaster:
    run('test_idle_remaster_art', base + ['--headless', '--script', 'res://tests/test_idle_remaster_art.gd'])
if args.walk_remaster or args.walk_refinement or args.melee_remaster:
    for name in ['test_walk_remaster_art', 'test_character_motion_refinement']:
        run(name, base + ['--headless', '--script', 'res://tests/' + name + '.gd'])
if args.melee_remaster:
    run('test_melee_remaster_art', base + ['--headless', '--script', 'res://tests/test_melee_remaster_art.gd'])
run('visual_character', base + ['--script', 'res://tests/visual_character.gd'])
capture = 'capture_melee_remaster' if args.melee_remaster else 'capture_walk_refinement' if args.walk_refinement else 'capture_walk_remaster' if args.walk_remaster else 'capture_idle_remaster' if args.idle_remaster else 'capture_dark_pixel'
run('capture', base + ['--script', 'res://tests/' + capture + '.gd'])
run('p1e', ['python3', 'scripts/run_p1e_qa.py', '--godot', args.godot,
            '--logs', str(out / 'p1e-final'), '--timeout', '300'], 400)
run('p1f', ['python3', 'scripts/run_p1f_enet.py', '--godot', args.godot,
            '--logs', str(out / 'p1f-final')], 180)
raise SystemExit(any(x['status'] != 'PASS' for x in results.values()) or any(x['status'] != 'PASS' for x in parse))
