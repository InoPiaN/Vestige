import importlib.util
import pathlib
import tempfile
import unittest
import shutil
import subprocess
import sys
import os
spec = importlib.util.spec_from_file_location('boundaries', pathlib.Path(__file__).resolve().parents[1]/'verify_core_boundaries.py')
boundaries = importlib.util.module_from_spec(spec)
spec.loader.exec_module(boundaries)

class BoundaryTest(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.project = pathlib.Path(self.tmp.name)
        (self.project/'core').mkdir()
        (self.project/'core/base.gd').write_text('extends RefCounted\n')
    def tearDown(self): self.tmp.cleanup()
    def script(self,text): (self.project/'core/module.gd').write_text(text)
    def test_core_reference(self):
        self.script('extends "res://core/base.gd"\n')
        self.assertEqual(boundaries.inspect(self.project)['status'],'PASS')
    def test_content_reference(self):
        (self.project/'world.gd').write_text('extends RefCounted')
        self.script('const W = preload("res://world.gd")')
        self.assertEqual(boundaries.inspect(self.project)['status'],'FAIL')
    def test_relative_escape(self):
        self.script('const W = preload("../world.gd")')
        self.assertEqual(boundaries.inspect(self.project)['status'],'FAIL')
    def test_missing_dependency(self):
        self.script('const W = preload("res://core/missing.gd")')
        self.assertEqual(boundaries.inspect(self.project)['status'],'FAIL')
    def test_comment_not_dependency(self):
        self.script('# No preload("res://world.gd") here\nextends RefCounted')
        self.assertEqual(boundaries.inspect(self.project)['status'],'PASS')

    def test_nested_content_reference(self):
        nested = self.project/'core/nested'
        nested.mkdir()
        (nested/'feature.gd').write_text('const W = preload("res://world.gd")')
        self.assertEqual(boundaries.inspect(self.project)['status'], 'FAIL')

    def test_nested_core_reference(self):
        nested = self.project/'core/nested'
        nested.mkdir()
        (nested/'feature.gd').write_text('const Base = preload("../base.gd")')
        self.assertEqual(boundaries.inspect(self.project)['status'], 'PASS')

    def test_runner_blocks_before_godot(self):
        # Copy only tooling to a synthetic project; never touch a game save.
        repo = self.project/'fixture'
        scripts = repo/'scripts'
        scripts.mkdir(parents=True)
        core = repo/'desktop/core'
        core.mkdir(parents=True)
        (core/'bad.gd').write_text('const W = preload("res://world.gd")')
        source = pathlib.Path(__file__).resolve().parents[1]
        for name in ('verify_rules.py', 'verify_core_boundaries.py'):
            shutil.copyfile(source/name, scripts/name)
        env = os.environ.copy()
        env['GODOT_BIN'] = str(repo/'must-not-be-launched')
        result = subprocess.run([sys.executable, str(scripts/'verify_rules.py')],
                                capture_output=True, text=True, env=env, timeout=10)
        self.assertEqual(result.returncode, 1)
        self.assertIn('non-Core dependency', result.stdout)
        self.assertNotIn('ARTIFACTS', result.stdout)
        self.assertNotIn('Traceback', result.stderr)

if __name__ == '__main__': unittest.main()
