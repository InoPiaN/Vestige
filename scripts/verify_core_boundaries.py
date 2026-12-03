"""Check literal Core resource dependencies without importing gameplay content.
Dynamic paths, Callable injection and shared Dictionary mutation require review.
"""
import argparse
import json
import pathlib
import re

RESOURCE = re.compile(r'''["'](res://[^"']+)["']''')
RELATIVE_SCRIPT = re.compile(r'''(?:preload|load)\s*\(\s*["'](?!res://)([^"']+\.gd)["']\s*\)''')

def inspect(project):
    project = pathlib.Path(project).resolve()
    core = project / 'core'
    errors, edges = [], []
    scripts = sorted(core.rglob('*.gd'))
    if not scripts:
        errors.append('No Core scripts found')
    for script in scripts:
        # Explicitly a literal-reference gate, not a GDScript parser/type checker.
        code = '\n'.join(line for line in script.read_text().splitlines()
                         if not line.lstrip().startswith('#'))
        references = [(ref, project / ref[6:]) for ref in RESOURCE.findall(code)]
        references += [(ref, script.parent / ref) for ref in RELATIVE_SCRIPT.findall(code)]
        for ref, target in references:
            resolved = target.resolve()
            edges.append({'from':str(script.relative_to(project)), 'to':ref})
            if core not in resolved.parents:
                errors.append(str(script.relative_to(project)) + ': non-Core dependency ' + ref)
            elif not resolved.is_file():
                errors.append(str(script.relative_to(project)) + ': missing dependency ' + ref)
    return {'status':'FAIL' if errors else 'PASS', 'core_scripts':len(scripts),
            'literal_dependencies':edges, 'errors':errors,
            'limits':['dynamic resource paths', 'injected Callables', 'runtime shared state']}

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument('--project', default=str(pathlib.Path(__file__).resolve().parents[1]/'desktop'))
    args = parser.parse_args()
    report = inspect(args.project)
    print(json.dumps(report, indent=2))
    return 0 if report['status']=='PASS' else 1

if __name__ == '__main__':
    raise SystemExit(main())
