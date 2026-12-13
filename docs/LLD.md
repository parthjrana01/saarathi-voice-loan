# Saarathi Loan App — LLD

Dec 11, 2026 · @Parth Rana

Implementation spec for the Flutter app described in the Flow & Requirements doc. Written to be handed to Claude Code as-is.

## Stack and principles

Flutter (Android only) with clean architecture, Bloc, get\_it and GoRouter; SQLite through drift; no backend, no tests, no CI for this build.

- **Layers per feature:** `presentation` (screens, widgets, blocs) → `domain` (entities, repository interfaces, use cases) → `data` (drift DAOs, Sarvam client, asset loaders, repository implementations). Presentation never imports data.
- **One source of truth:** the database. Blocs subscribe to drift `watch` streams, so a status change by the Verifier updates the borrower's Home without manual refresh.
- **Backend-shaped repositories:** every repository returns domain entities and `Result<T>` (success or `AppFailure`). Swapping drift for a REST backend changes only `data/`.
- **Config-driven journey:** questions and sections come from `assets/config/education_loan.json`. In production this config would come from the backend, versioned per loan type.
- **Secrets:** the Sarvam key is entered at runtime and held in memory (optional Android Keystore via secure storage). Never in SQLite, assets or git.
- **Time:** all timestamps stored as UTC epoch milliseconds; formatted in local time in the UI.
- **IDs:** UUID v4 strings for every row.

## Project structure

Feature-first folders; shared infrastructure lives in `core/`.

```text
lib/
  main.dart                      # init DI, DB, notifications, runApp
  app.dart                       # MaterialApp.router, theme, locale from SessionCubit
  core/
    di/injection.dart            # get_it registrations
    router/app_router.dart       # GoRouter, routes, redirect guards
    db/app_database.dart         # drift database + tables + DAOs
    error/failure.dart           # AppFailure, Result<T>
    l10n/                        # app_en.arb, app_hi.arb (flutter gen-l10n)
    theme/                       # colors, text styles, spacing tokens
    notifications/notification_service.dart
    audio/guide_audio_player.dart
    utils/                       # uuid, clock, formatters
  features/
    session/                     # role selection, current user, UI language, answer mode
    auth/                        # mobile + mock OTP, profile setup
    home/                        # home screen, resume card, account tab
    journey/                     # config loading, overview, question screen, review, submit
      data/  config_loader.dart, application_repository_impl.dart
      domain/ entities (Application, Section, Question, Answer), repositories, use cases
      presentation/ overview/, question/, review/
    voice/                       # recorder, silence detection, Sarvam client, key store
    documents/                   # capture, storage, PAN reuse
    evaluator/                   # queue, verifier review, approver decision
    activity/                    # ActivityEvent log, timeline widget
  shared/widgets/                # ChariotProgress, GuideAvatar, StatusChip, PrimaryButton
assets/
  config/education_loan.json
  audio/{en,hi}/<questionId>.mp3 # pre-generated guide audio
  lottie/guide_talking.json, guide_idle.json
tool/
  generate_guide_audio.dart      # one-off script, run on laptop with the Sarvam key
```

## Packages

Use the latest stable versions at `flutter pub add` time; `record ^6.0.0` and `http ^1.2.2` are already verified against Sarvam.

| Purpose | Package | Notes |
| --- | --- | --- |
| State | flutter\_bloc, equatable | Cubit for simple screens, Bloc where events matter |
| DI | get\_it | Manual registration, no codegen |
| Routing | go\_router | Redirect guards for role and login |
| Database | drift, drift\_flutter, sqlite3\_flutter\_libs; dev: drift\_dev, build\_runner | Watch streams feed blocs |
| HTTP | http | Multipart upload to Sarvam (already tested) |
| Recording | record | WAV, 16 kHz, mono; amplitude stream for silence detection |
| Playback | just\_audio | Guide question audio from assets |
| Animation | lottie | Guide talking / idle |
| Camera | image\_picker | Camera source, gallery fallback |
| Files | path\_provider, path | Audio and document storage |
| Notifications | flutter\_local\_notifications, timezone, flutter\_timezone | Nudge + status updates |
| Secure key (optional) | flutter\_secure\_storage | Only when "remember key" is on |
| i18n | flutter\_localizations, intl | ARB files for en and hi |
| Misc | uuid, google\_fonts | Inter, Space Grotesk, Noto Sans Devanagari |

