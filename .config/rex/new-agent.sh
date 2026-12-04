#!/bin/sh
# Runs in a fresh tab opened by the New Agent action (shift+cmd+a) in init.lua.
# Asks for the agent's name in the terminal font (Rex's palette is too small),
# names the tab, then starts Claude Code. An empty name closes the tab.
# Claude replaces this script, so quitting it leaves you at a shell prompt here.

win=$(rex block inspect "$REX_BLOCK" | awk '/^window:/ {print $2}')

printf 'agent name: '
IFS= read -r name || name=
if [ -z "$name" ]; then
  exec rex window close "$win"
fi

rex window rename "$win" "$name" >/dev/null
clear
exec claude
