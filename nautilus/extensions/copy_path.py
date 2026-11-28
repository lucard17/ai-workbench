# Nautilus extension: "Copy path" item right in the context menu (top level, not under Scripts).
# Copies full path(s) of selected files (one per line) or of the current folder (right-click on background).
# Needs python3-nautilus. Install: see nautilus/README.md in the ai-workbench repo
import subprocess
from urllib.parse import unquote, urlparse

from gi.repository import GObject, Nautilus


def _path(file_info):
    location = file_info.get_location()
    path = location.get_path() if location else None
    return path or unquote(urlparse(file_info.get_uri()).path)


def _copy(text):
    subprocess.run(["wl-copy"], input=text.encode(), check=False)


class CopyPathMenu(GObject.GObject, Nautilus.MenuProvider):
    def get_file_items(self, files):
        if not files:
            return []
        item = Nautilus.MenuItem(name="CopyPath::files", label="Copy path")
        item.connect("activate", lambda _i: _copy("\n".join(_path(f) for f in files)))
        return [item]

    def get_background_items(self, folder):
        item = Nautilus.MenuItem(name="CopyPath::folder", label="Copy folder path")
        item.connect("activate", lambda _i: _copy(_path(folder)))
        return [item]
