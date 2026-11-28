#!/usr/bin/env bash
# Regression for aiw tab-hook: tab name = session name; ✋ — only when the session waits for the user (permission
# dialog, elicitation, AskUserQuestion), cleared by an answer/end of call/end of turn; idle_prompt — not a mark; one
# notification per wait. Stub zellij and notify-send. Run: bash tests/tab-hook.test.sh
set -uo pipefail
here=$(cd "$(dirname "$0")/../lib" && pwd); pass=0; fail=0
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/.claude/sessions" "$T/run"
export HOME="$T" XDG_RUNTIME_DIR="$T/run" ZELLIJ=1 ZELLIJ_PANE_ID=7 ZELLIJ_BIN="$T/zellij" NOTIFY_BIN="$T/notify" FX="$T"
echo '{"sessionId":"S1","name":"hash","nameSource":"user"}' > "$T/.claude/sessions/1.json"
echo "Tab #1" > "$T/tab"
cat > "$T/zellij" <<'S'
#!/bin/sh
echo "$*" >> "$FX/zellij.calls"
case "$2" in
list-panes) printf '[{"id":7,"is_plugin":false,"tab_id":3,"tab_position":2,"tab_name":"%s"}]' "$(cat "$FX/tab")" ;;
rename-tab-by-id) echo "$4" > "$FX/tab" ;;
esac
S
printf '#!/bin/sh\necho "$*" >> "$FX/notify.calls"\n[ -f "$FX/click" ] && echo default && exit 0\n[ -f "$FX/hold" ] && sleep 30\nexit 0\n' > "$T/notify"; chmod +x "$T/zellij" "$T/notify"
h() { echo "$1" | python3 "$here/aiw-tab-hook"; sleep 0.3; }   # the notification is sent by a detached process
ok() { if [ "$1" = "$2" ]; then pass=$((pass + 1)); else fail=$((fail + 1)); echo "FAIL: $3 (got «$1», expected «$2»)"; fi; }
tab() { cat "$T/tab"; }
n() { [ -f "$T/notify.calls" ] && wc -l < "$T/notify.calls" || echo 0; }
h '{"session_id":"S1","hook_event_name":"SessionStart"}';                         ok "$(tab)" "💤 hash" "start — session name"
h '{"session_id":"S1","hook_event_name":"Notification","notification_type":"idle_prompt"}'; ok "$(tab)" "💤 hash" "idle_prompt — no mark"
ok "$(n)" 0 "idle_prompt — no notification"
: > "$T/zellij.calls"; h '{"session_id":"S1","hook_event_name":"PostToolUse","tool_name":"Bash"}'
ok "$(tab)" "🔨 hash" "tool — 🔨 working"
: > "$T/zellij.calls"; h '{"session_id":"S1","hook_event_name":"PostToolUse","tool_name":"Read"}'
ok "$(wc -l < "$T/zellij.calls")" 0 "repeat tool while 🔨 — zellij untouched"
h '{"session_id":"S1","hook_event_name":"PreToolUse","tool_name":"AskUserQuestion"}'; ok "$(tab)" "✋ hash" "AskUserQuestion — ✋"
ok "$(n)" 1 "one notification"; grep -q '✋ hash waiting for you: question' "$T/notify.calls"; ok $? 0 "notification with the session name (default texts)"
h '{"session_id":"S1","hook_event_name":"Notification","notification_type":"permission_prompt"}'; ok "$(n)" 1 "repeat in the same wait — no second notification"
h '{"session_id":"S1","hook_event_name":"PostToolUse","tool_name":"AskUserQuestion"}'; ok "$(tab)" "🔨 hash" "answer — ✋ cleared, 🔨 again"
h '{"session_id":"S1","hook_event_name":"Notification","notification_type":"permission_prompt"}'; ok "$(tab)" "✋ hash" "permission dialog — ✋"
ok "$(n)" 2 "new wait — new notification"
h '{"session_id":"S1","hook_event_name":"Stop"}';                                  ok "$(tab)" "💤 hash" "end of turn — cleared"
h '{"session_id":"S1","hook_event_name":"Notification","notification_type":"elicitation_dialog"}'; ok "$(tab)" "✋ hash" "elicitation — ✋"
h '{"session_id":"S1","hook_event_name":"UserPromptSubmit"}';                      ok "$(tab)" "🔨 hash" "user prompt — ✋ cleared, 🔨"
h '{"session_id":"S1","hook_event_name":"PreToolUse","tool_name":"Bash"}';         ok "$(tab)" "🔨 hash" "PreToolUse is not a question — status unchanged"
h '{"session_id":"S1","hook_event_name":"Stop"}';                                  ok "$(tab)" "💤 hash" "end of turn — 💤 idle"
echo '{"sessionId":"S2","name":"proj-4c","nameSource":"derived"}' > "$T/.claude/sessions/2.json"; echo "Tab #2" > "$T/tab"
h '{"session_id":"S2","hook_event_name":"PreToolUse","tool_name":"AskUserQuestion"}'; ok "$(tab)" "Tab #2" "unnamed session — leave the tab alone"
echo "Tab #1" > "$T/tab"; rm -f "$T/.claude/sessions/2.json"
# click on the notification — zellij to the session's pane; an answer before the click — the waiting process is cleared
: > "$T/zellij.calls"; touch "$T/click"
h '{"session_id":"S1","hook_event_name":"PreToolUse","tool_name":"AskUserQuestion"}'; sleep 0.5
grep -q 'action focus-pane-id terminal_7' "$T/zellij.calls"; ok $? 0 "click → focus-pane-id of own pane"
grep -q 'action go-to-tab 3' "$T/zellij.calls"; ok $? 0 "click → tab first (position 2 → go-to-tab 3)"
grep -q '"desktop-entry": GLib.Variant("s", "com.mitchellh.ghostty")' "$here/aiw-tab-hook"; ok $? 0 "notification is bound to Ghostty (GNOME raises the window; D-Bus — only live)"
h '{"session_id":"S1","hook_event_name":"Stop"}'; rm "$T/click"; touch "$T/hold"; : > "$T/zellij.calls"
h '{"session_id":"S1","hook_event_name":"PreToolUse","tool_name":"AskUserQuestion"}'
pid=$(cat "$T/run/claude-tab-mark/7"); kill -0 "$pid" 2>/dev/null; ok $? 0 "no click — the process waits"
h '{"session_id":"S1","hook_event_name":"PostToolUse","tool_name":"AskUserQuestion"}'; sleep 0.3
kill -0 "$pid" 2>/dev/null; ok $? 1 "answer — the waiting process is cleared"
grep -q focus-pane-id "$T/zellij.calls"; ok $? 1 "no click — focus untouched"
# ⏳ — waits for someone else (aiw wait): shown from the end of the declaring turn, cleared by anything that comes in
w() { CLAUDE_CODE_SESSION_ID=S1 python3 "$here/aiw-tab-hook" --wait "$@" >/dev/null; }
h '{"session_id":"S1","hook_event_name":"UserPromptSubmit"}'; w "devops: apply the firewall change"
h '{"session_id":"S1","hook_event_name":"PostToolUse","tool_name":"Bash"}'; ok "$(tab)" "🔨 hash" "wait declared — the turn goes on with 🔨"
h '{"session_id":"S1","hook_event_name":"Stop"}';                         ok "$(tab)" "⏳ hash" "end of the declaring turn — ⏳"
python3 "$here/aiw-tab-hook" --waits | grep -q 'hash.*devops: apply the firewall change'; ok $? 0 "aiw waits lists who and what"
h '{"session_id":"S1","hook_event_name":"UserPromptSubmit"}';             ok "$(tab)" "🔨 hash" "a message came in — ⏳ cleared, 🔨"
python3 "$here/aiw-tab-hook" --waits | grep -q 'nobody waits'; ok $? 0 "cleared wait is gone from the list"
w "l17: pick a variant"; h '{"session_id":"S1","hook_event_name":"Stop"}'; ok "$(tab)" "⏳ hash" "⏳ again"
h '{"session_id":"S1","hook_event_name":"PostToolUse","tool_name":"Read"}'; ok "$(tab)" "🔨 hash" "a new turn's tool call (peer message) — cleared"
w "x: y"; h '{"session_id":"S1","hook_event_name":"Stop"}'; h '{"session_id":"S1","hook_event_name":"Stop"}'
ok "$(tab)" "💤 hash" "a whole text-only turn after ⏳ — cleared, 💤"
w "x: y"; CLAUDE_CODE_SESSION_ID=S1 python3 "$here/aiw-tab-hook" --wait --clear >/dev/null; h '{"session_id":"S1","hook_event_name":"Stop"}'
ok "$(tab)" "💤 hash" "aiw wait --clear — no ⏳"
ZELLIJ_PANE_ID= CLAUDE_CODE_SESSION_ID=S1 python3 "$here/aiw-tab-hook" --wait "a: b" 2>/dev/null; ok $? 2 "outside a pane — code 2"

