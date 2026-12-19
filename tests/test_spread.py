import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TOOL = ROOT / "bin" / "kitty-spread"


class SpreadTest(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.config = Path(temp.name)
        self.shaders = self.config / "shaders"
        self.shaders.mkdir()
        for preset in ROOT.glob("*/*.pipeline"):
            shutil.copy(preset, self.shaders)
        self.env = dict(os.environ, KITTY_CONFIG_DIRECTORY=str(self.config))

    def invoke(self, *args):
        return subprocess.run([TOOL, *args], env=self.env, capture_output=True, text=True)

    def test_every_preset_round_trip(self):
        presets = list(self.shaders.glob("*.pipeline"))
        self.assertEqual(len(presets), 12)
        for preset in presets:
            with self.subTest(preset=preset.stem):
                original = preset.read_text()
                for value in ("0.5", "1.75", "2.5", "1.0"):
                    result = self.invoke(preset.stem, value)
                    self.assertEqual(result.returncode, 0, result.stderr)
                    expected = original.replace("SPREAD = 1.0", "SPREAD = " + value)
                    self.assertEqual(preset.read_text(), expected)
                    self.assertIn("SPREAD = " + value, self.invoke(preset.stem).stdout)

    def test_rejects_invalid_values_and_paths(self):
        preset = self.shaders / "5d-space.pipeline"
        initial = preset.read_bytes()
        for value in ("0.49", "2.6", "inf", "nan", "x"):
            self.assertNotEqual(self.invoke("5d-space", value).returncode, 0)
        self.assertNotEqual(self.invoke("../shaders/5d-space", "2").returncode, 0)
        self.assertEqual(preset.read_bytes(), initial)

    def test_open_and_independent_settings(self):
        stub = self.config / "kitty"
        stub.write_text('#!/bin/sh\necho "$@"\n')
        stub.chmod(0o755)
        self.env["PATH"] = str(self.config) + os.pathsep + self.env["PATH"]
        result = self.invoke("5d-space", "2", "--open")
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertIn("-o custom_shaders=5d-space", result.stdout)
        self.assertIn("SPREAD = 1.0", self.invoke("gaussian-wave-soft").stdout)
