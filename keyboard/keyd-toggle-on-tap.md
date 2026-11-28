# Layout switching by Ctrl+Shift tap via `keyd`

A guide on how to replace the stock xkb option `grp:ctrl_shift_toggle` with a chord through `keyd` — so that language switching fires **on press**, not on release, and works the same on X11 and Wayland.

See also [`language-settings.md`](./language-settings.md) — it describes the stock path via `gsettings` (no third-party tools). You only need `keyd` if the stock option feels laggy or unstable.

---

## 1. Why

The standard `grp:ctrl_shift_toggle` has three ailments:

1. **Fires on release, not on press** — ~50–100 ms pass between "pressed" and "switched", it feels like lag.
2. **The first toggle after login on GNOME Wayland often doesn't fire** — a known GNOME bug, fixed by re-writing `sources` in autostart.
3. **If you manage to press a third key along the way — the switch is cancelled**. This is by design (so as not to break `Ctrl+Shift+T`), but sometimes it gets in the way on quick taps.

`keyd` intercepts events at the `/dev/input/event*` level (i.e. **before** Wayland/X11/xkb), and in it you can describe a chord explicitly: "both keys pressed within an N ms window → send `Super+Space`". GNOME already understands `Super+Space` as `switch-input-source` — that's the link we use.

---

## 2. How this works

```
┌──────────────┐    leftCtrl+leftShift     ┌───────┐    Super+Space     ┌────────────┐
│   Keyboard   │ ─────────────────────────▶│ keyd  │ ──────────────────▶│   GNOME    │
│   (evdev)    │   (tap within 25 ms)      │       │                    │    switches│
└──────────────┘                           └───────┘                    │   layout   │
                                                                         └────────────┘
```

The key knob is `chord_timeout` (ms). This is the window within which both keys must get pressed for keyd to count it as a chord:

| `chord_timeout` | Behavior |
|---|---|
| 15–25 ms | Fires only on a deliberate tap of both fingers at once. `Ctrl+Shift+T` (keys pressed sequentially, ~50 ms) doesn't trigger the chord — normal shortcuts work. |
| 30–50 ms | Universal, but `Ctrl+Shift+T` starts getting caught as a chord sometimes → extra language switch. |
| 60+ ms | Most `Ctrl+Shift+...` shortcuts will break. Don't use. |

For a split keyboard where Ctrl and Shift sit on the homerow and get pressed simultaneously in one motion — set 25.

---

## 3. Installation

Via the script:

```bash
bash ai-workbench/keyboard/install-keyd.sh
```

The script:

1. Installs `keyd` (via `apt` or builds it from [rvaiya/keyd](https://github.com/rvaiya/keyd))
2. Backs up an existing `/etc/keyd/default.conf` (if there was one)
3. Puts our [`default.conf`](./default.conf) into `/etc/keyd/`
4. Resets `gsettings ... xkb-options` (so xkb doesn't duplicate the switching)
5. Enables and starts `systemctl enable --now keyd`
6. Duplicates all output into `install-keyd.log` next to itself

---

## 4. Config

The file [`default.conf`](./default.conf):

```ini
[ids]
*

[global]
chord_timeout = 25

[main]

[chord]
leftshift+leftcontrol = M-space
```

What it means:

- `[ids] *` — apply the config to all connected keyboards (including the external split).
- `[global] chord_timeout = 25` — the window for the chord (see the table above).
- `[chord] leftshift+leftcontrol = M-space` — when both keys are pressed within the `chord_timeout` window, `Super+Space` is sent. `M-` in keyd notation = Meta (Super).

After editing the config:

```bash
sudo systemctl reload keyd
```

`reload` is enough, no reboot needed.

---

## 5. Verification

```bash
# The service is running and not crashing
sudo systemctl status keyd

# Which keyboards keyd has captured (should be your split and/or the built-in one)
sudo journalctl -u keyd -n 30
```

Test scenario:

1. Open any text field (browser address bar, search in Settings).
2. Tap `leftCtrl+leftShift` — the layout indicator in the tray should switch `en ⇄ ru` instantly.
3. Press `Ctrl+Shift+T` (restore tab in the browser) — the closed tab should reopen, **without** a language switch. If it switches — lower `chord_timeout`.

---

## 6. Tuning for your keyboard

If 25 ms doesn't catch your tap — measure the real interval between pressing `Ctrl` and `Shift`:

```bash
sudo evtest
# pick your keyboard → tap Ctrl+Shift → watch the EV_KEY event timestamps
```

Take the spread between the `KEY_LEFTCTRL` and `KEY_LEFTSHIFT` events (in ms), add a 5 ms margin — that's your `chord_timeout`. Fix it in `/etc/keyd/default.conf` and `sudo systemctl reload keyd`.

---

## 7. Caveats

- **`keyd` runs as root** and listens on `/dev/input/event*`. If the config is broken — keyd may temporarily stop handling the keyboard. Fixed via `Ctrl+Alt+F3` (TTY) → `sudo systemctl stop keyd` → edit the config → `sudo systemctl start keyd`. That's why you should do the first start with an open ssh or a spare TTY.
- **During `apt upgrade` keyd may restart** and the keyboard "freezes" for a fraction of a second. Normal.
- **If both xkb `grp:ctrl_shift_toggle` and the keyd chord are set** — switching will be doubled (xkb on release + keyd on press). The script resets `xkb-options`, but if you set them back by hand later — you'll get a double toggle. Pick one.
- **`keyd` doesn't work in the virtual console (TTY)** — there the kernel's xkb mapping keeps working. For a language toggle in the TTY keyd isn't needed (there Cyrillic usually isn't even displayed without separate setup).

---

## 8. Rollback

To remove keyd entirely:

```bash
sudo systemctl disable --now keyd
sudo apt remove keyd                    # if installed from apt
# or: sudo make -C <repo> uninstall    # if built from source
sudo rm /etc/keyd/default.conf
```

To restore the stock xkb option:

```bash
gsettings set org.gnome.desktop.input-sources xkb-options "['grp:ctrl_shift_toggle']"
```

---

## Checklist

- [ ] `systemctl status keyd` — `active (running)`
- [ ] `gsettings get org.gnome.desktop.input-sources xkb-options` — empty (`@as []`)
- [ ] Tapping `leftCtrl+leftShift` in a text field switches the layout instantly
- [ ] `Ctrl+Shift+T` in the browser restores the tab **without** switching the language
- [ ] The file `install-keyd.log` next to the script — no errors at the end
