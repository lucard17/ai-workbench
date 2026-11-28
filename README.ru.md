# ai-workbench — рабочее место для многих сессий Claude Code

Конфиги и инструменты рабочего места на Ubuntu (GNOME): терминал Ghostty, вкладки Zellij на каждую сессию агента, просмотр
файлов в Zed, раскладка клавиатуры. Собрано под работу, когда одновременно идёт десяток
сессий Claude Code и нужно видеть, какая работает, какая ждёт тебя, а какая простаивает.

| Папка | Что |
| ---- | ---- |
| [`terminal/`](terminal/README.ru.md) | Ghostty + Zellij (вкладки агентов) + Zed: шпаргалка, конфиги, установка, откат |
| [`aiw save / restore`](terminal/README.ru.md) | `aiw save`, `aiw restore` (short: `restore`) — снимок и восстановление всех окон Zellij, вкладок и разговоров Claude после сбоя или перезагрузки |
| [`aiw tab-hook`](terminal/README.ru.md) | хук Claude Code: имя вкладки = имя разговора, статус перед именем (🔨 работает, ✋ ждёт тебя + уведомление с переходом, 💤 простаивает), свои значки — `~/.config/claude-tab-status.conf` |
| [`aiw tab`](terminal/README.ru.md) | `aiw tab <имя>` / `aiw tabs` (`aiw tab`, `aiw tabs`; `cr`, `crl`) — разговор Claude на вкладку Zellij |
| [`gnome/tiling-assistant/`](gnome/tiling-assistant/README.ru.md) | три окна рядом одной клавишей (Tiling Assistant) |
| [`keyboard/`](keyboard/language-settings.ru.md) | русская раскладка и переключение Ctrl+Shift (xkb / keyd), отладка сочетаний, подсветка клавиатуры |
| [`nautilus/`](nautilus/README.ru.md) | «Copy path» / «Copy folder path» в меню правого клика файлового менеджера |

## Как устроено: живые конфиги и копии

Программы читают конфиги из своих мест (`~/.config/...`). Здесь лежат **копии** — для восстановления на новой машине и для
истории изменений. Личное (свои значки статуса) — в `~/.config`, вне git; в репо — образцы `*.example`.

```mermaid
flowchart LR
    L["живой конфиг<br/>~/.config/ghostty/config"] -- "cp после правки" --> R["копия в репо<br/>terminal/ghostty-config"]
    R -- "git commit" --> G["git"]
    R -- "новая машина" --> L
```

Сверить, не разошлись ли:

```bash
diff ~/.config/ghostty/config      terminal/ghostty-config
diff ~/.config/zellij/config.kdl   terminal/zellij-config.kdl
diff ~/.config/zed/settings.json   terminal/zed-settings.json
```

Даты в документах — когда решение принято; рядом — почему так, а не иначе, и как откатить.

Лицензия — MIT ([`LICENSE`](LICENSE)). English version — [`README.md`](README.md).
