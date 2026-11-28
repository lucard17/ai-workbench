# Настройки языка и клавиатуры на Ubuntu

Гайд покрывает две частые задачи после установки Ubuntu с русской локалью:

1. Как оставить английские подсказки в CLI-программах (nano, git, apt) при русском GUI
2. Как добавить русскую раскладку и переключать её: `Super+Space` (штатно в GNOME, настраивать нечего) или `Ctrl+Shift` (как в Windows)

> ⚠️ Системный язык (`Settings → Region & Language`) и язык раскладки клавиатуры — **разные вещи**. Первый влияет на подписи в меню и сообщения программ, второй — на то, какой символ вводится при нажатии клавиши. Ставить русский системный язык не обязательно даже если основной язык работы — русский.

---

## Часть 1. Английские подсказки в CLI-программах

### 1.1. Как это работает

CLI-программы (nano, git, apt, systemctl и т.д.) берут язык сообщений из переменных окружения `$LANG`, `$LANGUAGE`, `$LC_MESSAGES`. При установке с русской локалью они все выставлены в `ru_RU.UTF-8`, отсюда русские надписи вида `^O Записать` вместо `^O Write Out`.

Проверить текущие значения:

```bash
locale
```

### 1.2. Вариант A — только для nano (минимальное вмешательство)

В `~/.bashrc` добавь строку:

```bash
alias nano='LANGUAGE=en_US LC_ALL=C.UTF-8 nano'
```

Применить:

```bash
source ~/.bashrc
```

Теперь подсказки в подвале nano будут английскими, системный язык остаётся русским.

### 1.3. Вариант B — английский во всём терминале (рекомендую)

Английский в CLI упрощает гуглёж ошибок: поисковики лучше находят решения по английским сообщениям. Добавь в `~/.bashrc`:

```bash
export LANGUAGE=en_US
export LC_MESSAGES=C.UTF-8
```

Применить:

```bash
source ~/.bashrc
```

GUI (GNOME, KDE, файловый менеджер, браузер) при этом остаётся русским — он читает локаль из настроек графической сессии, а не из `bashrc`.

Проверить что сработало:

```bash
nano --help | head -3        # должен быть английский help
LANG=ru_RU.UTF-8 nano --help # а так — снова русский (одноразово)
```

### 1.4. Полный откат системы на английский (ядерный вариант)

Если хочешь чтобы и GUI был английским (иногда проще — меньше путаницы с названиями пунктов меню при чтении гайдов):

```bash
sudo update-locale LANG=en_US.UTF-8 LANGUAGE=en_US LC_ALL=en_US.UTF-8
```

Перезагрузиться — `sudo reboot`. Региональные настройки (формат даты, валюта, час/24) можно оставить русскими через `Settings → Region & Language → Formats: Russian`.

---

## Часть 2. Добавление русской раскладки и переключение на Ctrl+Shift

> **Проще всего — оставить `Super+Space`.** GNOME из коробки переключает раскладку по `Super+Space` (Win+Пробел): добавь русскую раскладку (шаг 1 ниже) — и всё; так работает автор. Остальная часть 2 и [`keyd-toggle-on-tap.ru.md`](./keyd-toggle-on-tap.ru.md) — для тех, кому нужен `Ctrl+Shift`, как в Windows.

### 2.1. Узнать какое у тебя окружение

```bash
echo $XDG_CURRENT_DESKTOP
```

- `ubuntu:GNOME` или `GNOME` → см. 2.2
- `KDE` → см. 2.3
- что-то ещё (XFCE, Cinnamon) → см. 2.4

### 2.2. GNOME (стандартный Ubuntu)

**Шаг 1. Добавить русскую раскладку через GUI:**

1. `Settings` → `Keyboard`
2. Секция `Input Sources` → кнопка `+`
3. `Russian` → `Russian` (обычная раскладка, не «Typewriter» и не «Phonetic»)
4. В списке должно появиться две записи: `English (US)` и `Russian`

**Шаг 2. Настроить переключение по Ctrl+Shift:**

GNOME по умолчанию использует `Super+Space` (Win+Пробел) и **не позволяет выставить `Ctrl+Shift` через GUI**. Обход — через `gsettings`:

```bash
gsettings set org.gnome.desktop.input-sources xkb-options "['grp:ctrl_shift_toggle']"
```

Проверить:

```bash
gsettings get org.gnome.desktop.input-sources xkb-options
# должно вернуть: ['grp:ctrl_shift_toggle']
```

Изменение применяется **сразу**, перезаход не нужен. Проверь в любом текстовом поле — индикатор в трее должен переключаться `en` ↔ `ru`.

- Если не применятся

```bash
gsettings set org.gnome.desktop.input-sources sources "$(gsettings get org.gnome.desktop.input-sources sources)"
```

**Сбросить на дефолт:**

