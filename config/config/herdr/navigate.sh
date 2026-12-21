#!/usr/bin/env bash
# ctrl+h/j/k/l in herdr, the way the tmux setup did it:
#   nvim in the pane        -> nvim gets the key (it moves between its own splits)
#   a pane in that direction -> focus it
#   nothing that way        -> the program gets the key (ctrl+l still clears)
# Bound from config.toml. Needs jq. Adapted from smart-splits.nvim v2 (MIT).

dir="${1:?usage: navigate.sh left|down|up|right}"
herdr="${HERDR_BIN_PATH:-herdr}"
pane="${HERDR_ACTIVE_PANE_ID:?}"

case "$dir" in
  left) key=ctrl+h ;; down) key=ctrl+j ;; up) key=ctrl+k ;; right) key=ctrl+l ;;
  *) exit 2 ;;
esac

if "$herdr" pane process-info --pane "$pane" 2>/dev/null |
  jq -e '.result.process_info.foreground_processes[]?.name
         | test("^g?(view|l?n?vim?x?)(diff)?$")' >/dev/null 2>&1; then
  exec "$herdr" pane send-keys "$pane" "$key"
fi

moved=$("$herdr" pane focus --direction "$dir" --pane "$pane" 2>/dev/null |
  jq -r '.result.focus.changed // false' 2>/dev/null)
[ "$moved" = true ] || exec "$herdr" pane send-keys "$pane" "$key"
