# Language and keyboard settings on Ubuntu

The guide covers two common tasks after installing Ubuntu with a Russian locale:

1. How to keep English hints in CLI programs (nano, git, apt) while the GUI stays Russian
2. How to add a Russian layout and switch it: `Super+Space` (the GNOME default, nothing to set up) or `Ctrl+Shift` (like in Windows)

> ⚠️ The system language (`Settings → Region & Language`) and the keyboard layout language are **different things**. The first affects menu labels and program messages, the second — which character is typed when you press a key. Setting a Russian system language is not required even if your main working language is Russian.

---

## Part 1. English hints in CLI programs

### 1.1. How it works

CLI programs (nano, git, apt, systemctl, etc.) take the message language from the environment variables `$LANG`, `$LANGUAGE`, `$LC_MESSAGES`. When installed with a Russian locale, they are all set to `ru_RU.UTF-8`, hence Russian labels like `^O Записать` instead of `^O Write Out`.

To check the current values:

```bash
locale
```

### 1.2. Option A — nano only (minimal intervention)

In `~/.bashrc` add the line:

```bash
alias nano='LANGUAGE=en_US LC_ALL=C.UTF-8 nano'
```

Apply it:

```bash
source ~/.bashrc
```

Now the hints in nano's footer will be in English, while the system language stays Russian.

### 1.3. Option B — English in the whole terminal (recommended)

English in the CLI makes error messages easier to google: search engines find solutions better for English messages. Add to `~/.bashrc`:

```bash
export LANGUAGE=en_US
export LC_MESSAGES=C.UTF-8
```

Apply it:

```bash
source ~/.bashrc
```

The GUI (GNOME, KDE, file manager, browser) stays Russian — it reads the locale from the graphical session settings, not from `bashrc`.

To check that it worked:

```bash
nano --help | head -3        # should be an English help
LANG=ru_RU.UTF-8 nano --help # and this way — Russian again (one-off)
```

### 1.4. Rolling the whole system back to English (the brute-force option)

If you want the GUI in English too (sometimes simpler — less confusion with menu item names when reading guides):

```bash
sudo update-locale LANG=en_US.UTF-8 LANGUAGE=en_US LC_ALL=en_US.UTF-8
```

Reboot — `sudo reboot`. Regional settings (date format, currency, 12/24h) can stay Russian via `Settings → Region & Language → Formats: Russian`.

---

## Part 2. Adding a Russian layout and switching with Ctrl+Shift

> **Simplest: keep `Super+Space`.** GNOME switches layouts with `Super+Space` (Win+Space) out of the box — add the Russian layout (step 1 below) and you are done; this is what the author uses. The rest of Part 2 and [`keyd-toggle-on-tap.md`](./keyd-toggle-on-tap.md) are for those who want `Ctrl+Shift` as in Windows.

### 2.1. Find out your environment

```bash
echo $XDG_CURRENT_DESKTOP
```

- `ubuntu:GNOME` or `GNOME` → see 2.2
- `KDE` → see 2.3
- something else (XFCE, Cinnamon) → see 2.4

### 2.2. GNOME (standard Ubuntu)

**Step 1. Add the Russian layout via the GUI:**

1. `Settings` → `Keyboard`
2. The `Input Sources` section → the `+` button
3. `Russian` → `Russian` (the plain layout, not "Typewriter" and not "Phonetic")
4. The list should now show two entries: `English (US)` and `Russian`

**Step 2. Set up switching with Ctrl+Shift:**

GNOME uses `Super+Space` (Win+Space) by default and **does not let you set `Ctrl+Shift` via the GUI**. The workaround is via `gsettings`:

```bash
gsettings set org.gnome.desktop.input-sources xkb-options "['grp:ctrl_shift_toggle']"
```

Check:

```bash
gsettings get org.gnome.desktop.input-sources xkb-options
# should return: ['grp:ctrl_shift_toggle']
```

The change applies **immediately**, no re-login needed. Check in any text field — the indicator in the tray should toggle `en` ↔ `ru`.

- If it doesn't apply

```bash
gsettings set org.gnome.desktop.input-sources sources "$(gsettings get org.gnome.desktop.input-sources sources)"
```

**Reset to default:**

```bash
gsettings reset org.gnome.desktop.input-sources xkb-options
```

