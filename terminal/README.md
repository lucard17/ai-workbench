# A workspace without VS Code: Ghostty + Zellij for agents, Zed for viewing files (16.11.2026)

Why: VS Code is heavy (on a laptop it keeps the CPU and GPU noticeably busy in the background) and mixes everything in one window. So we split it up:

```mermaid
flowchart LR
    G["Ghostty — terminal window"] --> Z["Zellij — tabs and panes<br/>one tab per project/agent"]
    Z --> A1["claude / cl / clc"]
    Z --> A2["dshx … / opencode"]
    Z --> A3["git, tests, logs"]
    E["Zed — viewing and editing files<br/>tree, search, git, markdown + mermaid"]
```

Windows side by side — stock GNOME: `Super + ←` / `Super + →` (PaperWM removed 16.11.2026); three equal columns — `Super+Alt+C` or `Super+Alt+3` (Tiling Assistant, `gnome/tiling-assistant/README.md`). VS Code is not removed — compare.

## What is installed

| What | Version | Where | How it was installed | Rollback |
| ---- | ---- | ---- | ---- | ---- |
| **Zellij** — terminal multiplexer | 0.46.0 | `~/.local/bin/zellij` | archive `zellij-no-web-x86_64-unknown-linux-musl.tar.gz` from GitHub, sha256 checked against the release; no sudo | `rm ~/.local/bin/zellij ~/.config/zellij -r` |
| **Ghostty** — terminal | 1.3.0 (Ubuntu archive; `ghostty --version` → `1.3.0-dev+0000000`) | `/usr/bin/ghostty` | [`ghostty-install.sh`](ghostty-install.sh) (sudo, `apt install ghostty`) — installed 16.11.2026; config validated with `ghostty +validate-config` (no errors) | `sudo apt remove ghostty` |
| **Zed** — editor | 1.28.1 | `~/.local/zed.app`, `~/.local/bin/zed`, shortcut `~/.local/share/applications/dev.zed.Zed.desktop` | official `install.sh` (read before running: writes only into `~/.local`); no sudo | `rm -rf ~/.local/zed.app ~/.local/bin/zed ~/.local/share/applications/dev.zed.Zed.desktop ~/.config/zed` |

Configs — copies in this folder (the source of truth is in `~/.config`; changed it there — copy it here): [`zellij-config.kdl`](zellij-config.kdl), [`ghostty-config`](ghostty-config), [`zed-settings.json`](zed-settings.json).

## Ghostty

Launch — "Ghostty" in the applications menu or `ghostty` in a terminal.

