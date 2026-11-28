# ai-workbench — notes for coding agents

Configs and tools for a Ubuntu (GNOME) workstation that runs many Claude Code sessions: Ghostty, Zellij, Zed, keyboard,
`aiw save` / `aiw restore`, the Zellij tab status hook. Overview — `README.md` (English) / `README.ru.md` (Russian).

## Rules

- **Live config → copy in the repo → commit.** Programs read `~/.config/...`; the repo keeps copies. Before editing, `diff`
  the live file against the copy: Zed and the user change settings themselves — pull the live file in first, never overwrite.
- **Personal data stays out of git.** Per-user settings live in `~/.config`
  (`claude-tab-status.conf`); the repo ships `*.example`. No work domains, hosts, IPs, names or tokens in files or commits —
  run `aiw public-check` before committing (the git hook does it too).
- After editing Ghostty — `ghostty +validate-config`; open windows reload with `Ctrl+Shift+,`.
- Tests: `bash tests/tab-hook.test.sh && bash tests/snapshot.test.sh`.
- Docs come in two languages: English `*.md` is the main one, Russian `*.ru.md` sits next to it — change both.
  Explain why, give a check and a rollback: the docs are written for someone new to Linux.
- Commits — English, imperative mood.
- Every new keyboard shortcut goes into `terminal/README.md` (and `.ru.md`).
