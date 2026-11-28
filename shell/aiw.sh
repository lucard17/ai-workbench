# ai-workbench shell setup. Source it from ~/.bashrc or ~/.bash_aliases:
#   . ~/path/to/ai-workbench/shell/aiw.sh
# Short names for the aiw commands and a clean window title inside Zellij. Guide: terminal/README.md.

cr()  { aiw tab "$@"; }
crl() { aiw tabs "$@"; }
restore() { aiw restore "$@"; }

# Window title = Zellij session name only (20.11.2026).
# Zellij titles the Ghostty window "<session> | <pane title>", or just "<session>" when the pane has no title.
# Pane titles come from bash (Ubuntu PS1 sets "user@host: dir") and from Claude Code — switch both off inside Zellij.
if [ -n "$ZELLIJ" ]; then
    PS1="${PS1#\\\[\\e\]0;*\\a\\\]}"
    export CLAUDE_CODE_DISABLE_TERMINAL_TITLE=1
fi
