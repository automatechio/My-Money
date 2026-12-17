import hashlib
import json
from pathlib import Path
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import managers
import github_release as github
import release


class ManagersTest(unittest.TestCase):
    def test_labels(self):
        self.assertIn("Plan", managers.catalog())
        labels = [{"Plan": "It's $5"}, {"Plan": "خطة ٢"}]
        text = managers.generate(labels).replace("\n", "\r\n")
        self.assertEqual(managers.overrides(text), labels)
        self.assertEqual(len(managers.overrides(managers.OUTPUT.read_text(encoding="utf8"))), 2)

    def test_publish_with_aliases(self):
        uploaded = {}
        def fake(*args):
            if args[:3] == ("gh", "release", "view"):
                return json.dumps({"isDraft": True, "assets": list(uploaded.values())})
            if args[:3] == ("gh", "release", "upload"):
                path = Path(args[-2])
                uploaded[path.name] = dict(name=path.name, digest="sha256:" + hashlib.sha256(path.read_bytes()).hexdigest())
            return "revision" if args[1] == "rev-parse" else ""

        with tempfile.TemporaryDirectory() as tmp, patch.object(github, "run", fake), patch.object(github, "check_access"), patch.object(github, "release_for", return_value=None):
            folder = Path(tmp)
            name = release.apk_name("1.0.6", "arm64-v8a")
            self.assertEqual(name, "Rasid-1.0.6-Android-arm64-v8a.apk")
            (folder/name).write_bytes(b"sample")
            (folder/"SHA256SUMS.txt").write_bytes(b"checksums")
            github.publish(folder, "v1.0.6", "revision", "notes", {name: hashlib.sha256(b"sample").hexdigest()})
            self.assertEqual(uploaded[name]["digest"], uploaded["app-arm64-v8a-release.apk"]["digest"])
            self.assertEqual(len(uploaded), 3)
