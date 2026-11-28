# Выключить подсветку клавиатуры на Z13 (Ubuntu)

Цель — погасить подсветку клавиатуры намертво и забыть. Без сторонних пакетов и без `asusctl`.

## Почему не `asusctl`

Официального PPA `asusctl` для Ubuntu **не существует** — проект [asus-linux](https://asus-linux.org/) поддерживает только Fedora/Arch/openSUSE, Ubuntu у них помечен как unsupported. Варианты на Ubuntu — либо сборка из исходников (Rust, ядро ≥ 6.6), либо неофициальные `.deb` от Mitchell Augustin под старые релизы. Ради одной подсветки — оверкилл.

Ядро Ubuntu и так умеет управлять LED-ом: драйвер `asus_wmi` экспонирует устройство `/sys/class/leds/asus::kbd_backlight/` с диапазоном яркости `0..3`. Достаточно правила udev, чтобы при каждом появлении этого LED-а выставлялся `brightness=0`.

## Решение — udev-правило

```bash
echo 'ACTION=="add", SUBSYSTEM=="leds", KERNEL=="asus::kbd_backlight", ATTR{brightness}="0"' | sudo tee /etc/udev/rules.d/90-asus-kbd-off.rules
sudo udevadm control --reload
sudo udevadm trigger --subsystem-match=leds
```

- Первая строка кладёт правило в `/etc/udev/rules.d/` (там лежат пользовательские udev-правила; имя `90-...` — приоритет, чем больше число, тем позже применяется).
- `udevadm control --reload` — перечитать правила без ребута.
- `udevadm trigger --subsystem-match=leds` — применить **сейчас**, без перезагрузки. Подсветка гаснет немедленно.

После ребута правило срабатывает заново — LED регистрируется при загрузке драйвера, и udev сразу пишет в него `0`.

## Проверить

```bash
cat /sys/class/leds/asus::kbd_backlight/brightness     # должно быть 0
cat /sys/class/leds/asus::kbd_backlight/max_brightness # 3
```

## Нюансы

- **Fn-клавиши (обычно Fn+F2 / Fn+F3) подсветку всё ещё временно зажигают** — это нормально, ядро принимает событие напрямую. После ребута правило снова обнулит.
- Если в GNOME появится слайдер яркости клавиатуры — он тоже перезапишет значение, но только до следующего ребута / переподключения LED-а.
- Хочется реально намертво, без возможности зажечь даже временно — нужно blacklist'ить кусок драйвера или хук на запись в sysfs (через дополнительный udev `RUN+="..."` или systemd-path). Обычно не требуется.

## Откатить

```bash
sudo rm /etc/udev/rules.d/90-asus-kbd-off.rules
sudo udevadm control --reload
```

После следующего ребута поведение по умолчанию вернётся (подсветка управляется ядром / Fn-клавишами / GNOME).
