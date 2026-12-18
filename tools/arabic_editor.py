"""Windows EDIT handles bidirectional cursor positions, word selection and clipboard."""
import ctypes as ct
from ctypes import wintypes as w
import tkinter as tk

user = ct.WinDLL("user32", use_last_error=True)
gdi = ct.WinDLL("gdi32")


def api(func, result, *args):
    func.restype = result
    func.argtypes = args
    return func


create = api(user.CreateWindowExW, w.HWND, w.DWORD, w.LPCWSTR, w.LPCWSTR, w.DWORD,
             ct.c_int, ct.c_int, ct.c_int, ct.c_int, w.HWND, w.HMENU, w.HINSTANCE, w.LPVOID)
send = api(user.SendMessageW, ct.c_ssize_t, w.HWND, w.UINT, w.WPARAM, w.LPARAM)
move = api(user.MoveWindow, w.BOOL, w.HWND, ct.c_int, ct.c_int, ct.c_int, ct.c_int, w.BOOL)
create_font = api(gdi.CreateFontW, w.HANDLE, *([ct.c_int] * 5), *([w.DWORD] * 8), w.LPCWSTR)
delete = api(gdi.DeleteObject, w.BOOL, w.HANDLE)
current_focus = api(user.GetFocus, w.HWND)
focus = api(user.SetFocus, w.HWND, w.HWND)


class ArabicEditor(tk.Frame):
    def __init__(self, parent, *, lines=1, readonly=False):
        size = parent.winfo_pixels("12p")
        super().__init__(parent, height=size * (lines + 1), takefocus=True)
        # WS_EX_CLIENTEDGE | WS_EX_RTLREADING | WS_EX_RIGHT
        # WS_CHILD | WS_VISIBLE | WS_TABSTOP | ES_RIGHT
        style = 0x50010002
        self.multiline = lines > 1
        if self.multiline:
            # WS_VSCROLL | ES_WANTRETURN | ES_AUTOVSCROLL | ES_MULTILINE.
            # Deliberately omit ES_AUTOHSCROLL so long lines wrap.
            style |= 0x00201044
        else:
            style |= 0x80
        if readonly:
            style |= 0x800  # ES_READONLY
        self.handle = create(0x3200, "EDIT", "", style, 0, 0, 1, 1,
                             self.winfo_id(), None, None, None)
        if not self.handle:
            raise ct.WinError(ct.get_last_error())
        self.font = create_font(-size, 0, 0, 0, 400, 0, 0, 0, 1, 0, 0, 5, 0, "Segoe UI")
        self.send(0x30, self.font or 0, 1)  # WM_SETFONT
        self.bind("<Configure>", lambda e: move(self.handle, 0, 0, e.width, e.height, True))
        self.bind("<FocusIn>", lambda _: focus(self.handle))
        self.bind("<Destroy>", lambda _: delete(self.font))

    def return_keyboard(self, event):
        # Tk focus_set alone cannot reclaim the keyboard from a foreign HWND.
        if current_focus() == self.handle:
            event.widget.focus_force()

    def send(self, message, first, second):
        return send(self.handle, message, first, second)

    def set(self, value):
        if self.multiline:
            value = value.replace("\r\n", "\n").replace("\n", "\r\n")
        text = ct.create_unicode_buffer(value)
        self.send(0x0C, 0, ct.addressof(text))  # WM_SETTEXT
        self.send(0xB1, 0, 0)  # start at the right edge

    def get(self):
        count = self.send(0x0E, 0, 0) + 1
        text = ct.create_unicode_buffer(count)
        self.send(0x0D, count, ct.addressof(text))
        return text.value.replace("\r\n", "\n") if self.multiline else text.value
