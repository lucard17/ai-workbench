# aiw tab / aiw tabs — one Zellij tab = one named Claude conversation (sourced by bin/aiw).
#   aiw tab <name>   resume the Claude conversation named <name> (the name from /rename) and give the current Zellij tab
#                    the same name; a new name → Claude starts a new conversation with that name.
#   aiw tab          pick a conversation from Claude's list (tab name is not changed).
#   aiw tabs         recent named conversations: last activity, name, folder.
# Why: after a reboot Zellij brings tabs back as "Tab #N" running a plain `claude`, so the name and the conversation are
# lost. A tab started via `aiw tab <name>` keeps the name in Zellij's saved layout.
# Claude is started as $AIW_CLAUDE (default `claude`): a script does not see your shell aliases.
# shellcheck disable=SC2086
AIW_CLAUDE="${AIW_CLAUDE:-claude}"

aiw_tab() {
    if [ -z "${1:-}" ]; then
        $AIW_CLAUDE -r
        return
    fi
    [ -n "$ZELLIJ" ] && zellij action rename-tab "$1"
    local dir
    dir=$(aiw_tabs --names | awk -F'\t' -v n="$1" '$1 == n { print $2; exit }')
    if [ -n "$dir" ]; then
        # Claude looks up conversations by the folder it was started in
        cd "$dir" || return
        $AIW_CLAUDE -r "$1"
    else
        $AIW_CLAUDE -n "$1"
    fi
}

aiw_tabs() {
    python3 -I - "$@" <<'PY'
import json, os, sys, glob, time
names_only = "--names" in sys.argv[1:]
rows = {}
for f in glob.glob(os.path.expanduser("~/.claude/projects/*/*.jsonl")):
    if time.time() - os.path.getmtime(f) > 14 * 86400:
        continue
    title = cwd = None
    try:
        for line in open(f, errors="ignore"):
            if '"custom-title"' in line or '"cwd"' in line:
                try:
                    o = json.loads(line)
                except ValueError:
                    continue
                if o.get("type") == "custom-title":
                    title = o.get("customTitle")
                if o.get("cwd") and not cwd:
                    cwd = o["cwd"]
    except OSError:
        continue
    if title:
        m = os.path.getmtime(f)
        if title not in rows or rows[title][0] < m:
            rows[title] = (m, cwd or "")
for title, (m, cwd) in sorted(rows.items(), key=lambda r: -r[1][0]):
    if names_only:
        print(f"{title}\t{cwd}")
    else:
        print(f"{time.strftime('%d.%m %H:%M', time.localtime(m))}  {title:28} {cwd.replace(os.path.expanduser('~'), '~')}")
PY
}

