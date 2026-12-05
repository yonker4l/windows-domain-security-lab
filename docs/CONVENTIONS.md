# Repository conventions

## File naming
- Evidence: `evidence/pN-<phase>/pN-NN-<host>-<what>.<ext>` — e.g. `p4-03-win-nmap-nse.nmap`, `p6-19-dc01-audit.md`.
  The same name after the prefix in p4 and p6 = a before/after pair.
- KB articles: `kb/KB-0NN-short-symptom.md` (zero-padded, lowercase, hyphens).
- Tickets: `docs/tickets/TKT-0NNN-short-title.md`. Incidents: `incident/IR-0NN-short-title.md`.
- Scripts: `Verb-Noun.ps1` (approved PowerShell verbs) in `scripts/<build|lifecycle|audit|test|kali>/`.
- Prefer text exports (`-oA`, `Out-File`, CSV) over screenshots: text can be diffed between p4 and p6.

## Commit messages
One line, imperative, scoped:

```
scripts: add -WhatIf logging to New-EcorpUsers
evidence: add p4 nmap NSE output (redacted)
kb: add KB-001 locked out after wrong passwords
docs: add hardening change log rows for W1-W7
fix: correct gpresult scope in TKT-0001
```

`git log --oneline` should read as the build story.

## Provenance labels
Every sample output in the repo carries one label:
- **GENUINE** — I ran it; output pasted verbatim (redaction marked `[REDACTED]`).
- **ILLUSTRATIVE** — shape only; not a result.
- **FILL placeholder** (a square-bracket tag spelled F-I-L-L) — not done yet. None may remain on `main` after Phase 7.

## Sanitisation
- Only fictional E Corp data is published: `evilcorp.internal`, `ECORP`, `10.10.10.0/24`, users from `data/users.csv`.
- Never commit: passwords (including lab ones), activation codes, licence keys, Splunk/Nessus admin details,
  host PC name, Windows username, host IP/MAC, personal email, CIS Benchmark text (cite section numbers only).
- Unredacted originals stay in `C:\1c\P0\evidence-raw\` — outside the repo.
- Mark every redaction in text files as `[REDACTED]` so a reader knows something was removed.

## Screenshots
- Crop to the relevant window. Check taskbar, tray, tab bar and every window title before saving.
- About 1200 px wide. A box or arrow on the thing that matters.
- Alt text is mandatory: `![gpresult showing GPO-WS-Baseline filtered out: Denied (Security)](../evidence/p5-hardening/p5-05b-ws01-gpresult-denied.png)`
- Every screenshot gets one caption in the KB/report saying what to look at. No caption = decoration.

## KB articles
Every article starts from `templates/kb-template.md` and keeps all sections, even if a section is one line.
Test: a classmate who has never seen the lab can follow it cold.

## Before every commit
```
git status
git diff --staged                # read it, every time
git grep -nIiE "passw(or)?d\s*[:=]|activation|licen[cs]e.?key|BEGIN [A-Z ]*PRIVATE|@gmail" -- . ':!*.md'
git grep -n '\[FIL[L]'          # allowed while private; must be empty before going public ([L] stops this line matching itself)
```
Then read the changed `.md` files by eye (the first grep skips them because the docs discuss passwords).

## Saved at every build step
1. Evidence file `pN-NN-<host>-<what>.<ext>` in `evidence-raw/`.
2. One line in `CHANGELOG.md` (what was built, what broke, next).
3. A row in `docs/decision-log.md` (options, what I did, why, recommendation).
5. A row in `docs/hardening-change-log.md` for Phases 3 and 5 changes.
