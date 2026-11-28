# Keyboard debugging on Ubuntu

A guide on how to see which keys and codes the keyboard actually sends. Useful when a shortcut "doesn't work" — you need to understand at which level the keypress gets lost: hardware → kernel → session (Wayland/X11) → application.

---

## 1. Which graphical session is running

This decides which tool to use:

```bash
echo $XDG_SESSION_TYPE
```

- `wayland` → use `wev`
- `x11` → use `xev`

Ubuntu 26.04 runs on Wayland by default.

---

## 2. `wev` — for Wayland

Install and run:

```bash
sudo apt install wev
wev -f wl_keyboard:key
```

A small window opens — the focus must be on it. You press a combo, and the terminal shows every event:

```
[wl_keyboard] key: serial: 15899; time: 7605249; key: 61; state: 1 (pressed)
              sym: slash        (47), utf8: ''
```

What the fields mean:
- `key: 61` — the physical keycode (the key's position on the keyboard, independent of layout)
- `sym: slash (47)` — keysym, the character after the layout is applied (47 = ASCII `/`)
- `state: 1` — press, `0` — release
- `utf8: ''` — empty for Ctrl-combos (Ctrl doesn't produce printable characters) — this is normal

If `wev` shows a correct `sym` — the system works correctly, the problem is higher in the stack (in the application).

---

## 3. `xev` — for X11

Stock, nothing to install:

```bash
xev -event keyboard
```

The output is longer, the key line is:

```
KeyPress event, ... keycode 61 (keysym 0x2f, slash), ...
```

The same fields as in `wev`, just a different format.

---

## 4. `evtest` — low-level reading of `/dev/input/event*`

When you need to see the events **before** Wayland/X11 process them (e.g. to check what the device itself sends):

```bash
sudo apt install evtest
sudo evtest
```

It shows a device list — you pick the keyboard's number. Then you see `EV_KEY` events in real time, with scancode and modifier state.

Useful to rule out hardware problems (stuck key, broken key).

---

## 5. `showkey` — the lowest level, for tty

Works **only in a plain tty** (`Ctrl+Alt+F3` to switch, `Ctrl+Alt+F2` back to graphics), not in a graphical terminal:

```bash
sudo showkey -a   # ASCII mode — what is sent to the shell
sudo showkey -s   # scancode mode — the raw code from the keyboard
```

Rarely used — usually `evtest` is enough.

---

## 6. Debugging shortcuts inside VSCode

VSCode has its own internal keymap, which may diverge from the system one. If `wev` shows the correct `sym` but the shortcut doesn't work in VSCode — the problem is in VSCode.

Enable keypress logging:

`Ctrl+Shift+P` → `Developer: Toggle Keyboard Shortcuts Troubleshooting`

Open `View → Output → Log (Window)`, press the combo, see a line like:

```
[KeybindingService]: / Received  keydown event - modifiers: [ctrl], code: Slash, keyCode: 191, key: /
[KeybindingService]: | Resolving ctrl+[Slash]
[KeybindingService]: \ From 8 keybinding entries, matched editor.action.commentLine, ..., source: built-in.
```

What to look at:
- `code: Slash, key: /` → VSCode sees the right key
- `From N keybinding entries, matched <command>` → which command won among N candidates
- `source: built-in` → VSCode default; `source: user` → your `keybindings.json`; `source: <extension-id>` → an extension

If the wrong command won — fix it in `~/.config/Code/User/keybindings.json` with an explicit override:

```json
{
    "key": "ctrl+/",
    "command": "editor.action.commentLine",
    "when": "editorTextFocus && !editorReadonly"
},
{
    "key": "ctrl+/",
    "command": "-editor.action.quickFix",
    "when": "editorHasCodeActionsProvider && textInputFocus && !editorReadonly"
}
```

The minus (`-`) before a command name — VSCode's syntax for **removing** a binding.

To find which extension registers its own binding:

```bash
for ext in ~/.vscode/extensions/*/package.json; do
  name=$(dirname "$ext" | xargs basename)
  matches=$(python3 -c "
import json
try:
  d=json.load(open('$ext'))
  for k in d.get('contributes',{}).get('keybindings',[]):
    if 'ctrl+/' in k.get('key','').lower():
      print(f\"  {k.get('command','')} when={k.get('when','')}\")
except: pass
")
  [ -n "$matches" ] && echo "=== $name ===" && echo "$matches"
done
```

---

## 7. Interception levels — where to look depending on the symptom

| Symptom | Where to look |
|---------|--------------|
| The key doesn't work anywhere at all | `evtest` — hardware/kernel |
| Works in tty, doesn't work in graphics | `wev`/`xev` — Wayland/X11 layout |
| Works in some apps, doesn't work in others | the app's internal logs (for VSCode — Troubleshooting) |
| System shortcuts (Super, screenshot) | `Settings → Keyboard → Keyboard Shortcuts` or `gsettings list-recursively org.gnome.settings-daemon.plugins.media-keys` |
| Input method (IBus/Fcitx) intercepts | `echo $GTK_IM_MODULE $QT_IM_MODULE $XMODIFIERS` |

---

## 8. Check GNOME system shortcuts

If you suspect GNOME grabs the combo before the app does:

```bash
gsettings list-recursively | grep -i "<Primary>slash"
```

`<Primary>` in gsettings = `Ctrl`. If it prints anything — that's it. The shortcut can be remapped in `Settings → Keyboard → Keyboard Shortcuts`.
