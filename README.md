# ai-workbench — a workstation for many Claude Code sessions

Configs and tools for a workstation on Ubuntu (GNOME): the Ghostty terminal, a Zellij tab for each agent session, file
viewing in Zed, keyboard layout. Assembled for work where a dozen Claude Code sessions run at the
same time and you need to see which one is working, which one is waiting for you, and which one is idle.

| Folder | What |
| ---- | ---- |
| [`terminal/`](terminal/README.md) | Ghostty + Zellij (agent tabs) + Zed: cheat sheet, configs, installation, rollback |
| [`aiw save / restore`](terminal/README.md) | `aiw save`, `aiw restore` (short: `restore`) — snapshot and restore of all Zellij windows, tabs and Claude conversations after a crash or a reboot |
| [`aiw tab-hook`](terminal/README.md) | Claude Code hook: tab name = conversation name, status before the name (🔨 working, ✋ «ждёт тебя» (waiting for you) + a notification with a jump-to button, 💤 idle), custom icons — `~/.config/claude-tab-status.conf` |
| [`aiw tab`](terminal/README.md) | `aiw tab <name>` / `aiw tabs` (`aiw tab`, `aiw tabs`; `cr`, `crl`) — a Claude conversation per Zellij tab |
| [`gnome/tiling-assistant/`](gnome/tiling-assistant/README.md) | three windows side by side with one key (Tiling Assistant) |
| [`keyboard/`](keyboard/language-settings.md) | Russian layout and Ctrl+Shift switching (xkb / keyd), debugging key combos, keyboard backlight |
| [`nautilus/`](nautilus/README.md) | "Copy path" / "Copy folder path" in the file manager's right-click menu |

## How it is set up: live configs and copies

Programs read configs from their own locations (`~/.config/...`). What lives here are **copies** — for restoring on a new
machine and for the change history. Personal stuff (custom status icons) lives in `~/.config`, outside
git; the repo ships `*.example` samples.

```mermaid
flowchart LR
    L["live config<br/>~/.config/ghostty/config"] -- "cp after editing" --> R["copy in the repo<br/>terminal/ghostty-config"]
    R -- "git commit" --> G["git"]
    R -- "new machine" --> L
```

Check that they haven't drifted apart:

```bash
diff ~/.config/ghostty/config      terminal/ghostty-config
diff ~/.config/zellij/config.kdl   terminal/zellij-config.kdl
diff ~/.config/zed/settings.json   terminal/zed-settings.json
```

Dates in the documents — when the decision was made; next to them — why this way and not otherwise, and how to roll it back.

License — MIT ([`LICENSE`](LICENSE)). Русская версия — [`README.ru.md`](README.ru.md).