- Every Ghostty window immediately opens a **new Zellij session** (`command = …/zellij` in the config) — tabs are managed by Zellij, not Ghostty.
- Mouse selection copies to the clipboard immediately (`copy-on-select = clipboard`); paste is `Ctrl+Shift+V`.
- **Window title by hand — `Ctrl+Shift+R`** (`prompt_surface_title`): type, say, `workflow`, and the window title becomes that, and Claude Code and Zellij can no longer overwrite it. An empty field — automatic title again. The label lives as long as the window is open and applies to the whole window, not to a Zellij tab. It is not taken automatically from `/rename`: Zellij always appends its own session name to the title, so the manual way was chosen (16.11.2026).
- Theme — `theme = Dark Modern` (chosen 16.11.2026; same as in VS Code). Zellij uses the built-in `ansi` theme (`theme_dark "ansi"`): it takes the terminal palette, so it **follows the Ghostty theme on its own** — you only need to change the theme in Ghostty. Other built-in Zellij themes (their own colors, independent of Ghostty): `catppuccin-mocha`, `dracula`, `gruvbox-dark`, `nord`, `onedark`, `tokyo-night-dark`, `kanagawa`, `everforest-dark` and others.
- Font size — `font-size = 11` (tuned 16.11.2026). On the fly: `Ctrl+-` / `Ctrl+=` / `Ctrl+0` (reset to the config), lasts until the window is closed.
- **Russian layout.** By default Ghostty matches a keybinding by the letter the key types, so in the Russian layout `Ctrl+Shift+V` (that's the letter «м») doesn't match `ctrl+shift+v`. That's why copy, paste and `Ctrl+C` are bound to physical keys (`key_c`, `key_v`) and work in any layout. `Ctrl+C`, `Ctrl+V` and `Ctrl+D` send the classic `^C` / `^V` / `^D` (`text:\x03`, `text:\x16`, `text:\x04`); `Ctrl+V` in Claude Code pastes both images and text — otherwise Zellij, via the Kitty keyboard protocol, passes "Ctrl+Cyrillic с", which programs don't recognize.
- `Ctrl+Enter` is **unbound** (`keybind = ctrl+enter=unbind`): by default Ghostty maximized the window with it, and now the key goes to the program. Fullscreen remains available via the window menu; to restore the combo — delete the line.
- **Claude Code: `Ctrl+Enter` sends, `Enter` is a new line** (`~/.claude/keybindings.json`, copy — `terminal/claude-keybindings.json`; 28.11.2026): a long message is typed without sending it by accident. `Ctrl+L` no longer clears the input — clear it with `Ctrl+C`. Works because Ghostty passes `Ctrl+Enter` through (line above) and Zellij reports it via the Kitty keyboard protocol. Check: type two lines with `Enter`, send with `Ctrl+Enter`. Rollback — delete the file (Claude Code re-reads it on its own).
- The Snap version is newer (1.4.0, classic), but we install from the Ubuntu archive — it updates along with the system.

## Zellij — cheat sheet

The **unlock-first** preset: by default Zellij is "locked" and **all keys go to the program** — Claude Code with its `Ctrl+O`, `Ctrl+T`, `Ctrl+R`, `Ctrl+S` works as usual. At the bottom of the screen there is a hints bar.

| What | Keys |
| ---- | ---- |
| Tab 1…9 | `Alt+1` … `Alt+9` |
| Previous / next tab | `Alt+←` / `Alt+→` |
| New tab | `Alt+N` |
| Floating pane (show/hide) — e.g. a quick `git status` | `Alt+F` |
| **Unlock Zellij** | `Ctrl+G`, then one key ↓ |
| …tabs: new / rename / close | `T`, then `N` / `R` / `X` |
| …panes: split right / down, close, focus | `P`, then `R` / `D` / `X` / arrows |
| …scrollback and search in the output | `S` (then `/` — search) |
| …pane size | `R`, arrows |
| …quit Zellij | `Q` |
| Back to normal work | `Esc` or `Enter` |

The mouse works: click a tab, click a pane, scroll with the wheel.

> ⚠️ To check: `Ctrl`/`Alt` combos in the **Russian layout**. If `Alt+1` or `Ctrl+G` don't fire in the Russian layout — tell the agent, we'll fix the bindings.

## Zed — viewing files

```bash
zed ~/projects/my-app         # open a project folder
zed file.md                   # open a file
```

- **Mermaid — yes, built in** (since version 0.225, February 2026): the markdown preview renders ```` ```mermaid ```` blocks. Open the preview: `Ctrl+Shift+V` (or the `markdown: open preview to the side` command via `Ctrl+Shift+P`). Diagram zoom and panning — since v1.16. Known shortcomings: large diagrams read worse than on GitHub; `erDiagram` sometimes has style artifacts. Third-party plugins (`zed-mermaid-plugin`, `zed-mermaid-preview`) are no longer needed.
- Telemetry is off (`telemetry.diagnostics/metrics = false`). Zed's AI features were not configured.
- Changes from agents are visible in the margins (git gutter); a file's diff — via the Git panel.

## Sources

- Zellij: https://github.com/zellij-org/zellij · Ghostty: https://ghostty.org · Zed: https://zed.dev
- Mermaid in Zed: https://zed.dev/releases/preview/0.225.0 · https://github.com/zed-industries/zed/discussions/58717

## Tabs and Claude conversation names (`aiw tab`, `aiw tabs`; `cr`, `crl`) — 20.11.2026

**Problem.** After a reboot (or a hang) Zellij brings the tabs back as `Tab #N` and runs bare `claude` in them: the name given via `/rename` is the name of the **Claude conversation**, not of the tab, and Zellij doesn't know it; the conversation starts over. Besides, when Zellij resurrects, it runs `claude` without a shell — until 20.11.2026 that meant "no proxy"; now the proxy comes from `settings.json`, and the direct path is closed by `claude-guard`.

**Solution** — `aiw tab` / `aiw tabs`; the short names `cr` / `crl` come from `shell/aiw.sh` (source it from `~/.bash_aliases`):

| Command | What it does |
| ---- | ---- |
| `crl` | list of named conversations over the last 14 days: when, name, folder |
| `cr <name>` | name the current tab `<name>`, cd into the conversation's folder and continue it (`claude -r <name>`). If the new name is not in the list — a new conversation starts with that name (`-n`) |
| `cr` | pick a conversation from Claude's list (the tab name doesn't change) |

Recovery after a failure: in every tab — `cr <name>`. Open each conversation **in one tab only**: two `claude -r` on one conversation write into one history.

Why this is more reliable: a tab started via `cr` stores the name in Zellij's saved layout, and the saved command already contains `-r <name>` — after the next failure the resurrected tab will continue the same conversation.

## `aiw save / restore` — snapshot and restore of the whole workspace (20.11.2026)

**Why.** After a hang/reboot you need all Zellij sessions back, tabs with their names, and in each — the same Claude conversation, through the VPN wrapper. Zellij resurrection doesn't give that: tab names were `Tab #N`, and commands are launched without a shell (no proxy).