**Android permissions:** `RECORD_AUDIO`, `INTERNET`, `CAMERA`, `POST_NOTIFICATIONS` (Android 13+). Inexact scheduled notifications only, so no exact-alarm permission is needed.

## Core: DI, routes, localization, theme

**Dependency injection (`core/di/injection.dart`)**

- Singletons: `AppDatabase`, `NotificationService`, `GuideAudioPlayer`, `SarvamKeyStore`, `SarvamClient`, `AudioCaptureService`, `QuestionConfigLoader` (parses JSON once, caches).
- Lazy singletons: every repository (`UserRepository`, `ApplicationRepository`, `AnswerRepository`, `DocumentRepository`, `ActivityRepository`).
- Global cubit: `SessionCubit` (current role, current user, UI language, answer mode), provided above `MaterialApp.router`.
- Factories: every screen bloc, created in its route's `BlocProvider`.

**Routes (`core/router/app_router.dart`)**

| Path | Screen | Guard |
| --- | --- | --- |
| `/` | RoleSelectionScreen | none |
| `/login` | LoginScreen | role = borrower |
| `/setup` | ProfileSetupScreen | logged in, profile incomplete |
| `/home` | HomeShell (Home, Account tabs) | logged in, profile complete |
| `/application/:appId` | ApplicationOverviewScreen | owns application |
| `/application/:appId/section/:sectionId?q=:index` | QuestionScreen | section unlocked or sent back |
| `/application/:appId/documents` | DocumentsScreen | all question sections complete |
| `/application/:appId/review` | ReviewScreen | documents complete |
| `/evaluator` | EvaluatorQueueScreen (Verifier / Approver tabs) | role = evaluator |
| `/evaluator/verify/:appId` | VerifierReviewScreen | status = submitted |
| `/evaluator/approve/:appId` | ApproverScreen | status = verified |

The redirect guard reads `SessionCubit` state. A notification tap deep-links to `/application/:appId`.

**Localization:** `flutter gen-l10n` with `app_en.arb` and `app_hi.arb` for all UI strings. Question labels live in the config JSON (`label.en`, `label.hi`), not in ARB. Changing the language in `SessionCubit` rebuilds `MaterialApp` with the new `locale` and persists it on the `users` row.

**Theme:** tokens from the design canvas — ink `#14213D`, muted `#5B6475`, primary `#2647D9`, saffron `#E8892B`, success `#1F8A5B`, error `#B42318`, surface `#F3F5F9`, border `#E2E6EE`. Space Grotesk for headings, Inter for body, Noto Sans Devanagari as the fallback for Hindi text. Radius 12–20, primary button height 52, touch targets ≥ 44.

## Database schema and repositories

Seven drift tables. Enums are stored as text; timestamps as UTC epoch ms; IDs as UUID text.

