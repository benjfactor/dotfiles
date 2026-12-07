---
name: stardate
description: Weekly work log with tool-picked highlights, derived from tooling (GitHub, Claude transcripts, notes). Use when the user says "stardate", "work log", "highlights", "weekly update", "log this win", or asks to run, add to, or export the weekly log. Subcommands - /stardate [week], /stardate add "<text>", /stardate export <range>.
---

# stardate

Thin wrapper over `~/Projects/feats-of-merit/tools/stardate/` (repo `benjfactor/feats-of-merit`). Derive, do not record: evidence comes from GitHub, Claude Code transcripts and notes. Never use the word "brag". No em-dashes in anything written for Benj.

## /stardate [YYYY-WNN]
Run `~/Projects/feats-of-merit/tools/stardate/weekly.sh [--week YYYY-WNN]` (default: previous ISO week). Takes about a minute and opens a draft PR on `weekly/YYYY-WNN`. Add `--dry-run` to look first (output under `~/Library/Caches/stardate/<week>/out/`). It exits quietly if that week's branch or PR already exists; report the existing PR in that case (`gh pr list --head weekly/<week> --state all`).

## /stardate add "<text>"
Append one line verbatim, prefixed `- YYYY-MM-DD HH:MM  `, to `notes/<current ISO week>.md` in `~/Projects/feats-of-merit` (create the file and `notes/` if needed). Decision: the file stays local and uncommitted in the stable checkout; the next weekly run reads it (`collect_notes.sh`). Do not commit, push, or switch branches there. Use `date +%G-W%V` for the week and `date '+%Y-%m-%d %H:%M'` for the stamp. Confirm in one line.

## /stardate export <range>
Range is a date range (`2026-07-01..2026-09-30`), a quarter (`2026-Q3`), or a week. Read each `log/YYYY/*.md` in range from `~/Projects/feats-of-merit` (`git -C ... show origin/main:...` for merged weeks; open `weekly/*` branches only if the user wants unmerged weeks). Collect each week's `## Highlights` bullets with their links, group them into themes, and write a short EM-ready markdown summary: themes first, each with its highlights and evidence links, then a line on friction worth knowing. Pull from `## What happened` only to fill a gap. Collaborative, modest tone; credit the group; no raw logs; under about 400 words. Save to `~/Library/Caches/stardate/export-<range>.md` and print it. Do not publish anywhere.