| Command | What it does |
| ---- | ---- |
| `aiw save` | snapshot: live Zellij sessions, tabs in order, in each pane — the Claude conversation (id, name, folder, flags like `--agent devops`) |
| `aiw show` | show the latest snapshot as a list |
| `restore work notes` | bring up **only these** Zellij windows (`restore` = `aiw restore`). Conversations already running in another window are skipped: a second copy of the same session won't come up. Windows that are already missing from `latest.json` are looked for in the snapshot history (~7 h). Background sessions are brought up only by a full `restore` |
| `aiw restore -n` | dry run: shows what would open, opens nothing |
| `aiw restore` | every session from the snapshot — in its own Ghostty window: the same session and tab names, conversations continue (`claude -r <id>`). Sessions already running are skipped |

How it works:
- The "Claude process → tab" link: `~/.claude/sessions/<pid>.json` (conversation id and name) + `ZELLIJ_PANE_ID` in the process environment + the `zellij --server <socket>` ancestor → session name from `~/.cache/zellij/…/session-metadata.kdl` + `zellij action list-panes -j` (tab names and order).
- **Background sessions** (`claude --bg`, no pane; 25.11): in the snapshot the `bg` key — `[{name, session_id, cwd, agent}]` from `claude agents --json` (kind=background, status≠null). `aiw restore` brings them up **after** the tabs: `agent-tab bg --resume <id> --name <name>` (external tool for launching background sessions, path — `CWS_AGENT_TAB` variable; without it — background sessions are skipped). Already-live ones are skipped. If `claude agents` didn't answer, the previous `bg` list is kept.
- Snapshots — `~/.local/state/ai-workbench/snapshots/` (`latest.json` + history, 200 entries). Auto-save — a `systemd --user` timer `aiw-save.timer` every 2 minutes (units — `systemd/`, `~/.config/systemd/user/` holds symlinks). An empty snapshot (right after a reboot) does not overwrite `latest.json`; during the first 30 min after boot the timer does not replace the snapshot taken before it (it writes only history) — so a window opened before `aiw restore` won't wipe the earlier tabs and background sessions. A manual `aiw save` replaces immediately. An older snapshot — `aiw restore ~/.local/state/ai-workbench/snapshots/<time>.json`. Windows open without the service `CLAUDE_CODE_*` variables of the session that restore was launched from: otherwise the new sessions consider themselves child sessions and don't save the conversation ("Transcript saving is off — inherited CLAUDE_CODE_CHILD_SESSION marker", 28.11).
- A restored tab runs `bash -ic '… claude … -r <id>; exec bash'`: after exiting Claude, a shell remains. Since 20.11.2026 the proxy comes from `~/.claude/settings.json` on any launch, so plain Zellij resurrection (Enter) is now safe too.
- **Return recipes** (optional): set `AIW_RECIPES` to a folder of `<conversation name>.json` files (`{"version": 1, "cwd", "agent", "args", "session_id", "updated"}`) written by your session launcher. Then `aiw restore` takes the folder, role (`--agent`) and flags from the recipe, and the conversation id from whichever is newer — the recipe or the snapshot. The place (window, tab) always comes from the snapshot. Test — `tests/snapshot.test.sh`.
- Tabs without Claude are restored as a bare shell with the same name.

Check: `aiw restore -n`; timer status — `systemctl --user list-timers aiw-save.timer`. Rollback: `systemctl --user disable --now aiw-save.timer; rm ~/.local/bin/aiw`.

## Tab name = Claude conversation name (hook, 20.11.2026)

**Status before the name (28.11.2026):**

**Custom icons** — in `~/.config/claude-tab-status.conf`: a personal config outside git, no need to commit it (sample — `terminal/claude-tab-status.conf.example`) — only overrides on top of the hook's default icons: lines `work = 🔨`, `wait = ✋`, `idle = 💤`; an empty value — no icon. The same file overrides the notification texts: `waiting`, `permission`, `question`, `go` (English by default). A new icon takes effect at the next session event, no restart needed. No file or line — the hook's default icon; rollback to default — delete the file.

| Tab | Means | When it is set |
| --- | --- | --- |
| `🔨 name` | working: a turn is running | your prompt (`UserPromptSubmit`) or any tool (`PostToolUse`); a turn started by another session's message lights up at the first tool |
| `✋ name` | **«ждёт тебя» (waiting for you)**: a question with options or a permission dialog; plus one notification with a «Перейти» (Go to) button | `PreToolUse AskUserQuestion`, `Notification` permission_prompt and elicitation_dialog |
| `💤 name` | idle: the turn has ended | `Stop`, `SessionStart` |
| `⏳ name` | waits for **someone else** — another session or a person; `aiw waits` lists who waits for whom, what and how long | the session itself runs `aiw wait "<who>: <what>"` before ending its turn; shown from the end of that turn, cleared by itself when anything comes in (a message, a new turn); by hand — `aiw wait --clear` |

