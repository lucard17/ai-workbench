# Tiling Assistant — три окна рядом (28.11.2026)

Штатный GNOME раскладывает окна только на половины экрана (`Super+←/→`). Для трёх равных колонок (удобно на широком мониторе)
включено расширение Ubuntu **Tiling Assistant** (`tiling-assistant@ubuntu.com`, стоит в системе).

| Что | Где |
| --- | --- |
| раскладка «3 columns» (ширина по 1/3) | `~/.config/tiling-assistant/layouts.json`, копия — `layouts.json` здесь |
| сочетание | `Super+Alt+C` (columns; на Corne цифры на слое, 28.11) и `Super+Alt+3` = `gsettings set org.gnome.shell.extensions.tiling-assistant activate-layout0 "['<Super><Alt>3', '<Super><Alt>c']"` |

**Как пользоваться.** `Super+Alt+3`: расширение по очереди подсвечивает каждую треть экрана и показывает список окон. Выбираешь
окно для каждой трети.

**Грабли при включении (28.11).** Сначала расширение вставало в `ERROR` с «Extension point conflict: there is already a status
indicator for role tiling-assistant@leleat-on-github»: значок на панели остался от прежнего запуска в том же входе в систему.
Обычные disable и enable не лечат: после ошибки GNOME больше не пробует запускать расширение, а D-Bus-метода ReloadExtension в GNOME 50 нет.
Лечение — в Looking Glass (`Alt+F2` → `lg` → Evaluator):
```
Main.panel.statusArea['tiling-assistant@leleat-on-github'].destroy()
Main.extensionManager.reloadExtension(Main.extensionManager.lookup('tiling-assistant@ubuntu.com'))
```
Проверка: `gnome-extensions info tiling-assistant@ubuntu.com` → `State: ACTIVE`.

**🔴 Зависание интерфейса 28.11 10:42 → перезагрузка.** После `reloadExtension` из Looking Glass в 10:33 у расширения
осталось битое состояние групп окон: `TypeError: raisedWindowsTileGroup is undefined` в
`tilingWindowManager.js:506` (`updateTileGroup → raiseId`). Ошибка повторялась в цикле, 2,5 млн строк в журнале, а в 10:42
`too much recursion` повесил gnome-shell. Лечение: подъём группы окон выключен, `enable-raise-tile-group false`;
`disable-tile-groups` уже был `true`. Для раскладок это не нужно. **Расширение «на живую» через `reloadExtension` больше
не перезапускать.** Если застрял значок, лучше перелогиниться.

**Откат:** `gnome-extensions disable tiling-assistant@ubuntu.com`.