# custom marks from the config: work = ⚙️, wait empty → no mark; aiw save strips even a custom mark
printf 'work = ⚙️\n# idle = X\nwait =\nwaiting = ждёт тебя\nquestion = вопрос\n' > "$T/conf"; export TAB_STATUS_CONF="$T/conf"; : > "$T/notify.calls"
h '{"session_id":"S1","hook_event_name":"Stop"}'; ok "$(tab)" "💤 hash" "config: idle not set (comment) — default"
h '{"session_id":"S1","hook_event_name":"UserPromptSubmit"}'; ok "$(tab)" "⚙️ hash" "config: custom work mark"
h '{"session_id":"S1","hook_event_name":"PreToolUse","tool_name":"AskUserQuestion"}'; ok "$(tab)" "hash" "config: empty wait mark"
grep -q 'hash ждёт тебя: вопрос' "$T/notify.calls"; ok $? 0 "config: custom notification texts"
h '{"session_id":"S1","hook_event_name":"Stop"}'
python3 - "$here/aiw-snapshot" <<'P'; ok $? 0 "aiw save: tab_label without a mark"
import importlib.machinery, importlib.util, sys
l = importlib.machinery.SourceFileLoader("cws", sys.argv[1]); m = importlib.util.module_from_spec(importlib.util.spec_from_loader("cws", l)); l.exec_module(m)
assert m.tab_label({"name": "✋ hash", "panes": []}) == "hash"
assert m.tab_label({"name": "hash", "panes": []}) == "hash"
assert m.tab_label({"name": "♻️ hash", "panes": []}) == "hash"
assert m.tab_label({"name": "⚙️ hash", "panes": []}) == "hash"
assert m.tab_label({"name": "🔨 hash", "panes": []}) == "hash"
assert m.tab_label({"name": "⏳ hash", "panes": []}) == "hash"
P
echo "tab-hook: pass=$pass fail=$fail"; [ "$fail" -eq 0 ]
