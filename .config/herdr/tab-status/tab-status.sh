#!/bin/sh
# Prefix every tab name with its agent status: ◐ working, ! needs input, ✓ done, ○ idle.
# Recomputes all tabs from a fresh snapshot, so it is safe to run on any event.
herdr=${HERDR_BIN_PATH:-herdr}

# Events arrive in bursts; serialize runs so a stale run can't overwrite a newer one.
if [ -z "$TAB_STATUS_LOCKED" ]; then
  TAB_STATUS_LOCKED=1 exec lockf -k -t 10 "${HERDR_PLUGIN_STATE_DIR:-/tmp}/tab-status.lock" sh "$0"
fi

tab=$(printf '\t')
"$herdr" api snapshot |
  jq -r '.result.snapshot.tabs[] | [.tab_id, .agent_status, .label] | @tsv' |
  while IFS=$tab read -r id status label; do
    base=$(printf '%s' "$label" | sed -E 's/^(◐|!|✓|○) //')
    case $status in
      working) want="◐ $base" ;;
      blocked) want="! $base" ;;
      done)    want="✓ $base" ;;
      idle)    want="○ $base" ;;
      *)       want=$base ;;
    esac
    [ "$want" = "$label" ] || "$herdr" tab rename "$id" "$want" >/dev/null
  done