```sql
users            (id PK, mobile UNIQUE, first_name, middle_name NULL, last_name,
                  email NULL, ui_language TEXT 'en'|'hi', answer_mode TEXT 'voice'|'typed',
                  created_at)

app_session      (key PK, value)          -- 'current_user_id', 'role' ('borrower'|'verifier'|'approver')

applications     (id PK, user_id FK, loan_type TEXT 'education', display_no TEXT  -- 'SA-1042'
                  status TEXT, current_section_id TEXT, created_at, submitted_at NULL,
                  last_activity_at, decision_reason NULL)
                  INDEX (user_id), INDEX (status)

section_states   (application_id FK, section_id TEXT, status TEXT, evaluator_message NULL,
                  updated_at, PK (application_id, section_id))

answers          (id PK, application_id FK, question_id TEXT, input_mode TEXT 'typed'|'voice',
                  value NULL,                       -- typed / chips / keypad / picker value
                  transcript NULL, translation NULL, answer_language NULL,  -- voice only
                  audio_path NULL, processing_status TEXT, error_message NULL,
                  verified_value NULL, verified_by NULL, verified_at NULL,
                  updated_at, UNIQUE (application_id, question_id))

documents        (id PK, user_id FK, application_id FK, doc_type TEXT 'pan'|'admission_letter',
                  file_path, status TEXT 'uploaded'|'sent_back', uploaded_at)

activity_events  (id PK, application_id FK, actor TEXT 'borrower'|'verifier'|'approver',
                  type TEXT, payload_json NULL, created_at)   INDEX (application_id, created_at)
```

**Enum values**

- `applications.status`: `draft`, `submitted`, `needs_correction`, `verified`, `sanctioned`, `rejected`
- `section_states.status`: `locked`, `in_progress`, `complete`, `sent_back`, `approved`
- `answers.processing_status`: `recording`, `uploading`, `processing`, `done`, `failed` (typed answers are written as `done`)
- `activity_events.type`: `app_created`, `answer_saved`, `section_completed`, `submitted`, `section_sent_back`, `resubmitted`, `verified`, `sanctioned`, `rejected`, `document_uploaded`

**Repository interfaces (domain)**

```dart
abstract class UserRepository {
  Future<Result<User?>> findByMobile(String mobile);
  Future<Result<User>> create(NewUser user);
  Future<Result<void>> updatePreferences(String userId, {String? uiLanguage, String? answerMode});
}

abstract class ApplicationRepository {
  Stream<Application?> watchActive(String userId);          // draft..verified, newest
  Stream<Application> watch(String appId);
  Stream<List<Application>> watchByStatus(AppStatus status); // evaluator queues
  Future<Result<Application>> create(String userId, String loanType);
  Future<Result<void>> setStatus(String appId, AppStatus to, {String? reason, required Actor actor});
  Stream<List<SectionState>> watchSections(String appId);
  Future<Result<void>> setSectionStatus(String appId, String sectionId, SectionStatus s, {String? message});
}

abstract class AnswerRepository {
  Stream<List<Answer>> watchForApplication(String appId);
  Future<Result<void>> saveTyped(String appId, String questionId, String value);
  Future<Result<String>> startVoice(String appId, String questionId, String audioPath); // returns answerId
  Future<Result<void>> updateVoice(String answerId, VoicePatch patch); // status, transcript, translation, error
  Future<Result<void>> setVerified(String answerId, String value, String verifier);
}

abstract class DocumentRepository {
  Stream<List<Document>> watchForApplication(String appId);
  Future<Document?> latestPanForUser(String userId);         // PAN reuse
  Future<Result<Document>> save(String userId, String appId, DocType type, String sourcePath);
}

abstract class ActivityRepository {
  Future<void> log(String appId, Actor actor, ActivityType type, {Map<String, dynamic>? payload});
  Stream<List<ActivityEvent>> watch(String appId);
}
```

Every write that changes an application also updates `applications.last_activity_at` and logs one `activity_events` row, in the same drift transaction.

## Question config

One JSON file per loan type, parsed into `LoanConfig → [SectionConfig] → [QuestionConfig]` at startup. The full question list is in the Flow & Requirements doc; this is the shape.

