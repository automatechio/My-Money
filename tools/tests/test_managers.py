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

    @unittest.skipUnless(sys.platform == "win32", "Windows keyboard focus")
    def test_click_english_after_native_arabic(self):
        import arabic_editor as native
        root = managers.tk.Tk()
        self.addCleanup(root.destroy)
        root.geometry("840x560+3000+3000")
        _, editor, _ = managers.translations(root)
        root.update()
        fields = [w for w in root.winfo_children() if isinstance(w, managers.ttk.Entry)]
        fields[-1].focus_force()
        root.update()
        for field in reversed(fields):
            native.focus(editor.handle)
            root.update()
            field.event_generate("<ButtonPress-1>", x=10, y=8)
            field.event_generate("<ButtonRelease-1>", x=10, y=8)
            root.update()
            self.assertEqual(root.focus_get(), field)
            self.assertEqual(native.current_focus(), root.winfo_id())
            native.send(native.current_focus(), 0x102, ord("x"), 1)  # WM_CHAR
            root.update()
            self.assertEqual(field.get(), "x")

    @unittest.skipUnless(sys.platform == "win32", "Native Windows release notes")
    def test_release_editor(self):
        import ctypes as ct
        import arabic_editor as native
        root = managers.tk.Tk()
        self.addCleanup(root.destroy)
        root.geometry("940x660+3000+3000")
        with tempfile.TemporaryDirectory() as tmp, patch.object(release, "OUT", Path(tmp)):
            folder = Path(tmp)/"v1.0.8"
            folder.mkdir()
            saved = "ملاحظات محفوظة\nنسخة 1.0.8"
            (folder/"release.json").write_text(json.dumps(dict(version="1.0.8", notes=saved)), encoding="utf8")
            editor, select, preview, run = managers.releases(root)
            legacy = next(w for panel in root.winfo_children() for w in panel.winfo_children()
                          if isinstance(w, managers.ttk.Checkbutton) and w.cget("text") == "Legacy compatibility")
            self.assertFalse(legacy.instate(["selected"]))
            root.update()
            native.focus(editor.handle)
            editor.set("تحسين الخطة الشهرية\nإصلاح EGP ٢٥")
            root.update()
            def pos(index):
                return editor.send(0xD6, index, 0)
            self.assertGreater(pos(0) & 65535, pos(3) & 65535)
            point = pos(8) + (5 << 16)
            editor.send(0x203, 1, point)
            editor.send(0x202, 0, point)
            selection = editor.send(0xB0, 0, 0)
            word = editor.get()[selection & 65535:selection >> 16]
            self.assertEqual(word.rstrip(), "الخطة")
            value = ct.create_unicode_buffer(word.replace("الخطة", "الميزانية"))
            editor.send(0xC2, 1, ct.addressof(value))
            self.assertEqual(editor.get(), "تحسين الميزانية الشهرية\nإصلاح EGP ٢٥")
            begin, end = pos(6) + (5 << 16) - 1, pos(15) + (5 << 16) - 1
            editor.send(0x201, 1, begin)
            editor.send(0x200, 1, end)
            editor.send(0x202, 0, end)
            for char in "الفروع":
                editor.send(0x102, ord(char), 1)
            self.assertEqual(editor.get(), "تحسين الفروع الشهرية\nإصلاح EGP ٢٥")
            editor.send(0x102, 1, 0)
            self.assertEqual(editor.send(0xB0, 0, 0) >> 16, len(editor.get()) + 1)
            for char in "- إصدار 1.0.10\r- تحديث عربي":
                editor.send(0x102, ord(char), 1)
            draft = "- إصدار 1.0.10\n- تحديث عربي"
            self.assertEqual(editor.get(), draft)
            preview()
            root.update()
            window = next(w for w in root.winfo_children() if isinstance(w, managers.tk.Toplevel))
            field = next(w for w in window.winfo_children() if isinstance(w, native.ArabicEditor))
            self.assertEqual(field.get(), saved)
            field.send(0x102, ord("x"), 1)
            self.assertEqual(field.get(), saved)
            window.destroy()
            self.assertEqual(editor.get(), draft)
            native.focus(editor.handle)
            select.event_generate("<ButtonPress-1>", x=8, y=8)
            select.event_generate("<ButtonRelease-1>", x=8, y=8)
            root.update()
            self.assertNotEqual(native.current_focus(), editor.handle)
            with patch.object(managers.messagebox, "showwarning") as warn, patch.object(
                    managers.messagebox, "askyesno", return_value=False) as ask:
                editor.set("ا" * 4001)
                run("prepare")
                warn.assert_called_once()
                ask.assert_not_called()
            self.assertEqual(managers.notes_length("١😀"), 3)
            editor.set(draft)
            with patch.object(managers.messagebox, "askyesno", return_value=True), patch.object(
                    managers.threading, "Thread") as thread, patch.object(managers.subprocess, "Popen") as proc:
                run("prepare")
                proc.return_value.__enter__.return_value.wait.return_value = 0
                thread.call_args.kwargs["target"]()
                self.assertEqual(proc.call_args.args[0][-2:], ["--prepare", "--notes=" + draft])
            root.update()
            self.assertEqual(editor.get(), draft)

    def test_labels(self):
        self.assertIn("Plan", managers.catalog())
        labels = [{"Plan": "It's $5"}, {"Plan": "خطة ٢"}]
        text = managers.generate(labels).replace("\n", "\r\n")
        self.assertEqual(managers.overrides(text), labels)
        self.assertEqual(len(managers.overrides(managers.OUTPUT.read_text(encoding="utf8"))), 2)

    def test_transition_release(self):
        self.assertEqual(release.next_version([(1,0,9)]), "1.1.0")
        self.assertEqual(release.next_version([(1,1,0)]), "1.1.1")
        for abi in release.ABIS:
            self.assertEqual(release.apk_name("1.1.0", abi), f"Rasid-1.1.0-Android-{abi}.apk")
            self.assertEqual(release.apk_name("1.1.1", abi), f"Rasidy-1.1.1-Android-{abi}.apk")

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
            files = {name: hashlib.sha256(b"sample").hexdigest()}
            github.publish(folder, "v1.0.6", "revision", "notes", files)
            self.assertEqual(set(uploaded), {name, "SHA256SUMS.txt", "update.json"})
            github.publish(folder, "v1.0.6", "revision", "notes", files, legacy=True)
            self.assertEqual(uploaded[name]["digest"], uploaded["app-arm64-v8a-release.apk"]["digest"])
            self.assertEqual(len(uploaded), 4)
            self.assertIn("update.json", uploaded)
            data = json.loads((folder/"update.json").read_text(encoding="utf8"))
            self.assertEqual(data["tag_name"], "v1.0.6")
            self.assertEqual(data["body"], "notes")
            self.assertFalse(data["draft"] or data["prerelease"])
            self.assertEqual(data["assets"], [dict(state="uploaded", size=6,
                digest=uploaded[name]["digest"],
                browser_download_url=f"https://github.com/{github.REPO}/releases/download/v1.0.6/{name}")])
            (folder/"update.json").write_text("broken")
            github.write_manifest(folder, "v1.0.6", "ملاحظات", {name:hashlib.sha256(b"sample").hexdigest()})
            self.assertEqual(json.loads((folder/"update.json").read_text(encoding="utf8"))["body"], "ملاحظات")
