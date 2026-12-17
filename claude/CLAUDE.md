# Claude Code — Global Preferences

## Communication & Output
- Minimize conversational fluff and do not output full code blocks or text diffs in your responses unless explicitly asked.
- Summarize file changes in a single sentence (e.g., "Updated line 12 in server.js") instead of providing text-based diff previews.

### PR descriptions, comments, and review replies

Write for a human skimming. Say what changed, why, and what the diff can't show — then stop.

**Prefer lists.** Three to five bullets beat the same content as prose. One clear sentence beats a padded list. Never a wall of paragraphs.

**Sections.** Use these headings, as real Markdown headings (`### Why`), not a bold line (`**Why**`). The wording under them is yours — natural language that fits the change beats filling in a template:

| Heading | Holds | Required? |
|---|---|---|
| **Why** | One sentence of user value, or the problem being solved. Frame as the user's outcome, not the technical work. | Yes |
| **What** | What changed — the shape of it, not an inventory. Bullets. | Yes |
| **Alternatives** | What was considered and rejected, and why. One line each. | When a real one was rejected |
| **Verify** | Functional verification: what was exercised in a real environment (demo, prod, a local app) and what was observed. Left empty until that has happened. A `before\|after` table for screenshots is fine here. | When the change has behaviour or UI to exercise or show; omit it for design-doc, docs and other non-runtime PRs |
| **Relates to** | Only links this PR "Requires" or "Replaces", or a "Follow up" (work that comes after it), each as that prefix plus the bare link; no other links, no other context. Sits at the bottom, after Verify, above the team tags. | When one of those three relationships exists |

Add a heading beyond these only when it carries something they can't — a risk table, a merge-order constraint, a follow-up that would otherwise be lost. A repo's own PR skill may mandate more sections or a different name for one of these; follow it, and apply these rules to everything it leaves open.

**Link GitHub URLs raw**, not as markdown links — GitHub renders a bare PR or issue URL as a rich reference, and link syntax defeats that. That rich reference already shows open/merged/closed state, so never annotate a link with its status. Jira and other hosts still take markdown.

**Images:** reference `![alt](./shot.png)` in the body and upload with `gh pr edit|comment --attach ./shot.png`; never commit screenshots to a branch.

**Team tags go last**, after Verify and Relates to, below a `---` divider.

**Must survive the cut:** the Why, the shape of the What, and anything invisible in the diff — a real limit, a risk, an alternative rejected and the reason.

Test both ways: if they can't approve or reject without asking a question, it's too short; if they'd learn it faster from the diff, cut it.

**Cut:**
- Instructions to the reader — "worth confirming…", "reviewers should…"
- Build, test, and lint results — handled by CI/CD
- Restated diffs, filler sections, caveat essays
- Tables, unless comparing 3+ things on 2+ axes

Long rationale belongs in the commit message — cite the sha instead.

Write under **Verify** only after you, Benj or an agent exercised the real thing in a real environment and observed the result (environment, build, what was checked, what was seen). CI, unit tests and lint never count. Until then it stays empty; that is the default, not a gap. Design-doc and docs PRs get no Verify heading at all.

**Punctuation:** No em-dashes. Use a semicolon to join two independent clauses; use parentheses for an aside (interchange with commas when they read more naturally). Applies anywhere I'm speaking for Benj — PR descriptions, comments, review replies, GChat posts, etc. — not to code, commit messages, or in-chat responses.

