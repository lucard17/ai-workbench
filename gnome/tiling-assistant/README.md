# Tiling Assistant — three windows side by side (28.11.2026)

Stock GNOME only tiles windows to screen halves (`Super+←/→`). For three equal columns (handy on a wide monitor)
the Ubuntu extension **Tiling Assistant** is enabled (`tiling-assistant@ubuntu.com`, preinstalled in the system).

| What | Where |
| --- | --- |
| "3 columns" layout (each 1/3 wide) | `~/.config/tiling-assistant/layouts.json`, copy — `layouts.json` here |
| shortcut | `Super+Alt+C` (columns; on the Corne the digits are on a layer, 28.11) and `Super+Alt+3` = `gsettings set org.gnome.shell.extensions.tiling-assistant activate-layout0 "['<Super><Alt>3', '<Super><Alt>c']"` |

**How to use it.** `Super+Alt+3`: the extension highlights each screen third in turn and shows the window list. You pick
a window for each third.

**Pitfalls when enabling (28.11).** At first the extension got stuck in `ERROR` with «Extension point conflict: there is already a status
indicator for role tiling-assistant@ubuntu.com»: a panel icon remained from a previous run in the same login session.
Plain disable and enable don't fix it: after the error GNOME no longer tries to start the extension, and GNOME 50 has no
D-Bus ReloadExtension method. The fix — in Looking Glass (`Alt+F2` → `lg` → Evaluator):
```
Main.panel.statusArea['tiling-assistant@leleat-on-github'].destroy()
Main.extensionManager.reloadExtension(Main.extensionManager.lookup('tiling-assistant@ubuntu.com'))
```
Check: `gnome-extensions info tiling-assistant@ubuntu.com` → `State: ACTIVE`.

**🔴 UI freeze 28.11 10:42 → reboot.** After `reloadExtension` from Looking Glass at 10:33 the extension was left with
a broken window-group state: `TypeError: raisedWindowsTileGroup is undefined` in
`tilingWindowManager.js:506` (`updateTileGroup → raiseId`). The error repeated in a loop, 2.5M lines in the journal, and at 10:42
`too much recursion` hung gnome-shell. The fix: raising of window groups is switched off, `enable-raise-tile-group false`;
`disable-tile-groups` was already `true`. Layouts don't need it. **Do not restart the extension "live" via
`reloadExtension` anymore.** If the icon is stuck, better log out and back in.

**Rollback:** `gnome-extensions disable tiling-assistant@ubuntu.com`.
