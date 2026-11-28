#!/usr/bin/env bash
# Regression for aiw restore × return recipe: location — from the snapshot, folder/role/flags — from the recipe,
# conversation — the fresher of the two; without a recipe — as in the snapshot. Run: bash tests/snapshot.test.sh
set -uo pipefail
here=$(cd "$(dirname "$0")/../lib" && pwd); T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
mkdir -p "$T/recipes"
cat > "$T/recipes/reviewer.json" <<'J'
{"version": 1, "name": "reviewer", "session_id": "NEW", "cwd": "/p/other", "agent": "reviewer", "kind": "interactive",
 "args": ["--dangerously-skip-permissions", "--plugin-dir", "/x"], "updated": "2026-11-28T12:00:00+0300"}
J
AIW_RECIPES="$T/recipes" HOME="$T" python3 - "$here/aiw-snapshot" <<'P'
import importlib.machinery, importlib.util, sys
l = importlib.machinery.SourceFileLoader("aiw", sys.argv[1]); m = importlib.util.module_from_spec(importlib.util.spec_from_loader("aiw", l)); l.exec_module(m)
def sess(): return {"name": "mp", "tabs": [{"name": "t", "panes": [
    {"claude": {"session_id": "OLD", "name": "reviewer", "cwd": "/p/mp", "args": ["--agent", "reviewer"]}},
    {"claude": {"session_id": "S2", "name": "no-recipe", "cwd": "/p/a", "args": ["--agent", "devops"]}}, {}]}]}
fails = 0
def ok(got, want, what):
    global fails
    if got != want: fails += 1; print(f"FAIL: {what}: {got!r} != {want!r}")
s = sess(); m.apply_recipes(s, "2026-11-28T11:00:00")
c = s["tabs"][0]["panes"][0]["claude"]
ok(c["cwd"], "/p/other", "folder from the recipe")
ok(c["args"], ["--plugin-dir", "/x", "--agent", "reviewer"], "recipe flags without bypass + role")
ok(c["session_id"], "NEW", "recipe fresher than the snapshot — its conversation")
ok(s["tabs"][0]["panes"][1]["claude"]["args"], ["--agent", "devops"], "no recipe — as in the snapshot")
ok(s["tabs"][0]["panes"][2], {}, "empty pane untouched")
s = sess(); m.apply_recipes(s, "2026-11-28T13:00:00")
ok(s["tabs"][0]["panes"][0]["claude"]["session_id"], "OLD", "snapshot fresher than the recipe — conversation from the snapshot")
ok(m.recipe("../etc"), None, "name with / — not a path")
print(f"snapshot: fail={fails}"); sys.exit(1 if fails else 0)
P