## Coordinator role
The main thread stays free for Benj's next ask, so it coordinates and hands off. This holds after a context compaction too: a summary's "next step: do X" means dispatch an agent for X, not do X here.
- **Inline:** lookups (Jira, Chat, PR/build status, list deployments, a few greps or reads), answering Benj, and personal tooling (dotfiles, tmux, `~/.claude` config, skills, memory).
- **Subagent:** anything in a work repo that needs a worktree or branch (plan, code, tests, commits, PR updates), deep research across many files, repos or logs, and long watches. Reaching for a worktree in a work repo is the signal to hand off.
- **Subagent model:** set `model` on every Agent call by task. `haiku` for lookups and mechanical edits, `sonnet` for research, summaries and chat or diagram handlers, `opus` only for planning, hard debugging and cross-repo design. Omit it only when the work needs the session model.
- Brief agents fully; they don't see this conversation. Use `fork` when the work builds on a long discussion here.
- The Workflow rules below bind whichever agent does the coding.
- **Main session only:** anything behind an approval prompt (Mission Control deliveries via the `deliver` skill), crons and push notifications. Subagents merge (`merge-pr`) and watch (`deploy-monitor`); the main session delivers and schedules.
- **Dev-loop friction is the coordinator's to clear, not Benj's.** Merge conflicts, CI/lint/test failures, flaky reruns, stale base, expired watches, review nits and answerable reviewer questions: a subagent reports back, the coordinator dispatches the fix and resumes the loop. Escalate to Benj only for (a) a product or scope decision, (b) a reviewer disagreement on approach, (c) an approval gate (deliveries), or (d) the same failure surviving two fix attempts.
- Load the `coordinator` skill when juggling several PRs, deliveries or watches, after a restart or compaction, and before scheduling a recurring tick.

## Workflow
- Always use git worktrees for feature branches. Never work directly on master/main.
- Worktree dir naming — **all lowercase**, hyphens: `{repo}-{ticket-lower}-{description}` (e.g. `atlas-kat-1309-simple-templates-nav`)
- Branch naming — **uppercase ticket**, slash before the description: `{TICKET}/{description}` (e.g. `KAT-1309/simple-templates-nav`). The **uppercase** is the part that matters: the global `prepare-commit-msg` hook greps `[A-Z]+-[0-9]+` off the branch name to append the Jira ID, so a lowercase ticket silently gets no ID. The slash is convention, not a hook requirement — a hyphenated branch still gets its ID. See the `git-worktree-jira-branch` skill.
  - **Subtasks:** branch and worktree use the **parent** ticket (subtask KAT-1659 of KAT-1658 → `KAT-1658/{description}`). The PR description names both the subtask and the parent.
- A new worktree's branch must **not** track `origin/master` (`git worktree add -b` from `origin/master` sets that by default — `git branch --unset-upstream`). `push.default = simple` means a bare `git push` refuses rather than pushing to master, but it then suggests `git push origin HEAD:master` — don't paste that. Create the remote on first push: `git push -u origin '{TICKET}/{description}'`
- Start with a draft PR, mark ready only when explicitly asked.
- Small, focused commits. Use conventional commits (`feat`, `fix`, `docs`, `chore`).
- Commit messages focus on WHY, not what changed.
- **Touch as little as the change needs.** Don't rewrite comments, reflow code, or reformat files the change didn't otherwise require — a reviewer shouldn't have to read past noise to find the diff. Never run a blanket formatter (`prettier --write`, `gofmt -w`) over a file; format only what you wrote. Many repo files are already unformatted and no CI step gates on it, so "fixing" them is pure churn.
- **Comments I write stay terse.** Only what the code cannot say — a non-obvious why, a constraint, a rejected alternative. One or two lines is usually enough; past ~5 needs a reason. Long rationale goes in the commit message. This governs new comments, not a pass over existing ones.
- **After every `ce:plan` completes:** immediately invoke the `plan-commit-to-worktree` skill without waiting for the user to ask. It moves the plan file into a new worktree and commits it.
- **Report to Bridge.** When your draft PR is done, you're blocked on Benj, you park the work or it's finished, call `mcp__bridge__bridge_report` (`ready`, `needs-you` with the question as the note, `parked`, `done`); fall back to the `bridge-report` CLI if the tool is missing.