Earlier Claude itself set the dots via the terminal title, but the title is disabled here (`CLAUDE_CODE_DISABLE_TERMINAL_TITLE`). What is on the tab now, the hook remembers in `$XDG_RUNTIME_DIR/claude-tab-mark/<pane>.st`: while 🔨 is lit, following tools don't touch Zellij. The hook finds the Zellij window by its actual server, not by `ZELLIJ_SESSION_NAME`, so a renamed window doesn't interfere. Regression test — `tests/tab-hook.test.sh`. `aiw save` does not write the icon into the snapshot.

Zellij does not take the tab name from the program itself: Claude's title is visible only in the pane border, and the tab stays `Tab #N`. The hook `aiw tab-hook` (`lib/aiw-tab-hook`) in `~/.claude/settings.json` (events `SessionStart`, `UserPromptSubmit`, `Stop`) sets the tab's name to the conversation name (`/rename`) via `zellij action rename-tab-by-id`. An unnamed conversation doesn't touch the tab — including names Claude invents itself (`proj-4c`: `nameSource: derived` in `~/.claude/sessions/<pid>.json`); only names from `/rename` or `-n` are taken (`nameSource: user`). Claude sessions already open will pick up the hook when they reload settings (reliably — after a restart). Settings backup — `~/.claude/settings.json.bak-2026-11-20-tabhook`; rollback — remove the three `zellij-tab-name-hook` entries from `hooks`.

## Window title = Zellij session name (20.11.2026)

Zellij writes `<session> | <pane title>` into the window title, and without a pane title — only `<session>`. The pane title used to be set by the bash prompt (`user@host: folder`, Ubuntu-PS1) and by Claude Code. Inside Zellij both are disabled in `shell/aiw.sh`: the title part is removed from PS1, and `CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1` is exported. The result — the Ghostty window title equals the session name (`review`, `work`, …); to rename it — `zellij action rename-session <name>`.

**Named windows** — `aiw window` (`lib/aiw-window`, header). `~/.config/ai-workbench/windows.conf` lists windows: `window1: work review` — a window name and the Zellij sessions of its tabs, in order (example — `windows.conf.example`). `aiw window window1` opens one Ghostty window with a tab per session, each already attached; `aiw window` opens all of them. Ghostty's `command` is `aiw attach-next`: a new tab takes the next queued session, or starts a fresh one when the queue is empty (`Ctrl+Shift+T`). Every session server runs in its own user unit `zellij-<name>`, so closing a window or quitting Ghostty never kills a session. All windows live in one Ghostty app — tabs can be dragged between them. The window title is the active tab's title; the name is for opening. Check: `aiw window --list`; after `aiw window` every session has a client (`zellij -s <s> action list-clients`). Rollback: `command = /usr/bin/env CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1 zellij` in the Ghostty config.

**Two sets of tabs side by side** — Ghostty keeps tabs per window, and a split lives inside one tab, so two independent tab sets need two windows: `aiw open work review` opens a Ghostty window attached to each Zellij session (creates it if missing); snap them with `Super+←` and `Super+→` (Tiling Assistant raises a tiled pair together). New Ghostty tabs in either window work as usual. Check: both windows show their session name in the title. Rollback: close the windows — the sessions keep running.

**After an attach or a session switch** (`zellij attach X`, a pick in the Session Manager) Zellij sends no title at all — it writes one only when a pane title changes, and here pane titles never change. Ghostty then keeps the command (`/usr/bin/env`) or the first session's name (`triangular-ukulele | Session Manager`). `aiw title-watch` (user unit `systemd/aiw-title-watch.service`, every 2 s) sees a new client in `zellij action list-clients`, renames its focused pane to the session name and undoes it at once: the title blinks and settles on `<session>`; the pane keeps its name. Install: `ln -s $PWD/systemd/aiw-title-watch.service ~/.config/systemd/user/ && systemctl --user enable --now aiw-title-watch`. Check: open a new Ghostty tab, pick a session in the Session Manager — within 2 s the tab shows its name. Rollback: `systemctl --user disable --now aiw-title-watch`.

Applies to new tabs and to `claude` launched anew. Panes that Zellij resurrects without a shell are covered by passing the variable to Zellij itself: `command = /usr/bin/env CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1 …/zellij` in the Ghostty config and the same in `aiw restore` (applies to sessions whose server was started after this change). A manual label on top of everything — `Ctrl+Shift+R`. Rollback — delete the "Window title" block at the end of `shell/zellij-claude.sh`.