```json
{
  "loanType": "education",
  "version": 1,
  "destination": { "icon": "college", "label": { "en": "your college", "hi": "आपका कॉलेज" } },
  "sections": [
    {
      "id": "course",
      "order": 2,
      "kind": "questions",
      "title": { "en": "Your course", "hi": "आपका कोर्स" },
      "whyWeAsk": { "en": "The loan is paid to your college, so we need its details.", "hi": "..." },
      "estimatedMinutes": 2,
      "questions": [
        {
          "id": "course_level",
          "order": 1,
          "label": { "en": "What level is your course?", "hi": "..." },
          "answeredBy": "student",
          "inputType": "chips",
          "options": [
            { "value": "ug", "label": { "en": "Undergraduate", "hi": "..." } },
            { "value": "pg", "label": { "en": "Postgraduate", "hi": "..." } },
            { "value": "diploma", "label": { "en": "Diploma", "hi": "..." } }
          ],
          "required": true
        },
        {
          "id": "college_name",
          "order": 3,
          "label": { "en": "What is the name of your college or university?", "hi": "आपके कॉलेज या यूनिवर्सिटी का नाम क्या है?" },
          "answeredBy": "student",
          "inputType": "voice",
          "voiceMode": "translate",
          "required": true,
          "validation": { "minLength": 2, "maxLength": 120 }
        },
        {
          "id": "course_start",
          "order": 5,
          "label": { "en": "When does your course start?", "hi": "..." },
          "answeredBy": "student",
          "inputType": "picker",
          "pickerType": "month",
          "required": true
        }
      ]
    },
    { "id": "documents", "order": 5, "kind": "documents",
      "documents": [ { "type": "pan", "required": true, "reusable": true },
                     { "type": "admission_letter", "required": true } ] },
    { "id": "review", "order": 6, "kind": "review" }
  ]
}
```

**Field rules**

- `inputType`: `voice` (speak or type, free text), `chips` (single choice), `keypad` (digits; `validation.min`, `max`, `format: "inr" | "mobile"`), `picker` (`pickerType: "date" | "month"`).
- `voiceMode` (only for `voice`): `translate` for ordinary text, `translit` for names. Decides the second Sarvam call.
- `answeredBy`: `student` or `parent`; shown as a label on the question ("Ask your parent").
- Audio asset path is derived, not stored: `assets/audio/<lang>/<questionId>.mp3`.
- Section `kind`: `questions`, `documents` or `review`. Order of sections = order of the journey and of the chariot checkpoints.

## Voice module

The mic opens by itself when the guide finishes the question and closes by itself after the borrower stops talking; processing runs outside the screen, so the borrower can move on while an answer is still being understood.

### Components (`features/voice/`)

| Class | Responsibility |
| --- | --- |
| `SarvamKeyStore` | Holds the key in memory; optional persist via secure storage; `hasKey`, `set`, `clear`, `validate()` |
| `SarvamClient` | Two speech-to-text calls per clip, maps HTTP errors to `AppFailure` |
| `AudioCaptureService` | Wraps `record`: start, stop, cancel, amplitude stream, silence detection; emits `CaptureEvent`s |
| `VoiceAnswerCoordinator` | Singleton. Takes a finished clip, writes the answer row, calls Sarvam, writes the result. Survives screen changes |
| `GuideAudioPlayer` (core) | Plays `assets/audio/<lang>/<questionId>.mp3`; exposes `onComplete` |

### Sarvam client spec (verified 11 Dec)

