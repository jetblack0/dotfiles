#!/bin/sh
# Run by herdr when it notices an agent in a pane. Nerd Font glyphs.
case "$HERDR_PLUGIN_EVENT_JSON" in
  *'"agent":"claude"'*)   icon="" ;; # cod-claude
  *'"agent":"codex"'*)    icon="" ;; # cod-openai
  *'"agent":"opencode"'*) icon="󰚩" ;; # md-robot
  *) # another agent: drop the logo of the one before it
    exec "$HERDR_BIN_PATH" pane report-metadata "$HERDR_PANE_ID" \
      --source agent-icon --clear-token icon ;;
esac
exec "$HERDR_BIN_PATH" pane report-metadata "$HERDR_PANE_ID" \
  --source agent-icon --token icon="$icon"
