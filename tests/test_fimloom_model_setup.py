"""Offline tests for the one-time model import workflow; no model or GPU required."""
import os
from pathlib import Path
import subprocess
import tempfile
import unittest

SCRIPT = Path(__file__).resolve().parents[1] / "hosts/nixos/fimloom-model-setup.sh"
TAG = "qwen2.5-coder:7b-fimloom"


class ModelSetupTests(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.bin = self.root / "bin"
        self.bin.mkdir()
        self.home = self.root / "home with spaces"
        self.home.mkdir()
        self.gguf = self.home / ".local/share/fimloom/models/qwen2.5-coder-7b-q4_k_m.gguf"
        self.log = self.root / "log"
        self.log.touch()
        self.manifest = self.root / "Modelfile"
        self.env = dict(os.environ, HOME=str(self.home), LOG=str(self.log),
                        MANIFEST=str(self.manifest), PATH=f"{self.bin}:{os.environ['PATH']}")
        self.mock("ollama", r'''
printf 'ollama %s\n' "$1" >> "$LOG"
[[ "$OLLAMA_HOST" == http://127.0.0.1:11434 ]] || exit 1
if [[ "$1" == list && "${UNREACHABLE:-0}" == 1 ]]; then exit 1; fi
if [[ "$1" == create ]]; then
  [[ "$2" == qwen2.5-coder:7b-fimloom && "$3" == -f ]] || exit 1
  cp -- "$4" "$MANIFEST"
fi
''')
        self.mock("curl", r'''
echo curl >> "$LOG"
while [[ $# -gt 0 ]]; do
  if [[ "$1" == --output ]]; then printf mock > "$2"; exit 0; fi
  shift
done
exit 1
''')
        self.mock("sha256sum", r'''
echo verify >> "$LOG"
read -r hash file
[[ "$hash" == c1096c17c7f49aff6f82ec4b1ff36b87a52893a4a37e2cf644019e192930dcab ]] || exit 1
[[ -f "$file" && "${BAD_HASH:-0}" == 0 ]]
''')

    def mock(self, name, code):
        target = self.bin / name
        target.write_text("#!/usr/bin/env bash\nset -eu\n" + code)
        target.chmod(0o755)

    def run_setup(self, *args, **env):
        return subprocess.run(["bash", str(SCRIPT), *args], env=self.env | env,
                              capture_output=True, text=True)

    def test_download_and_register(self):
        result = self.run_setup()
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertTrue(self.gguf.is_file())
        self.assertFalse(self.gguf.with_suffix(".gguf.part").exists())
        self.assertEqual(self.log.read_text().splitlines(),
                         ["ollama list", "curl", "verify", "ollama create", "ollama show"])
        self.assertIn(f"FROM ./{self.gguf.name}", self.manifest.read_text())
        self.assertIn("<|fim_prefix|>{{ .Prompt }}<|fim_suffix|>{{ .Suffix }}<|fim_middle|>",
                      self.manifest.read_text())
        self.assertIn("PARAMETER num_ctx 8192", self.manifest.read_text())
        self.assertFalse(list(self.gguf.parent.glob("fimloom.Modelfile.*")))

    def test_existing_model_reused(self):
        self.gguf.parent.mkdir(parents=True)
        self.gguf.write_text("mock")
        result = self.run_setup(str(self.gguf))
        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn("curl", self.log.read_text())
        self.assertIn("ollama create", self.log.read_text())

    def test_bad_checksum_stops_without_import(self):
        result = self.run_setup(BAD_HASH="1")
        self.assertNotEqual(result.returncode, 0)
        self.assertFalse(self.gguf.exists())
        self.assertTrue(self.gguf.with_suffix(".gguf.part").is_file())
        self.assertNotIn("ollama create", self.log.read_text())

    def test_unreachable_daemon_stops_before_download(self):
        result = self.run_setup(UNREACHABLE="1")
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.log.read_text().splitlines(), ["ollama list"])


if __name__ == "__main__":
    unittest.main()
