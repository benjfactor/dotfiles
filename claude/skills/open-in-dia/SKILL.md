---
name: open-in-dia
description: Open one or more URLs in the user's Dia browser as tabs in the existing window, optionally in a named Dia profile (Vendasta, PR reviews, yeti). Also lists profiles and open tabs. Use whenever you open a link for this user (PRs, PR Studio, docs, dev servers, Drive files), or when they say "open in Dia", "open this in my browser", "open these tabs", or ask what tabs they have open.
---

# Open in Dia

Dia (`/Applications/Dia.app`) is the user's browser. Dia 1.61+ ships an AppleScript dictionary (`Dia.sdef`), so tabs can be placed and read, not just opened.

Dia **profiles** are the old Arc Spaces: `Vendasta`, `PR reviews`, `yeti`. A new tab lands in the active profile unless you pass `--profile`.

## Helper script

```bash
S="$HOME/.claude/skills/open-in-dia/open-in-dia.sh"
"$S" "<url>" ["<url>" ...]                   # tabs in the active profile
"$S" --profile "PR reviews" "<url>" [...]    # focus that profile first, then open
"$S" --list-profiles                          # one name per line
"$S" --list-tabs                              # title<TAB>url for window 1
```

The script uses the existing window and never opens a second one. If Dia has no window, it falls back to `open -a Dia` (no profile targeting). An unknown profile name exits with `No Dia profile named …`.

## Choosing the profile

- PRs and PR Studio pages go to `PR reviews` without asking.
- If the caller or user names a profile, use it.
- Otherwise, use the active profile. Do not ask.

## Limits

- **No tab groups.** `Dia.sdef` has no group class or command. To group tabs, tell the user to select them and group them by hand.
- Other scriptable actions: `focus` a tab or profile, `close` a tab, `move` a tab to another profile, and `execute` JavaScript in a tab. Example: `tell application "Dia" to close (every tab of window 1 whose URL contains "x")`.
- In AppleScript inside `tell application "Dia"`, `tab` means the Dia tab class. Use `character id 9` for a tab character.
