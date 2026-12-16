#!/usr/bin/env bash
# open-in-dia.sh: open URLs as tabs in the user's existing Dia window,
# optionally in a named Dia profile (Dia's equivalent of Arc Spaces).
#
# Usage:
#   open-in-dia.sh [--profile NAME] <url> [url...]
#   open-in-dia.sh --list-profiles
#   open-in-dia.sh --list-tabs
#
# Dia 1.61+ ships Dia.sdef. It has no tab-group API, so grouping stays manual.
set -euo pipefail

case "${1:-}" in
  --list-profiles)
    osascript -e 'tell application "Dia" to get name of every profile of window 1' \
      | tr ',' '\n' | sed 's/^[[:space:]]*//'
    exit 0 ;;
  --list-tabs)
    osascript <<'APPLESCRIPT'
tell application "Dia"
  set out to ""
  repeat with t in tabs of window 1
    set out to out & (title of t) & (character id 9) & (URL of t) & linefeed
  end repeat
  return out
end tell
APPLESCRIPT
    exit 0 ;;
esac

profile=""
if [[ "${1:-}" == "--profile" ]]; then
  profile="${2:?--profile needs a name}"
  shift 2
fi
[[ $# -gt 0 ]] || { echo "usage: open-in-dia.sh [--profile NAME] <url> [url...]" >&2; exit 2; }

# No window yet: a plain open creates one (cannot target a profile).
win_count="$(osascript -e 'tell application "Dia" to count windows' 2>/dev/null || echo 0)"
if [[ "${win_count}" -eq 0 ]]; then
  open -a Dia "$@"
  exit 0
fi

osascript - "${profile}" "$@" >/dev/null <<'APPLESCRIPT'
on run argv
  set theProfile to item 1 of argv
  tell application "Dia"
    activate
    if theProfile is not "" then
      set found to false
      repeat with p in profiles of window 1
        if (name of p) is theProfile then
          focus p
          set found to true
        end if
      end repeat
      if not found then error "No Dia profile named " & theProfile
    end if
    repeat with i from 2 to count of argv
      tell window 1 to make new tab with properties {URL:(item i of argv)}
    end repeat
  end tell
end run
APPLESCRIPT
