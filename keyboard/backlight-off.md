# Turn off the keyboard backlight on the Z13 (Ubuntu)

The goal — kill the keyboard backlight for good and forget about it. No third-party packages and no `asusctl`.

## Why not `asusctl`

An official PPA for `asusctl` on Ubuntu **does not exist** — the [asus-linux](https://asus-linux.org/) project supports only Fedora/Arch/openSUSE, Ubuntu is marked unsupported there. The options on Ubuntu are either building from source (Rust, kernel ≥ 6.6) or unofficial `.deb`s by Mitchell Augustin for old releases. For a single backlight — overkill.

The Ubuntu kernel can already manage the LED: the `asus_wmi` driver exposes the device `/sys/class/leds/asus::kbd_backlight/` with a brightness range of `0..3`. A udev rule is enough to set `brightness=0` every time this LED appears.

## The solution — a udev rule

```bash
echo 'ACTION=="add", SUBSYSTEM=="leds", KERNEL=="asus::kbd_backlight", ATTR{brightness}="0"' | sudo tee /etc/udev/rules.d/90-asus-kbd-off.rules
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=leds
```

- The first line puts the rule into `/etc/udev/rules.d/` (that's where custom udev rules live; the `90-...` name — priority, the bigger the number, the later it applies).
- `udevadm control --reload` — reread the rules without a reboot.
- `udevadm trigger --subsystem-match=leds` — apply it **now**, without a reboot. The backlight goes off immediately.

After a reboot the rule fires again — the LED is registered when the driver loads, and udev writes `0` into it right away.

## Check

```bash
cat /sys/class/leds/asus::kbd_backlight/brightness     # should be 0
cat /sys/class/leds/asus::kbd_backlight/max_brightness # 3
```

## Nuances

- **The Fn keys (usually Fn+F2 / Fn+F3) still light the backlight up temporarily** — that's normal, the kernel takes the event directly. After a reboot the rule will zero it again.
- If GNOME shows a keyboard brightness slider — it will also overwrite the value, but only until the next reboot / LED re-plug.
- Want it truly permanent, with no way to light it up even temporarily — you need to blacklist part of the driver or hook writes to sysfs (via an extra udev `RUN+="..."` or systemd-path). Usually not needed.

## Roll back

```bash
sudo rm /etc/udev/rules.d/90-asus-kbd-off.rules
sudo udevadm control --reload
```

After the next reboot the default behavior returns (the backlight is controlled by the kernel / Fn keys / GNOME).
