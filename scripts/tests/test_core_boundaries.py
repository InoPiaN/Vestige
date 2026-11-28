import importlib.util
import pathlib
import tempfile
import unittest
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

if __name__ == '__main__': unittest.main()