```bash
gsettings reset org.gnome.desktop.input-sources xkb-options
```

**Альтернативные комбинации** (вместо `grp:ctrl_shift_toggle`):

| Значение                  | Комбинация                 |
| ------------------------- | -------------------------- |
| `grp:alt_shift_toggle`    | Alt+Shift                  |
| `grp:caps_toggle`         | CapsLock (⭐ рекомендую)   |
| `grp:lctrl_lshift_toggle` | только левые Ctrl+Shift    |
| `grp:rctrl_rshift_toggle` | только правые Ctrl+Shift   |
| `grp:win_space_toggle`    | Super+Space (дефолт GNOME) |
| `grp:lalt_toggle`         | левый Alt                  |
| `grp:menu_toggle`         | Menu-клавиша               |

> 💡 **Совет:** попробуй `grp:caps_toggle` — CapsLock в обычной работе не нужен, зато на него попадает один мизинец одной рукой без необходимости тянуться двумя. Переключаться получается заметно быстрее, чем `Ctrl+Shift`. Это нативная фича xkb, на Windows такого варианта из коробки нет — имеет смысл воспользоваться.

> 💡 **Если `Ctrl+Shift` через xkb ощущается лагающим** (срабатывает на отпускании, иногда первый toggle после логина теряется) — есть вариант через `keyd`, перехватчик на уровне evdev. См. [`keyd-toggle-on-tap.ru.md`](./keyd-toggle-on-tap.ru.md).

### 2.3. KDE Plasma (Kubuntu)

Единственный DE, где всё настраивается в GUI без правки конфигов:

1. `System Settings` → `Keyboard` (или `Input Devices → Keyboard`)
2. Вкладка `Layouts`
3. Галочка `Configure layouts` → `Add` → выбрать `Russian`
4. Вкладка `Advanced` (или `Shortcuts` в новых версиях) → раздел `Switching to another layout` → поставить галочку **`Ctrl+Shift`**
5. `Apply`

В трее появится индикатор `en` / `ru`, переключение работает сразу.

### 2.4. Прочие DE (XFCE, Cinnamon, i3) — через `setxkbmap`

Если в GUI настроек раскладки нет или они слабые — делаем через `setxkbmap` и кладём в автозапуск.

**Проверить сразу:**

```bash
setxkbmap -layout us,ru -option grp:ctrl_shift_toggle
```

**Закрепить на старте сессии** — положи строку выше в `~/.xprofile` (создай если нет) либо в автозапуск своего DE.

Для **Wayland-сессий** (GNOME 4x, новые KDE) `setxkbmap` не работает — там только `gsettings` / настройки DE.

### 2.5. Проверка что раскладка добавилась корректно

```bash
localectl status
```

Должно быть что-то вроде:

```
X11 Layout: us,ru
X11 Options: grp:ctrl_shift_toggle
```

Если видишь только `us` — раскладка не применилась, перезайди в сессию.

---

## Часть 3. Типовые проблемы

### Ctrl+Shift не переключает

1. Проверь что раскладок реально две: `localectl status`
2. Конфликт с шорткатом приложения — попробуй `Ctrl+Shift` в простом текстовом поле (например, в поиске Settings). Если там работает, а в IDE нет — IDE перехватывает комбинацию. Переключись на `grp:caps_toggle` или `grp:alt_shift_toggle`.
3. На GNOME Wayland `setxkbmap` не действует — используй только `gsettings`.

### После перезагрузки опция сбрасывается

На GNOME — не должна, `gsettings` пишет в dconf и сохраняется. Если сбрасывается:

```bash
dconf read /org/gnome/desktop/input-sources/xkb-options
```

Если пусто — проверь что команду запускал от своего пользователя, не через `sudo`.

### Cyrillic буквы не печатаются, а вместо них абракадабра

Обычно значит, что добавилась раскладка вида `Russian (Typewriter)` или `Russian (Phonetic)` — там другой маппинг клавиш. Удали её и добавь просто `Russian`.

### Подсказки в CLI вернулись на русский после обновления

`apt upgrade` иногда пересоздаёт `/etc/default/locale`. Проверь `~/.bashrc` — алиас / `export LANGUAGE` должен быть на месте. Если исчез — добавь заново.

---

## Чеклист

- [ ] `locale` показывает `ru_RU.UTF-8` (или английскую — в зависимости от выбора)
- [ ] `nano --help` выводит английский текст (если выбрал англ. CLI)
- [ ] `localectl status` содержит `us,ru` в `X11 Layout`
- [ ] `gsettings get org.gnome.desktop.input-sources xkb-options` возвращает выбранную комбинацию (для GNOME)
- [ ] В текстовом поле `Ctrl+Shift` (или выбранная альтернатива) переключает раскладку, индикатор в трее меняется
- [ ] Печать работает: в `en` — латиница, в `ru` — кириллица
