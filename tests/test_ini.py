"""arma3_mcp.ini reading and token writing (server/src/arma3_mcp/ini.py)."""

import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "server" / "src"))

from arma3_mcp.ini import read_ini, write_new_token  # noqa: E402


class IniTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.path = Path(self.dir.name) / "arma3_mcp.ini"

    def tearDown(self):
        self.dir.cleanup()

    def test_reads_the_shipped_ini(self):
        values = read_ini(ROOT / "arma3_mcp.ini")
        self.assertEqual(values["host"], "127.0.0.1")
        self.assertEqual(values["port"], "9120")
        self.assertEqual(values["token"], "")

    def test_comments_and_unknown_keys(self):
        self.path.write_text("# token = no\nport = 9200 # comment\nother = 1\nnoequals\n", encoding="utf-8")
        self.assertEqual(read_ini(self.path), {"port": "9200"})

    def test_new_token_replaces_the_line(self):
        self.path.write_text("# header\ntoken =\nport = 9120\n", encoding="utf-8")
        token = write_new_token(self.path)
        self.assertGreaterEqual(len(token), 24)
        text = self.path.read_text(encoding="utf-8")
        self.assertIn(f"token = {token}", text)
        self.assertIn("# header", text)
        self.assertEqual(read_ini(self.path)["token"], token)
        self.assertEqual(text.count("token ="), 1)

    def test_new_token_adds_a_missing_line(self):
        self.path.write_text("port = 9120\n", encoding="utf-8")
        token = write_new_token(self.path)
        self.assertEqual(read_ini(self.path), {"port": "9120", "token": token})


if __name__ == "__main__":
    unittest.main()
