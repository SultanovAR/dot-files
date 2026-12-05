#!/bin/sh
# Re-print a Claude Code conversation at the pane's current width.
# Started by the cmd+w close_pane action in init.lua.
#
# Classic mode (/tui classic) prints text once, at the width the pane had then,
# so a resize leaves it mangled. This does what /exit + claude --resume <id>
# does by hand: quit Claude, clear the old text, resume the same conversation
# (with the same flags), which prints it again at the new width.
#
# It does nothing unless Claude is idle in classic mode, so it never cuts off
# a running task or a question waiting for you. Anything half-typed is lost.
#
#   claude-redraw.sh BLOCK_ID              redraw now (by hand)
#   claude-redraw.sh BLOCK_ID OLD_COLUMNS  wait for the layout to settle, then redraw
#                                          only if the width changed (cmd+w)
set -u
PATH="/usr/bin:/bin:/opt/homebrew/bin:$PATH"
rex=$(command -v rex ||
  echo "$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex")
b=${1:?usage: claude-redraw.sh BLOCK_ID [OLD_COLUMNS]}
old_cols=${2:-}

call() { "$rex" block call -b "$b" "$@"; }
claude_running() { [ "$(call process | jq -r '.foreground.name // ""')" = claude ]; }

if [ -n "$old_cols" ]; then
  sleep 0.8
  [ "$(call size | jq -r '.columns')" != "$old_cols" ] || exit 0
fi

claude_running || exit 0
[ "$(call modes | jq -r '.screen')" = primary ] || exit 0 # fullscreen mode redraws itself
state=$(call program_status | jq -r '[.records[] | select(.app == "claude-code") | .state][0] // "idle"')
case "$state" in working | blocked) exit 0 ;; esac
# Reported by Claude's Rex hook: claude --resume <id> plus the flags it was started with.
# Plain words stay as they are; anything else is shell-quoted.
cmd=$(call program_resume_records | jq -r '
  [.records[] | select(.chosen and .trusted)][0].command // empty
  | map(if test("^[A-Za-z0-9_./:=@+-]+$") then . else @sh end) | join(" ")')
[ -n "$cmd" ] || exit 0

# Quit with ctrl+c (the first clears a half-typed prompt, the next ones quit).
# Unlike /exit, it leaves nothing in the conversation.
i=0
while claude_running; do
  i=$((i + 1))
  [ "$i" -le 25 ] || exit 1 # Claude didn't quit within ~10s; leave it alone
  [ $((i % 5)) -eq 1 ] && "$rex" send-key -b "$b" ctrl+c
  [ $((i % 5)) -eq 2 ] && "$rex" send-key -b "$b" ctrl+c
  sleep 0.2
done

call clear >/dev/null
"$rex" send -b "$b" " $cmd" # leading space keeps it out of zsh history
"$rex" send-key -b "$b" enter
