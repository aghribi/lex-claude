#!/usr/bin/env bash
# reading.sh: Claude's replies in Kicker's concentration reading, in a cmux
# browser pane beside the session (Kicker's web/claude.html and reading.js).
#
#   reading.sh open   From a Claude pane in cmux (`! cr`): open the reader
#                     split, zoomed to the window, on the last reply.
#                     cmux's cmd+shift+return gives the pane back.
#   reading.sh stop   Stop hook, every session: keep the final reply; push
#                     it to the session's reader when one is open.
set -u

STATE="$HOME/.claude/lex-claude/state/.reading"   # <session>.json reply, <session>.pane reader surface
PAGE="$HOME/.local/share/kicker/web/claude.html"
CMUX="${CMUX_BUNDLED_CLI_PATH:-/Applications/cmux.app/Contents/Resources/bin/cmux}"

# show({text, head}) in the reader; a reader closed by hand is forgotten.
push() {
  local sid="$1" surface
  surface=$(cat "$STATE/$sid.pane" 2>/dev/null) || return 0
  "$CMUX" browser --surface "$surface" eval "show($(cat "$STATE/$sid.json"))" >/dev/null 2>&1 \
    || rm -f "$STATE/$sid.pane"
}

case "${1:-open}" in
  stop)
    input=$(cat)
    sid=$(jq -r '.session_id // empty' <<<"$input")
    [ -n "$sid" ] || exit 0
    mkdir -p "$STATE"
    jq '{text: (.last_assistant_message // ""), head: ((.cwd // "" | split("/") | last) + " · " + (now | strflocaltime("%H:%M")))}' \
      <<<"$input" > "$STATE/$sid.json" 2>/dev/null || exit 0
    # In the background: the turn ends without waiting on cmux.
    [ -f "$STATE/$sid.pane" ] && { push "$sid" & } >/dev/null 2>&1
    exit 0 ;;
  open)
    sid="${CLAUDE_CODE_SESSION_ID:-}"
    [ -n "$sid" ] && [ -n "${CMUX_SURFACE_ID:-}" ] \
      || { echo "cr: run it from a Claude session in cmux (! cr)" >&2; exit 1; }
    [ -f "$PAGE" ] || { echo "cr: $PAGE missing; run make install in kicker" >&2; exit 1; }
    mkdir -p "$STATE"
    surface=$("$CMUX" browser open "file://$PAGE" --focus true | grep -o 'surface:[0-9]*' | head -1)
    [ -n "$surface" ] || { echo "cr: cmux opened no browser pane" >&2; exit 1; }
    echo "$surface" > "$STATE/$sid.pane"
    "$CMUX" browser --surface "$surface" wait --function 'typeof show === "function"' --timeout 5 >/dev/null
    [ -f "$STATE/$sid.json" ] && push "$sid"
    # No cmux command zooms a pane: its shortcut is sent to the focused one.
    # cmux can answer that focus did not move while it is still moving.
    "$CMUX" browser --surface "$surface" focus-webview >/dev/null 2>&1
    osascript -e 'tell application "System Events" to key code 36 using {command down, shift down}' >/dev/null ;;
  *) sed -n '2,10p' "$0" >&2; exit 2 ;;
esac