**Alternative combinations** (instead of `grp:ctrl_shift_toggle`):

| Value                     | Combination               |
| ------------------------- | -------------------------- |
| `grp:alt_shift_toggle`    | Alt+Shift                  |
| `grp:caps_toggle`         | CapsLock (⭐ recommended)  |
| `grp:lctrl_lshift_toggle` | left Ctrl+Shift only       |
| `grp:rctrl_rshift_toggle` | right Ctrl+Shift only      |
| `grp:win_space_toggle`    | Super+Space (GNOME default) |
| `grp:lalt_toggle`         | left Alt                   |
| `grp:menu_toggle`         | Menu key                   |

> 💡 **Tip:** try `grp:caps_toggle` — CapsLock is useless in everyday work, but one pinky of one hand reaches it without stretching both hands. Switching turns out noticeably faster than with `Ctrl+Shift`. This is a native xkb feature; Windows has no such option out of the box — worth taking advantage of.

> 💡 **If `Ctrl+Shift` via xkb feels laggy** (fires on release, the first toggle after login is sometimes lost) — there is an option via `keyd`, an interceptor at the evdev level. See [`keyd-toggle-on-tap.md`](./keyd-toggle-on-tap.md).

### 2.3. KDE Plasma (Kubuntu)

The only DE where everything is configurable in the GUI without editing configs:

1. `System Settings` → `Keyboard` (or `Input Devices → Keyboard`)
2. The `Layouts` tab
3. Tick `Configure layouts` → `Add` → choose `Russian`
4. The `Advanced` tab (or `Shortcuts` in newer versions) → the `Switching to another layout` section → tick **`Ctrl+Shift`**
5. `Apply`

An `en` / `ru` indicator appears in the tray, switching works right away.

### 2.4. Other DEs (XFCE, Cinnamon, i3) — via `setxkbmap`

If the GUI has no layout settings or they are weak — do it via `setxkbmap` and put it in autostart.

**Check right away:**

```bash
setxkbmap -layout us,ru -option grp:ctrl_shift_toggle
```

**Make it stick at session start** — put the line above into `~/.xprofile` (create it if missing) or into your DE's autostart.

For **Wayland sessions** (GNOME 4x, newer KDE) `setxkbmap` doesn't work — there it's only `gsettings` / DE settings.

### 2.5. Checking that the layout was added correctly

```bash
localectl status
```

You should see something like:

```
X11 Layout: us,ru
X11 Options: grp:ctrl_shift_toggle
```

If you see only `us` — the layout didn't apply, log out and back in.

---

## Part 3. Typical problems

### Ctrl+Shift doesn't switch

1. Check that there really are two layouts: `localectl status`
2. Conflict with an app shortcut — try `Ctrl+Shift` in a plain text field (e.g. the Settings search). If it works there but not in the IDE — the IDE intercepts the combo. Switch to `grp:caps_toggle` or `grp:alt_shift_toggle`.
3. On GNOME Wayland `setxkbmap` has no effect — use only `gsettings`.

### The option resets after reboot

On GNOME it shouldn't — `gsettings` writes to dconf and persists. If it does reset:

```bash
dconf read /org/gnome/desktop/input-sources/xkb-options
```

If empty — check that you ran the command as your user, not via `sudo`.

### Cyrillic letters don't type, you get gibberish instead

Usually means a layout like `Russian (Typewriter)` or `Russian (Phonetic)` was added — they have a different key mapping. Remove it and add just `Russian`.

### CLI hints went back to Russian after an update

`apt upgrade` sometimes recreates `/etc/default/locale`. Check `~/.bashrc` — the alias / `export LANGUAGE` should still be there. If it's gone — add it again.

---

## Checklist

- [ ] `locale` shows `ru_RU.UTF-8` (or the English one — depending on your choice)
- [ ] `nano --help` prints English text (if you chose an English CLI)
- [ ] `localectl status` contains `us,ru` in `X11 Layout`
- [ ] `gsettings get org.gnome.desktop.input-sources xkb-options` returns the chosen combination (for GNOME)
- [ ] In a text field `Ctrl+Shift` (or the chosen alternative) switches the layout, the tray indicator changes
- [ ] Typing works: in `en` — Latin, in `ru` — Cyrillic
