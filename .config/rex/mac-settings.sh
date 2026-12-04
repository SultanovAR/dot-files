#!/bin/sh
# Save or restore Rex.app's look: pane style, pane headers, theme, tabs, and so on.
# init.lua can't hold these yet, so they live in mac-settings.plist next to it.
#
#   ./mac-settings.sh save    copy the current settings from Rex into mac-settings.plist
#   ./mac-settings.sh apply   write mac-settings.plist back into Rex (quit Rex first)
#
# Only your choices are saved. Window positions, alert history, update checks and
# server state stay out, so the file is safe to use on another Mac.
set -eu

DOMAIN=${REX_PREFS_DOMAIN:-com.superlogical.rex} # override only for testing
FILE="$(cd "$(dirname "$0")" && pwd)/mac-settings.plist"

SAVE='
import plistlib, sys
raw = sys.stdin.buffer.read()
prefs = plistlib.loads(raw) if raw.strip() else {}
# NS* is macOS window/panel state (window frames, the color picker), not a choice.
state_prefixes = ("NS", "SU", "RexSync.", "rex.", "Onboarding.", "Shortcuts.")
state_keys = {
    "Workspace.programActivitySeen", "Workspace.lastFocusedSession",
    "Workspace.launchKeyboardLayoutID", "Workspace.activityGroupingResetToPriority",
}
keep = {k: v for k, v in prefs.items()
        if not k.startswith(state_prefixes) and k not in state_keys}
with open(sys.argv[1], "wb") as f:
    plistlib.dump(keep, f, sort_keys=True)
print("saved %d settings to %s" % (len(keep), sys.argv[1]))
'

MERGE='
import plistlib, sys
raw = sys.stdin.buffer.read()
prefs = plistlib.loads(raw) if raw.strip() else {}
with open(sys.argv[1], "rb") as f:
    prefs.update(plistlib.load(f))
sys.stdout.buffer.write(plistlib.dumps(prefs))
'

case "${1:-}" in
save)
  defaults export "$DOMAIN" - 2>/dev/null | python3 -I -c "$SAVE" "$FILE"
  ;;
apply)
  if [ "$DOMAIN" = com.superlogical.rex ] && pgrep -xq Rex; then
    echo "Quit Rex first (cmd+q), then run this again. Your sessions come back when it restarts." >&2
    exit 1
  fi
  tmp=$(mktemp)
  trap 'rm -f "$tmp"' EXIT
  defaults export "$DOMAIN" - 2>/dev/null | python3 -I -c "$MERGE" "$FILE" >"$tmp"
  defaults import "$DOMAIN" "$tmp"
  echo "applied $FILE; start Rex to see it"
  ;;
*)
  echo "usage: $0 save | apply" >&2
  exit 2
  ;;
esac
