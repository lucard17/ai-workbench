# Отладка клавиатуры на Ubuntu

Гайд про то, как посмотреть, какие клавиши и коды реально приходят от клавиатуры. Полезно когда шорткат "не работает" — нужно понять, на каком уровне теряется нажатие: железо → ядро → сессия (Wayland/X11) → приложение.

---

## 1. Какая графическая сессия запущена

От этого зависит, какой инструмент использовать:

```bash
echo $XDG_SESSION_TYPE
```

- `wayland` → используем `wev`
- `x11` → используем `xev`

Ubuntu 26.04 по умолчанию идёт на Wayland.

---

## 2. `wev` — для Wayland

Установка и запуск:

```bash
sudo apt install wev
wev -f wl_keyboard:key
```

Откроется маленькое окошко — фокус должен быть на нём. Нажимаешь сочетание, в терминале видно каждое событие:

```
[wl_keyboard] key: serial: 15899; time: 7605249; key: 61; state: 1 (pressed)
              sym: slash        (47), utf8: ''
```

Что значат поля:
- `key: 61` — физический keycode (положение клавиши на клавиатуре, не зависит от раскладки)
- `sym: slash (47)` — keysym, символ после применения раскладки (47 = ASCII `/`)
- `state: 1` — нажатие, `0` — отпускание
- `utf8: ''` — пустой при Ctrl-комбинациях (Ctrl не даёт печатных символов) — это нормально

Если `wev` показывает корректный `sym` — система работает правильно, проблема выше по стеку (в приложении).

---

## 3. `xev` — для X11

Штатно, ставить ничего не нужно:

```bash
xev -event keyboard
```

Вывод длиннее, ключевая строка:

```
KeyPress event, ... keycode 61 (keysym 0x2f, slash), ...
```

Те же поля, что у `wev`, просто другой формат.

---

## 4. `evtest` — низкоуровневое чтение `/dev/input/event*`

Когда нужно посмотреть события **до** того, как Wayland/X11 их обработает (например, проверить, что само устройство присылает):

```bash
sudo apt install evtest
sudo evtest
```

Покажет список устройств — выбираешь номер клавиатуры. Дальше видно `EV_KEY` события в реальном времени, со scancode и состоянием модификаторов.

Полезно чтобы исключить аппаратные проблемы (залипание, неисправная клавиша).

---

## 5. `showkey` — самый низкий уровень, для tty

Работает **только в чистом tty** (`Ctrl+Alt+F3` для переключения, `Ctrl+Alt+F2` обратно в графику), не в графическом терминале:

```bash
sudo showkey -a   # ASCII режим — что отправляется в shell
sudo showkey -s   # scancode режим — сырой код с клавиатуры
```

Используется редко — обычно `evtest` достаточно.

---

## 6. Отладка шорткатов внутри VSCode

VSCode имеет свою внутреннюю раскладочную карту, которая может расходиться с системной. Если `wev` показывает правильный `sym`, а шорткат в VSCode не работает — проблема в VSCode.

Включить лог нажатий:

`Ctrl+Shift+P` → `Developer: Toggle Keyboard Shortcuts Troubleshooting`

Открыть `View → Output → Log (Window)`, нажать сочетание, увидеть строку вида:

```
[KeybindingService]: / Received  keydown event - modifiers: [ctrl], code: Slash, keyCode: 191, key: /
[KeybindingService]: | Resolving ctrl+[Slash]
[KeybindingService]: \ From 8 keybinding entries, matched editor.action.commentLine, ..., source: built-in.
```

Что смотреть:
- `code: Slash, key: /` → VSCode видит правильную клавишу
- `From N keybinding entries, matched <command>` → какая команда выиграла из N кандидатов
- `source: built-in` → дефолт VSCode; `source: user` → твой `keybindings.json`; `source: <extension-id>` → расширение

Если выиграла не та команда — фиксим в `~/.config/Code/User/keybindings.json` явным переопределением:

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

Минус (`-`) перед именем команды — синтаксис VSCode для **снятия** биндинга.

Найти, какое расширение вешает свой биндинг:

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

## 7. Уровни перехвата — куда смотреть в зависимости от симптома

| Симптом | Где смотреть |
|---------|--------------|
| Клавиша не работает вообще нигде | `evtest` — железо/ядро |
| Работает в tty, не работает в графике | `wev`/`xev` — Wayland/X11 раскладка |
| Работает в одних приложениях, не работает в других | внутренние логи приложения (для VSCode — Troubleshooting) |
| Системные шорткаты (Super, скриншот) | `Settings → Keyboard → Keyboard Shortcuts` или `gsettings list-recursively org.gnome.settings-daemon.plugins.media-keys` |
| Input method (IBus/Fcitx) перехватывает | `echo $GTK_IM_MODULE $QT_IM_MODULE $XMODIFIERS` |

---

## 8. Проверить системные шорткаты GNOME

Если подозрение, что GNOME перехватывает сочетание до приложения:

```bash
gsettings list-recursively | grep -i "<Primary>slash"
```

`<Primary>` в gsettings = `Ctrl`. Если что-то выводит — вот оно. Шорткат можно перенастроить в `Settings → Keyboard → Keyboard Shortcuts`.
