#!/bin/sh
# prefix+a: ask for a name, open a tab with that name in the current space, start Claude Code in it.
herdr=${HERDR_BIN_PATH:-herdr}

printf 'agent name: '
read -r name
[ -n "$name" ] || exit 0

pane=$("$herdr" tab create --workspace "$HERDR_ACTIVE_WORKSPACE_ID" \
  --cwd "${HERDR_ACTIVE_PANE_CWD:-$PWD}" --label "$name" --focus |
  jq -r '.result.root_pane.pane_id')
"$herdr" pane run "$pane" claude >/dev/null