- `POST https://api.sarvam.ai/speech-to-text`, header `api-subscription-key: <key>`, multipart body.
- Fields: `file` (WAV, 16 kHz, mono), `model=saaras:v4`, `mode`, `language_code=unknown` (auto-detect). Do not send `sample_rate`; it is not a documented field.
- Response: `{ "request_id": "...", "transcript": "...", "language_code": "hi-IN" }`. Measured latency under 1 s for a short clip.
- Per clip, run two calls with `Future.wait`:
  - call A: `mode=transcribe` → `transcript` (original language) and `language_code` (stored as `answer_language`)
  - call B: `mode=translate` (or `translit` when the question's `voiceMode` is `translit`) → `translation`
- Timeout 20 s per call. Clips must stay under 30 s (REST limit).
- Error mapping: 403 → `InvalidKey` (open key sheet), 429 → `RateLimited` (retry after 2 s once), 400 → `BadAudio`, 5xx / timeout / socket → `Network` (show Retry). Empty `transcript` from call A → `NoSpeech`.
- `validate()` for the key sheet: send a 1-second silent WAV bundled in assets; 200 (even with empty transcript) = valid, 403 = invalid.

### Auto start and auto stop

**Auto start.** On a `voice` question, when answer mode is `voice` and the question has no `done` answer: play the guide audio; on `onComplete` (or 400 ms after arrival if muted), call `AudioCaptureService.start()`. Always stop guide audio before recording, so the mic does not hear the guide.

**Auto stop.** `record`'s amplitude stream (`onAmplitudeChanged(Duration(milliseconds: 100))`) gives the current level in dBFS. `AudioCaptureService` runs this small detector:

| Constant | Value | Meaning |
| --- | --- | --- |
| `calibrationMs` | 500 | First 0.5 s measures room noise; `threshold = max(noiseFloor + 12 dB, -45 dBFS)` |
| `speechStartMs` | 200 | Level above threshold this long = speech started |
| `silenceStopMs` | 1500 | After speech started, level below threshold this long = auto stop and send |
| `noSpeechTimeoutMs` | 7000 | No speech at all = stop, discard, show "Didn't catch that. Tap the mic to try again." No API call |
| `minSpeechMs` | 400 | Shorter speech is treated as noise and discarded |
| `maxRecordMs` | 25000 | Hard cap: auto stop and send |

The borrower can also tap **Done** (stop and send) at any time. Tapping into the text field, changing question, or leaving the screen calls `cancel()`: the file is deleted and nothing is sent. Tune the constants on a real device; emulator mics are unreliable.

### Answer state machine

| From | Event | To | Side effects |
| --- | --- | --- | --- |
| (none) / any | mic opens | `recording` | Not written to DB; held in `QuestionBloc` state |
| `recording` | auto stop / Done | `uploading` | Move WAV to `<appDocs>/audio/<answerId>.wav`; upsert answer row (`input_mode=voice`) |
| `uploading` | both requests sent | `processing` | With sub-second responses the UI shows these two as one "Processing" chip |
| `processing` | both 200, transcript not empty | `done` | Save `transcript`, `translation`, `answer_language`; log `answer_saved` |
| `processing` | any failure or empty transcript | `failed` | Save `error_message`; keep audio for Retry |
| `failed` | Retry | `uploading` | Re-send the stored WAV |
| `failed` / `done` | Say again | `recording` | Old audio deleted when the new clip is saved |
| `done` | Edit text | typed `done` | Opens the text field pre-filled with the transcript; saved as `input_mode=typed`, voice fields cleared |
| any | borrower types and saves | typed `done` | `input_mode=typed`, `value` set, voice fields cleared |

A section can be marked `complete` only when every required question has an answer in `done`. `VoiceAnswerCoordinator` keeps a queue keyed by `answerId`, so leaving the screen never cancels a request that is already in flight.

## Blocs per screen

One bloc or cubit per screen, plus the global `SessionCubit`. Blocs read through repositories and subscribe to their streams with `emit.forEach`.

| Bloc | Events / methods | State |
| --- | --- | --- |
| `SessionCubit` (global) | `selectRole`, `loggedIn(user)`, `setLanguage`, `setAnswerMode`, `logout` | `role`, `user?`, `locale`, `answerMode` |
| `LoginCubit` | `mobileChanged`, `sendOtp`, `otpChanged`, `verify` | `mobile`, `otpSent`, `status: idle / verifying / failed / success(isNewUser)` |
| `ProfileSetupCubit` | field changes, `languageSelected`, `answerModeSelected`, `submit` | form fields, `isValid`, `saving` |
| `HomeBloc` | `started` (watches active application + latest activity), `applyPressed` | `activeApp?`, `progress (0–1)`, `minutesLeft`, `lastActivity?` |
| `OverviewBloc` | `started(appId)` (watches application, sections, answers) | `app`, `sections: [SectionView(status, answered, total, summary, message?)]`, `progress`, `minutesLeft` |
| `QuestionBloc` | `started(appId, sectionId, index)`, `guideAudioCompleted`, `micTapped`, `captureEvent(e)`, `textChanged`, `textSubmitted`, `chipSelected`, `retry`, `next`, `back`, `languageSwitched` | `section`, `question`, `index`, `answers (stream)`, `captureState: idle / listening / speaking`, `canGoNext`, `pendingCount` |
| `DocumentsCubit` | `started`, `capture(type, source)`, `retake(type)` | `docs: {type: Document?}`, `panReused`, `canContinue` |
| `ReviewBloc` | `started`, `submitPressed`, `confirmSubmit` | `sections with answers`, `sheetOpen`, `submitting` |
| `EvaluatorQueueBloc` | `started(role)`, `tabChanged` | `items: [QueueItem(app, voiceAnswerCount, changedSections)]` |
| `VerifierReviewBloc` | `started(appId)`, `sectionSelected`, `verifiedValueChanged`, `approveSection`, `sendBackSection(message)`, `finish` | `sections`, `current`, `answers`, `drafts {answerId: value}`, `canFinish` |
| `ApproverCubit` | `started(appId)`, `approve`, `reject(reason)` | `app`, `answerPairs (original vs verified)`, `docs`, `timeline` |

**Progress formula:** answered required questions + uploaded required documents, divided by their total; review counts once submitted. `minutesLeft` = sum of `estimatedMinutes` of sections not complete.

## Application rules

All status changes go through one use case, `TransitionApplication`, which rejects any move not in this table. That keeps the rules in one place and testable later.

| From | To | Who | Condition | Also does |
| --- | --- | --- | --- | --- |
| (none) | `draft` | borrower | no active application for this user | create rows in `section_states`: first section `in_progress`, rest `locked` |
| `draft` | `submitted` | borrower | every question section `complete`, documents complete, confirm sheet accepted | lock all sections; cancel nudge; notify nothing |
| `submitted` | `needs_correction` | verifier | at least one section `sent_back` with a message | unlock only `sent_back` sections; notify borrower |
| `needs_correction` | `submitted` | borrower | every `sent_back` section saved again | those sections become `complete`; log `resubmitted`; Verifier sees "changed" badge |
| `submitted` | `verified` | verifier | every section `approved`, every voice answer has `verified_value` | notify borrower |
| `verified` | `sanctioned` | approver | — | notify borrower |
| `verified` | `rejected` | approver | reason entered | save `decision_reason`; notify borrower |

**Active application:** status in `draft`, `submitted`, `needs_correction`, `verified`. "Apply" is shown only when there is none.

**Section locking (borrower side)**

- `locked` until the previous section is `complete`; then `in_progress`.
- A `complete` section stays editable while the application is `draft`. Editing an answer never re-locks later sections, but a required answer cleared by the borrower turns the section back to `in_progress`.
- After submit every section is read-only, except `sent_back` ones during `needs_correction`.
- Documents section unlocks after the last question section; Review after Documents.

**Evaluator side**

- Verifier starts with all sections `complete`; marks each `approved` or `sent_back` (message required). `verified_value` defaults to the translation (or the typed value) and can be edited.
- `finish`: any `sent_back` → `needs_correction`; else all `approved` → `verified`.
- On resubmit, Verifier sees the changed sections as `complete` again; already `approved` sections stay `approved`.
- Approver is read-only apart from the two decisions.

## Notifications, nudges, documents, guide audio

**NotificationService (`core/notifications/`)**

- Init in `main()`: timezone data, Android channel `application_updates` (status changes) and `reminders` (nudges); request `POST_NOTIFICATIONS` on first launch.
- `showStatusUpdate(appId, status)`: immediate notification in the UI language, payload `appId`. Triggered by the transition use case for `needs_correction`, `verified`, `sanctioned`, `rejected`. On one device, it fires even while the evaluator role is active — that is the demo.
- Tap → `onDidReceiveNotificationResponse` → `router.go('/application/$appId')` (switches session to that borrower if needed).

**Nudge scheduler**

- One nudge per application, fixed notification id `1001` (a user has at most one active application; Dart's `String.hashCode` is not stable across runs).
- Schedule on: `QuestionScreen` disposed or app paused (`AppLifecycleState.paused`) while status is `draft`. `zonedSchedule` 10 minutes ahead, `AndroidScheduleMode.inexactAllowWhileIdle`.
- Body built at schedule time: "Only {n} questions left in {sectionTitle}" in the UI language.
- Cancel on: Question screen opened, app resumed into the journey, submit. Scheduling again replaces the previous one (same id).

**Documents**

- `image_picker` with `ImageSource.camera`, `maxWidth: 1600`, `imageQuality: 80`; gallery as fallback.
- Copy the file to `<appDocs>/documents/<userId>/<docType>_<timestamp>.jpg`; store the path; delete the replaced file on retake.
- PAN reuse: when Documents opens, `latestPanForUser` pre-fills the PAN slot with a "From your earlier application" label; borrower can replace it.

**Guide audio (pre-generated)**

- `tool/generate_guide_audio.dart` runs on the laptop with `SARVAM_KEY` from the environment: for every question × language in the config, call Sarvam text-to-speech (Bulbul) and write `assets/audio/<lang>/<questionId>.mp3` (or `.wav`).
- Check the TTS request and response shape in the Sarvam playground first, the same way the speech-to-text call was checked; the response carries base64 audio to decode and save.
- Pick one speaker for both languages and keep it fixed. Missing file at runtime → skip audio, start listening immediately.
- Lottie: `guide_talking.json` loops while audio plays, `guide_idle.json` otherwise.

## Build order

Build the borrower path end to end first, then voice, then the evaluator side; every block ends with something demoable, so a cut on Sunday drops polish, not the core.

**Saturday morning — skeleton**

- [ ] Project setup, packages, folder structure, theme tokens, l10n (en, hi)
- [ ] drift database with all tables, repositories, DI, GoRouter with guards
- [ ] Config loader + `education_loan.json` with all 22 questions
- [ ] Role selection, mock OTP login, profile setup with language and answer mode

**Saturday afternoon — typed journey**

- [ ] Home with resume card and `ChariotProgress` widget
- [ ] Overview with section locking
- [ ] Question screen for typed, chips, keypad and picker inputs; autosave on change
- [ ] Documents (camera, gallery, PAN reuse), Review, confirm sheet, submit

**Saturday night — voice**

- [ ] `SarvamKeyStore` + key sheet with Test key
- [ ] `AudioCaptureService` with silence detection; tune constants on a real phone
- [ ] `SarvamClient` (two parallel calls), `VoiceAnswerCoordinator`, answer states and chips
- [ ] Guide audio: run the generation script, `GuideAudioPlayer`, Lottie, auto start after audio

**Sunday morning — evaluator loop**

- [ ] Evaluator queue (Verifier, Approver tabs)
- [ ] Verifier review: transcript and translation side by side, verified value, approve or send back
- [ ] Correction loop on the borrower side; Approver approve or reject
- [ ] Status notifications and the 10-minute nudge

**Sunday afternoon — ship**

- [ ] Polish pass on real device (Hindi strings, empty and error states)
- [ ] README: product decisions and why, roadmap, how to run, key handling
- [ ] Release APK, GitHub repo, short screen recording of the full loop

**Cut list if late (in this order):** PAN reuse → Lottie animation (keep static avatar) → nudge → Approver screen (Verifier sets `sanctioned` directly).
