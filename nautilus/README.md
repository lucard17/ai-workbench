# Nautilus (the GNOME "Files" app) — "Copy path" in the right-click menu

## The main way — an extension (the item right in the menu)

`extensions/copy_path.py`: right-click a file → **Copy path**; right-click an empty spot in a folder → **Copy folder path**. Scripts always live in the "Scripts" submenu, so a top-level menu item needs an extension.

How it works: the `python3-nautilus` package teaches Nautilus to load Python extensions from `~/.local/share/nautilus-python/extensions/`; the extension adds a menu item and puts the path into `wl-copy`.

```bash
sudo apt-get install -y python3-nautilus      # once
ln -sfn "$PWD/nautilus/extensions/copy_path.py" ~/.local/share/nautilus-python/extensions/copy_path.py
nautilus -q                                   # restart Files
```

Rollback: `rm ~/.local/share/nautilus-python/extensions/copy_path.py` (and, if desired, `sudo apt remove python3-nautilus`).

Without the extension: select a file → `Ctrl+C` → paste into a terminal (`Ctrl+Shift+V`) — the path gets pasted. In Zed: right-click in the file panel → Copy Path / Copy Relative Path.

Along the way, Ghostty's own extension also started working (`/usr/share/nautilus-python/extensions/ghostty.py`, from the ghostty package) — an "Open in Ghostty" item.

A script (`~/.local/share/nautilus/scripts/`) was tried too, but scripts always sit in the "Scripts" submenu — removed 17.11.2026 in favor of the extension.
