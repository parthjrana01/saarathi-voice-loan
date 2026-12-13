# Saarathi — instructions for Claude Code

## What this is
A Flutter (Android) education-loan application where the borrower answers questions by typing or
speaking (Sarvam speech-to-text, transcript + translation), in English or Hindi, and two evaluators
(Verifier, Approver) review it.

## Source of truth — read before writing code
- docs/PRD.md — product flow, statuses, full question list (22 questions + 2 documents), "why we ask" lines
- docs/LLD.md — architecture, folders, packages, DB schema, repositories, config JSON shape,
  voice module spec, blocs, transition rules, notifications, build order
- docs/saarathi-screens/ — one .dc.html per screen + README.md mapping files to Flutter screens
  and listing design tokens. Read the inline styles for layout, spacing, sizes, colours.
  Ignore the prototype wrapper syntax (<x-dc>, <sc-if>, <sc-for>, DCLogic, support.js).

If the docs conflict or something is unspecified, prefer the LLD, then the PRD, then the screens.
If it's still unclear and the choice is hard to undo, ask me; otherwise pick the simplest option
and note it in docs/DECISIONS.md (one line: decision + reason).

## Non-negotiables
- Clean architecture per feature: presentation → domain → data. Presentation never imports data.
- flutter_bloc + equatable, get_it (manual registration), go_router, drift (SQLite).
- Repositories return domain entities and Result<T>/AppFailure. Blocs subscribe to drift watch streams.
- Every application-changing write also updates applications.last_activity_at and logs an
  activity_events row in the same transaction.
- All status changes go through the TransitionApplication use case using the LLD's table.
- Questions come from assets/config/education_loan.json (shape in LLD). No question text hard-coded in widgets.
- All UI strings in ARB files (app_en.arb, app_hi.arb). Write real Hindi, not transliteration.
- Sarvam API key: entered at runtime, held in memory (SarvamKeyStore); optional secure storage
  only behind "remember on this device". NEVER put a key in code, assets, .env committed to git,
  or SQLite. Do not send the `sample_rate` field to Sarvam.
- Sarvam STT: POST https://api.sarvam.ai/speech-to-text, header api-subscription-key, multipart,
  file (WAV 16 kHz mono), model=saaras:v4, language_code=unknown, mode=transcribe for call A and
  mode=translate (or translit for name questions) for call B, both in parallel.
- Timestamps UTC epoch ms; IDs UUID v4.
- No tests, CI or Firebase for now.

## How to work
- Build the whole app, following the LLD's "Build order" blocks in sequence without stopping
  between them. Don't ask me to confirm each block.
- After each block, before moving on:
  1. run `dart run build_runner build --delete-conflicting-outputs` if drift changed,
  2. run `flutter analyze` and fix all errors and warnings,
  3. make sure `flutter build apk --debug` succeeds.
  Never start the next block on a broken build.
- Stop and ask me only for a decision that is hard to undo and genuinely ambiguous. Otherwise
  pick the simplest option, log it in docs/DECISIONS.md and continue.
- Keep docs/PROGRESS.md updated after each block: what's done, what to test on the phone,
  known issues. That's how I'll follow along.
- Small, readable files. No dead code, no TODO stubs.
- Don't add packages beyond the LLD list without noting why in docs/DECISIONS.md.
- Never run git commands that change history or state: no `git add`, `git commit`, `git stash`,
  `git checkout`, `git reset`, branch creation or push. Leave all changes uncommitted in the
  working tree. Read-only git commands (`git status`, `git diff`) are fine.