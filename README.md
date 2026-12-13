# Saarathi — education loan, by voice or by typing

An Android app (Flutter) for an education loan application. The borrower answers every question by
**speaking or typing, in any language Sarvam understands**, with the app itself in **English or Hindi**.
Two internal roles then work the same application on the same phone: a **Verifier** checks the
answers and can send sections back, and an **Approver** sanctions or rejects.

The backend is mocked: a local SQLite database (drift) behind repository interfaces, so a real API can
replace it without touching the UI.

**Stack:** Flutter · Dart · flutter_bloc · go_router · get_it · drift (SQLite) · Sarvam speech-to-text and
text-to-speech · local notifications

## Download

From the [latest release](https://github.com/parthjrana01/saarathi-voice-loan/releases/latest), download
`app-arm64-v8a-release.apk` (most phones, smaller) or `app-release.apk` (universal, works on any Android
phone), and open it on the phone (allow installs from this source when asked). Voice answers need a
[Sarvam AI](https://www.sarvam.ai) API key, entered in the app; everything else works without one.

---

## Design

The product was planned before any code: a product spec ([PRD](docs/PRD.md): flow, statuses, every
question and why it's asked), a technical design ([LLD](docs/LLD.md): architecture, data model,
transition rules, voice pipeline), and these screen prototypes for the main flow.

The app was then built with Claude Code from those documents, following the build order in the LLD.
[CLAUDE.md](CLAUDE.md) holds the rules it worked under: clean architecture, no API key in code,
`flutter analyze` and a successful build after every block. Each block was then tested and tuned on a
real phone, so small details in the built app differ from the prototypes.

| Choose a role | Mobile + OTP | Profile setup | Home |
| --- | --- | --- | --- |
| <img src="screenshots/01-role.png" width="200" alt="Choose a role"> | <img src="screenshots/02-login.png" width="200" alt="Mobile + OTP"> | <img src="screenshots/03-setup.png" width="200" alt="Profile setup"> | <img src="screenshots/04-home.png" width="200" alt="Home"> |

| Sections | Speak an answer | Documents | Review & submit |
| --- | --- | --- | --- |
| <img src="screenshots/05-overview.png" width="200" alt="Sections"> | <img src="screenshots/06-question.png" width="200" alt="Speak an answer"> | <img src="screenshots/07-documents.png" width="200" alt="Documents"> | <img src="screenshots/08-review.png" width="200" alt="Review & submit"> |

| Evaluator queue | Verifier review | Approver |
| --- | --- | --- |
| <img src="screenshots/09-queue.png" width="200" alt="Evaluator queue"> | <img src="screenshots/10-verifier.png" width="200" alt="Verifier review"> | <img src="screenshots/11-approver.png" width="200" alt="Approver"> |

---

## Product decisions and why

**Why an education loan.** Every application involves two people: a student who is comfortable in
English, and a parent co-borrower who is often more comfortable in their own language. Voice in your own
language solves a real problem here; it isn't decoration.

**Speak or type, on every question.** Answer mode is chosen at setup and can be changed at any time.
Voice is the default because it is the harder path to get right. Choices (gender, course level) are
chips, money uses a keypad with Indian digit grouping, and dates use pickers. Every one of them can also
be answered by voice ("Or say it instead"). When a borrower speaks a choice, date or amount, the
verifier picks the exact value from what was said, using the same chips, picker or amount field.

**What the borrower said, and what it means.** Each spoken clip goes to Sarvam speech-to-text twice, in
parallel: once to *transcribe* (the original words and detected language) and once to *translate* into
English (for names, *translit* into English letters instead, so "राहुल" becomes "Rahul" and not a
translation). The borrower sees both. The verifier sees both side by side and writes the verified value.
Nothing spoken is silently rewritten.

**No waiting on the network.** Recording and processing are separate. The borrower can move to the next
question while a clip is processing. A strip shows what is still pending, and failures can be retried
(the audio is kept) or answered again by voice or text.

**Hands-free in Speak mode.** The guide reads each question aloud. When it finishes, the mic opens on its
own and closes when the borrower stops talking (silence detection calibrated to the room). If nobody
speaks for 7 seconds, nothing is sent: the app says "Didn't catch that". Done, typing, or leaving the
question always wins over automation.

**Progress that lowers anxiety.** *Saarathi* means *charioteer*, so progress is a road with one
checkpoint per step, a chariot at the borrower's position and their college at the end. It shows %
complete and "about N min left", plus one line of encouragement at halfway. There are no points,
streaks or countdowns: this is a borrowing decision, not a game.

**Why we ask.** Every section explains in one line why the lender needs it. Questions for the parent
are tagged "Ask your parent".

**Sections, not a wall of questions.** There are six steps: About you, Your course, Loan needs,
Co-borrower, Documents, Review. Each one unlocks when the one before it is complete. Finishing a
section plays a short moment on the overview: the section gets its tick, the chariot rolls to the next
checkpoint, the next section unlocks and opens. Answers save as you
go, Home always has a resume card with the last activity, and Account → My loans lists every
application with its status.

**Correction loop, not rejection.** The Verifier approves or sends back each section with a message. The
borrower can then edit only the sent-back sections, and on resubmission the verifier sees what changed.
Editing an answer clears its earlier verification, so a stale "verified" can't survive.

**Every change is on the record.** Every write that changes an application also updates its last
activity and adds an activity event in the same transaction. Status changes go through a single
transition table (draft → submitted → needs correction / verified → sanctioned / rejected), so no screen
can skip a step. This powers the resume card, the approver's timeline and the notifications.

**Notifications.** The borrower is notified when a section is sent back, and when the application is
verified, sanctioned or rejected, in the borrower's own language, even while the evaluator is signed in
on the demo phone. Tapping one opens the application. If the borrower leaves a draft half done, one
reminder arrives 10 minutes later: "Only 2 questions left in Your course". Coming back or submitting
cancels it.

**PAN reuse.** Documents belong to the user. A returning borrower's new application starts with their
earlier PAN already attached, and they can replace it.

**Config, not code.** All questions and documents live in `assets/config/education_loan.json` with
English and Hindi labels, "why we ask" lines, input types, validation and who answers. A question can be
switched off with `"enabled": false` (its text and audio stay), and a new loan type is a new JSON file.

**Short where it can be.** Loan needs asks only the total course fee and the loan amount. Living costs,
scholarships / family share and career plans are switched off: the verifier can ask for them, and every
extra money question is a chance to drop off.

---

## How to run

Requirements: Flutter 3.50+ (Dart 3.14), Android SDK with platform 37, an Android phone with USB
debugging (emulator microphones are unreliable for voice).

```sh
flutter pub get
flutter run                        # or: flutter build apk --release
```

Generated code (translations and the drift database) is committed. Regenerate it only after changing
the ARB files or the database tables:

```sh
flutter gen-l10n                   # after editing lib/core/l10n/*.arb
dart run build_runner build        # after editing lib/core/db/tables.dart
```

### Demo path
1. **Borrower** → any 10-digit mobile starting 6–9 → OTP **123456** (success) or **000000** (shows the
   failure state).
2. New mobile → profile setup (name, app language, Speak or Type) → Home → Start application.
3. The first time you use the mic, paste your Sarvam API key (see below).
4. Submit → Account → Log out → **Evaluator** → Verifier tab → review, send a section back or verify.
5. Log out → Borrower (same mobile) → fix the sent-back section → resubmit.
6. Evaluator → verify → **Approver** tab → Approve · sanction or Reject.

### Guide voice
The guide's question audio is already bundled (44 clips including switched-off questions, Sarvam Bulbul v3, voice "shubh"). To
regenerate it after changing question text:

```sh
dart run tool/generate_guide_audio.dart   # key from SARVAM_KEY or a git-ignored .env
```

If a clip is ever missing, the app skips the guide's voice for that question and opens the mic straight
away.

---

## Sarvam API key handling

- The key is **typed or pasted at runtime** into a bottom sheet (first mic tap, or Account → Voice key).
- By default it is **held in memory only** and gone when the app process ends.
- **"Remember on this device"** (off by default) stores it in Android Keystore-backed secure storage.
  Turning it off or tapping **Forget key** deletes it.
- **Test key** sends a bundled one-second silent WAV: "Key works" means HTTP 200, "Sarvam rejected
  this key" means 401/403.
- The key is never in source code, assets, a committed `.env` or SQLite, and is never logged.
- **Known risk:** for the demo, the key lives on the phone. In production a small backend proxy would
  hold it and the app would never see it.

---

## What's mocked

| Real system | In this build |
| --- | --- |
| Backend and database | Local SQLite (drift) behind repository interfaces |
| OTP login | Static codes: 123456 succeeds, 000000 fails |
| Evaluator accounts | Two mock profiles (Verifier, Approver) picked from tabs, no login |
| Push notifications | Local notifications on the same device |
| Document upload | Photos copied into app storage; no OCR or quality checks |
| Speech-to-text | **Real**: Sarvam `saaras:v4`, transcribe and translate/translit in parallel |
| Guide voice | **Real**: pre-generated once with Sarvam Bulbul, bundled as assets |

---

## Roadmap (designed, not built)

| Item | Why it's not in this build |
| --- | --- |
| Backend proxy for Sarvam and a real API | The biggest production gap: it removes the key from the phone. Out of scope for a mocked backend. |
| Value extraction from speech ("paanch lakh" → ₹5,00,000) | Needs a reliable parser per language. The verifier fills values for now, and that keeps a human in the loop on money. |
| Hand the phone to the parent for the co-borrower step, with its own answer language | Answers can already be in any language; a proper handover needs its own UI language and consent screen. |
| Photo quality checks (blur, glare, edges) and reading PAN from the photo | Needs on-device ML or a vision API; a bad photo can be sent back by the verifier today. |
| Application strength meter, DigiLocker prefill | DigiLocker needs a partner integration; a strength meter needs real credit rules. |
| More loan types, separate DV / CM / CC evaluator roles | The config and transition table are ready for them; the roles need real policy. |
| Tuned silence detection, real guide animations | Thresholds need testing on many phones and rooms; the Lottie is a placeholder pulse. |
| Automated tests and CI | Next step once the flows settle. |

---

## Architecture

Clean architecture per feature (`presentation → domain → data`), with presentation never importing data.

- **State:** flutter_bloc (Cubits) + equatable. Blocs subscribe to drift watch streams, so every screen
  updates live, including across the borrower and evaluator roles.
- **DI:** get_it, registered by hand in `lib/core/di/injection.dart`.
- **Navigation:** go_router, with session redirects (role, login) and route guards (ownership, section
  locks, evaluator status).
- **Data:** drift with seven tables (users, app_session, applications, section_states, answers,
  documents, activity_events). Repositories return domain entities and `Result<T>` / `AppFailure`.
  Timestamps are UTC epoch ms; ids are UUID v4.
- **Voice:** `RecordAudioCapture` records 16 kHz mono WAV with silence detection.
  `VoiceAnswerCoordinator` is an app-wide singleton, so a clip keeps processing after the borrower
  leaves the screen. `SarvamClient` makes the two parallel calls and never sends `sample_rate`.
- **Localization:** ARB files in English and Hindi (real Devanagari), with no question text in widgets.

```
lib/
  core/        db, di, router, theme, l10n, notifications, audio, error, utils
  shared/      widgets (ChariotProgress, guide avatar, buttons, cards)
  features/
    session/   role selection, session state, users
    auth/      mock OTP login, profile setup
    home/      resume card, account
    journey/   config, overview, question, review, transitions
    voice/     recording, silence detection, Sarvam client, key store
    documents/ capture, storage, PAN reuse
    evaluator/ queue, verifier review, approver decision
    activity/  event log, timeline
```

---

## License

Shared for demonstration purposes. Not affiliated with any lender.
