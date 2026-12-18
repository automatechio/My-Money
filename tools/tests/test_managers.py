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
    @unittest.skipUnless(sys.platform == "win32", "Windows Arabic editor")
    def test_select_arabic_word_and_save(self):
        import ctypes as ct
        root = managers.tk.Tk()
        self.addCleanup(root.destroy)
        root.geometry("840x560+3000+3000")
        with tempfile.TemporaryDirectory() as tmp, patch.object(
            managers, "OUTPUT", Path(tmp) / "labels.dart"
        ), patch.object(managers, "catalog", return_value={"Balance": "رصيد المحفظة ٢٥ EGP"}):
            managers.OUTPUT.write_text(managers.generate([{}, {}]), encoding="utf8")
            table, editor, save = managers.translations(root)
            table.selection_set("Balance")
            root.update()
            def x(index):
                return editor.send(0xD6, index, 0) & 0xffff  # EM_POSFROMCHAR
            self.assertGreater(x(0), x(3))
            editor.send(0x203, 1, (10 << 16) | x(8))  # double-click inside المحفظة
            editor.send(0x202, 0, (10 << 16) | x(8))
            selection = editor.send(0xB0, 0, 0)  # EM_GETSEL
            start, end = selection & 0xffff, selection >> 16
            word = editor.get()[start:end]
            self.assertEqual(word.rstrip(), "المحفظة")
            replacement = ct.create_unicode_buffer("الحساب" + word[len(word.rstrip()):])
            editor.send(0xC2, 1, ct.addressof(replacement))  # EM_REPLACESEL
            save()
            labels = managers.overrides(managers.OUTPUT.read_text(encoding="utf8"))
            self.assertEqual(labels, [{}, {"Balance": "رصيد الحساب ٢٥ EGP"}])
            save(True)
            self.assertEqual(editor.get(), "رصيد المحفظة ٢٥ EGP")
            root.geometry("590x480+3000+3000")
            root.update()
            # Drag from the first letter to the following space in RTL order.
            begin, finish = (10 << 16) | (x(5) - 1), (10 << 16) | (x(12) - 1)
            editor.send(0x201, 1, begin)
            editor.send(0x200, 1, finish)
            editor.send(0x202, 0, finish)
            for char in "البنك":
                editor.send(0x102, ord(char), 0)
            self.assertEqual(editor.get(), "رصيد البنك ٢٥ EGP")
            editor.send(0x102, 1, 0)  # Ctrl+A
            self.assertEqual(editor.send(0xB0, 0, 0), len(editor.get()) << 16)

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