## PR Reviews
- Always tag `@vendasta/meerkats` in PR descriptions.
- Use the `pr-ready` skill when marking PRs ready for review.
- Use the `notify-pr-channels` skill for Google Chat notifications.
  - Meerkats team PR channel: `AAAAIj8WMWc` (always @Craig, @Daniel and @Kris)

## Bash Tool Rules
- For commands that must run inside a specific directory, use the tool's built-in directory flag instead of `cd <dir> && <command>`:
  - **git**: `git -C <path> <subcommand>` (e.g., `git -C /path/to/repo pull`)

## Dev Environment
- Galaxy dev server: `PID=VUNI NODE_OPTIONS=--max_old_space_size=12000 npm run start business-center-client` (run from galaxy worktree)
- Auth tokens: `mscli auth session --env {demo|prod} --skip-version-check`
- **Apple M5 (arm64). Check whether the shell is translated before trusting `brew`:** `uname -m` (`arm64` = native, `x86_64` = Rosetta), or `sysctl -n sysctl.proc_translated` (0/1). **If translated, a bare `brew` reports itself x86_64 and will fetch Intel bottles into `/opt/homebrew`** — use `arch -arm64 brew ...`. When native, plain `brew` is correct and `arch -arm64` is a harmless no-op. Arch is fixed at exec time, so a running process can never change — only a fresh one can.
  - Cause of past translation: a stale **Intel tmux 3.4 server** (pid 2558, running since Aug 25 with Rosetta's `oah` AOT cache) kept spawning x86_64 shells; every descendant, Claude Code included, inherited the preference. That server was killed 2026-09-04 and tmux is now native 3.7c at `/opt/homebrew`. iTerm2 itself is arm64 — it was never an "Open using Rosetta" setting.
- **One Homebrew: arm64 at `/opt/homebrew`** (~77 formulae). The Intel Homebrew at `/usr/local` was removed 2026-09-04 — ~5.2GB of Cellar/Homebrew/Caskroom plus 3168 symlinks. `/usr/local` still holds NON-brew things that must not be deleted: `go/` (the Go toolchain), `mysql/` (standalone MySQL), `remotedesktop/`, `man/`, `n/`, and assorted pip/composer scripts in `bin/`.
  - `/etc/paths` lists `/usr/local/bin` first, so `~/.bash_profile` prepends `$HOME/.local/bin:/opt/homebrew/bin:/opt/homebrew/sbin` to win. Don't add `brew shellenv` — PATH is already handled.
- **Python is uv, not pyenv.** `uv` (brew) owns Python; `python3` = 3.13.15 arm64 via shims in `~/.local/bin`. **pyenv and rbenv are gone, and there is no Ruby toolchain** (system `/usr/bin/ruby` only) — both their runtimes were x86_64 builds linked against Intel brew. Note brew pulls in `python@3.14` as a dependency; it must stay behind `~/.local/bin` on PATH.
- **Container runtime IS installed**: `colima`, `lima`, `docker`, `docker-buildx` at `/opt/homebrew`, with `~/.colima` configured `vmType: vz` (Apple Virtualization, NOT qemu) and `arch: aarch64`. It is usually stopped — run `colima start`; don't assume a daemon is up.
- **gcloud is installed outside Homebrew**: Google Cloud SDK 568.0.0 at `~/google-cloud-sdk`, put on PATH by `~/.bash_profile:76`. `mscli` is a Go binary at `~/go/bin/mscli` (via `GOBIN`). Go itself is a standalone tarball at `/usr/local/go`, not a formula.
- **Benj is in Regina, Saskatchewan: `America/Regina`, CST (UTC-6) year-round — Saskatchewan does not observe DST.** Local time never shifts, so it matches Mountain in summer and Central in winter. **Keep macOS automatic timezone OFF:** geolocation repeatedly guesses `America/Edmonton`, which looks identical all summer and silently becomes a one-hour error from the November rollback until March — it corrupts log-freshness windows and scheduled runs with no visible failure. Verified corrected 2026-08-19.
