---
name: stardate
description: Weekly work log with tool-picked highlights, derived from tooling (GitHub, Claude transcripts, notes). Use when the user says "stardate", "work log", "highlights", "weekly update", "log this win", or asks to run, add to, or export the weekly log. Subcommands - /stardate [week], /stardate add "<text>", /stardate export <range>, /stardate publish <week>.
---

# stardate

Thin wrapper over `~/Projects/feats-of-merit/tools/stardate/` (repo `benjfactor/feats-of-merit`). Derive, do not record: evidence comes from GitHub, Claude Code transcripts and notes. Never use the word "brag". No em-dashes in anything written for Benj.

## /stardate [YYYY-WNN]
Run `~/Projects/feats-of-merit/tools/stardate/weekly.sh [--week YYYY-WNN]` (default: previous ISO week). Takes about a minute and opens a draft PR on `weekly/YYYY-WNN`. Add `--dry-run` to look first (output under `~/Library/Caches/stardate/<week>/out/`). It exits quietly if that week's branch or PR already exists; report the existing PR in that case (`gh pr list --head weekly/<week> --state all`).

## /stardate add "<text>"
Append one line verbatim, prefixed `- YYYY-MM-DD HH:MM  `, to `notes/<current ISO week>.md` in `~/Projects/feats-of-merit` (create the file and `notes/` if needed). Decision: the file stays local and uncommitted in the stable checkout; the next weekly run reads it (`collect_notes.sh`). Do not commit, push, or switch branches there. Use `date +%G-W%V` for the week and `date '+%Y-%m-%d %H:%M'` for the stamp. Confirm in one line.

## /stardate export <range>
Range is a date range (`2026-07-01..2026-09-30`), a quarter (`2026-Q3`), or a week. Read each `log/YYYY/*.md` in range from `~/Projects/feats-of-merit` (`git -C ... show origin/main:...` for merged weeks; open `weekly/*` branches only if the user wants unmerged weeks). Collect each week's `## Highlights` bullets with their links, group them into themes, and write a short EM-ready markdown summary: themes first, each with its highlights and evidence links, then a line on friction worth knowing. Pull from `## What happened` only to fill a gap. Collaborative, modest tone; credit the group; no raw logs; under about 400 words. Save to `~/Library/Caches/stardate/export-<range>.md` and print it. Do not publish anywhere.

## /stardate publish <YYYY-WNN | pending>
Post a merged work log to Benj's vContent WSU series (`/benj-hingston/performance/weekly-status-updates/wsu-YYYY/wsu-YYYY-qN/`, page title `Stardate YYYY-WNN QJWK`, e.g. `Stardate 2026-W49 Q4W10`, under the quarter of the week's Friday; the date range stays in the body). Run `~/Projects/feats-of-merit/tools/stardate/publish.sh --week <week>` (or `--pending` for every merged log from 2026-W47 with no page; add `--dry-run` to see the plan first). Only the merged file on origin/main is used, so the week's PR must already be merged; if it is not, say so and stop. `## Also` is left out; new pages inherit access from the series. It is idempotent (the week is matched by its `YYYY-WNN` title token or an old-style Friday-dated title; matching pages are skipped, changed ones get a new revision). Report each page's title and URL from the output. A Monday 09:00 launchd job (`com.benj.stardate-publish`) publishes pending weeks and the draft runs Tuesdays 23:00, so this subcommand is for posting immediately after a merge. New pages are placed first in their folder.
