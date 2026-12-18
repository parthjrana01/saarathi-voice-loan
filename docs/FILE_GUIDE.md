# Saarathi — file-by-file guide

Every Dart file in `lib/` (generated files `*.g.dart` and `core/l10n/gen/` left out), in folder order.
For each file: what it is, then its main classes / methods / widgets in one line each.
Private helpers (`_name`) are listed only when they matter for understanding.

Layers: `domain` = pure Dart rules and interfaces · `data` = drift / HTTP / plugins that implement them · `presentation` = Cubits and widgets.

---

## Entry

### `main.dart`
Starts the app: Flutter binding, Hindi/English date formats, `configureDependencies()` (get_it), restores the session, creates notification channels in the user's language, then `runApp`.
If the app was opened by tapping a notification, opens that application after the first frame (`NotificationOpener.open`).

### `app.dart`
The root widget. Builds `MaterialApp.router` with the theme, ARB locales, the go_router, and the splash overlay on cold start.
- `SaarathiApp` / `_SaarathiAppState` — stateful root; listens to the app lifecycle (`WidgetsBindingObserver`).
- `didChangeAppLifecycleState` — app goes to background → schedule the 10-minute draft nudge; comes back → cancel it.
- `build` — `BlocBuilder<SessionCubit>` picks the locale; `builder:` stacks `SplashScreen` above the router until it finishes (`_showSplash`).

---

## core/ — shared infrastructure

### `core/audio/guide_audio_player.dart`
Plays the pre-recorded question audio (`assets/audio/<lang>/<questionId>.mp3`) with just_audio. Mute lasts for the app session.
- `GuidePlayback` — how a clip ended: finished / interrupted / muted / missing.
- `load()` — reads the asset manifest once so missing clips are skipped without errors.
- `has(asset)` — clip exists?
- `play(asset, force:)` — plays and completes when it ends or is stopped; `force` plays even when muted (Ask again).
- `stop()` — stops the current clip.

### `core/db/tables.dart`
The 7 drift table definitions = the SQLite schema: `Users`, `AppSession` (key/value: who is logged in), `Applications`, `SectionStates`, `Answers`, `Documents`, `ActivityEvents`.
build_runner generates `app_database.g.dart` from this (row classes, companions, queries).

### `core/db/app_database.dart`
The drift database class (`AppDatabase`), opened on a file in app documents.
- `touchAndLog({appId, actor, type, payload})` — bumps `applications.last_activity_at` and inserts one `activity_events` row. Every write that changes an application calls it **inside the same transaction**.

### `core/di/injection.dart`
get_it setup. `sl` is the global locator.
- `configureDependencies()` — registers everything by hand, in order: database → config (loaded from JSON) → repositories → services (Sarvam, recorder, notifications) → use cases → global cubits (Session) → router. Screen cubits are factories (new one per screen); stateful services are singletons. Also hooks `ApplicationAlerts.onTransition` into `TransitionApplication`.

### `core/error/failure.dart`
Error handling without exceptions crossing layers.
- `AppFailure` (sealed) + subclasses: `StorageFailure`, `NotAllowedFailure`, `MissingKeyFailure`, `InvalidKeyFailure`, `RateLimitedFailure`, `BadAudioFailure`, `NetworkFailure`, `NoSpeechFailure`, `PermissionFailure`.
- `Result<T>` (sealed) with `Ok<T>` / `Err<T>` — what repositories and services return; helpers like `isOk`, `valueOrNull`.
- `guardStorage(body)` — runs a DB operation and turns any exception into `Err(StorageFailure)`.

### `core/l10n/l10n.dart`
Small bridge to the generated `AppLocalizations` (from `app_en.arb` / `app_hi.arb`).
- `context.l10n` — the strings for the current language.
- `context.lang` — `'en'` or `'hi'` (used to pick question text from the JSON config).

### `core/notifications/notification_service.dart`
Thin wrapper over flutter_local_notifications. Every notification carries the application id as payload.
- `init(updatesName, remindersName)` — creates the two Android channels, named in the UI language.
- `onOpen` — callback when a notification is tapped while the app runs.
- `takeLaunchAppId()` — the app id a tap *launched* the app with (read once at startup).
- `showStatus(...)` — status-change notification (application number as sub-text, expandable body).
- `scheduleNudge(...)` / `cancelNudge()` — the single reminder notification (same id, so scheduling replaces it).

### `core/notifications/application_alerts.dart`
Decides *what* to notify and *when*, in the borrower's language.
- `onTransition(app, to)` — registered as a `TransitionApplication` listener; shows "submitted / sent back / approved / rejected" notifications.
- `nudgeLater(appId)` — schedules the 10-minute "finish your application" nudge if still a draft.
- `nudgeForUser(userId)` — same, for the user's active draft (used when the app is paused).
- `cancelNudge()` — when the borrower comes back.

### `core/router/app_router.dart`
All navigation (go_router).
- `_route(path, build, ...)` — helper creating a `GoRoute` with material_ui pages.
- `AppRouter.router` — route tree: `/`, `/login`, `/setup`, `/home`, `/loans`, `/evaluator` (+ `verify/:appId`, `approve/:appId`), `/application/:appId` (+ `section/:sectionId`, `documents`, `review`). Each route builds its screen wrapped in a `BlocProvider` creating its Cubit.
- `_redirect` — global guard by role + login state (evaluator ↔ borrower areas, login → setup → home).
- `_evaluatorCanOpen` — verifier opens only Submitted apps, approver only Verified.
- `_SessionListenable` — turns SessionCubit changes (role, user, pending mobile) into `refreshListenable`, so redirects re-run automatically on login/logout.

### `core/router/journey_guard.dart`
Route-level guard for `/application/:appId/...`.
- `check(state)` — app must exist and belong to the logged-in borrower (else `/home`); a section/documents page only if that section is editable now; review only once unlocked (else back to the overview).

### `core/router/notification_opener.dart`
- `open(appId)` — on notification tap: loads the application, switches the session to its borrower if needed (demo phone may be logged in as evaluator), then `go('/application/$appId')`.

### `core/theme/app_colors.dart`
Design tokens from the screen designs: `AppColors` (primary blue, saffron, ink, muted, success, error, tints…) and `AppRadius` (card / button / field corner radii).

### `core/theme/app_text.dart`
Text styles: Space Grotesk for headings, Inter for body, Noto Sans Devanagari for Hindi.
- `heading(size)`, `body(size)`, `label(size)`, `caps()`, `devanagari(size)` — each returns a `TextStyle`.

### `core/theme/app_theme.dart`
- `buildAppTheme()` — the `ThemeData`: colours, fonts, input borders (`border(color, width)` helper), so screens rarely style by hand.

### `core/utils/clock.dart`
- `nowMs()` — current time as UTC epoch ms (the only time format stored).
- `fromMs(ms)` — back to a local `DateTime` for display.
- `newId()` — UUID v4 for every row id.

### `core/utils/combine_latest.dart`
- `combineLatest(streams)` — emits a list of the latest value of every stream once all have emitted; re-emits when any changes. Used to merge application + sections + answers + documents into one snapshot.

### `core/utils/switch_map.dart`
- `switchMap(outer, inner)` — when `outer` emits, cancels the previous inner stream and starts a new one. Used when "which application" changes (Home, My loans).

### `core/utils/formatters.dart`
- `formatInr("1500000")` → `15,00,000` (Indian grouping).
- `inrInWords(...)` → "Fifteen lakh rupees" (shown under amount fields).
- `formatDate`, `formatMonth`, `formatTime` — locale-aware display; `isoDate`, `isoMonth` — storage format.

### `core/utils/wire_enum.dart`
- `WireEnum` — interface for enums stored as text in the DB (`wire` = the stored string, e.g. `needs_correction`).
- `byWire(values, wire)` — text from DB → enum value.

---

## features/session — role, login state, users

### `session/domain/entities/user.dart`
- `AnswerMode` (voice / typed), `Role` (borrower / verifier / approver) — `WireEnum`s.
- `User` — borrower profile (name, mobile, email, UI language, answer mode); `copyWith` for preference changes.
- `NewUser` — data for creating a user at profile setup.

### `session/domain/repositories/user_repository.dart`
Interfaces.
- `UserRepository` — `findByMobile`, `findById`, `create`, `updatePreferences` (language / answer mode).
- `SessionRepository` — the `app_session` table: `load`, `save(role, userId)`, `clear`. `StoredSession` = what was loaded.

### `session/data/user_repository_impl.dart`
Drift implementations of both interfaces.
- `UserRepositoryImpl` — the four user methods above; `_toEntity` maps a row to `User`; `_blankToNull` stores empty optional fields as NULL.
- `SessionRepositoryImpl` — reads/writes the role and user id rows; `clear()` on logout.

### `session/presentation/session_cubit.dart`
**Global** Cubit (singleton): who is using the app, language, answer mode. The router listens to it.
- `restore()` — at startup, reloads role + user from the DB.
- `selectRole(role)` — role screen choice.
- `pendingLogin(mobile)` — OTP passed but no profile yet → router allows `/setup`.
- `loggedIn(user)` — saves the session; router redirects to `/home`.
- `setLanguage(code)` / `setAnswerMode(mode)` — updates state and the user row.
- `logout()` — clears session → router goes back to `/`.

### `session/presentation/role_selection_screen.dart`
First screen: logo, "Apply as Borrower" and "Evaluator" cards.
- `RoleSelectionScreen` — calls `selectRole` then `go('/login')` or `go('/evaluator')`.
- `_RoleCard` — one tappable role card (icon, title, subtitle).

---

## features/auth — login and profile setup

### `auth/presentation/login_cubit.dart`
Mock OTP login (123456 works, anything else fails).
- `LoginState` / `LoginStatus` — mobile, OTP, whether OTP was sent, verifying/failed/success, the found user, `attempt` counter (clears the boxes after a failure).
- `mobileChanged`, `sendOtp`, `otpChanged` — form updates.
- `verify()` — checks the OTP, looks up the user by mobile: returning user → `loggedIn`; new → `pendingLogin` (setup).

### `auth/presentation/login_screen.dart`
Mobile number then OTP on one screen.
- `LoginScreen` — listens for success → `go('/setup')` for new users (returning users are redirected by the router).
- `_MobileField` — `+91` prefixed 10-digit field.
- `_DemoOtps` — on-screen hint listing the demo OTPs (works / fails).

### `auth/presentation/otp_field.dart`
- `OtpField` — six boxes drawn from **one** hidden TextField; moves focus into itself when shown; clears when `attempt` changes after a failure.

### `auth/presentation/profile_setup_cubit.dart`
- `ProfileSetupState` — names, email, language, answer mode, `showErrors`, saving.
- `firstNameChanged` … `emailChanged` — field updates.
- `languageSelected(code)` — applies immediately, so the form itself switches language.
- `answerModeSelected(mode)` — Speak / Type.
- `submit()` — validates, creates the user, `loggedIn` → router sends to home.

### `auth/presentation/profile_setup_screen.dart`
- `ProfileSetupScreen` — name/email fields, `LanguagePicker`, `AnswerModePicker`, Continue.
- `_Field` — label + text field + error text.

---

## features/home — borrower home

### `home/presentation/home_cubit.dart`
- `HomeState` — the newest application (`JourneySnapshot`), its last activity, progress, `starting`.
- `started(userId)` — `switchMap` on "latest application id" → `combineLatest(journey, activity)`; emits whenever anything changes.
- `apply(userId)` — runs `StartApplication`; returns the app id to open.

### `home/presentation/home_shell.dart`
- `HomeShell` — bottom navigation with Home and Account tabs (`IndexedStack` keeps both alive).
- `_NavItem` — one tab button.

### `home/presentation/home_tab.dart`
- `HomeTab` — greeting, language chip, then either `_ApplyCard` (no application) or `LoanCard` (latest), plus `_KeepReadyCard`.
- `LanguageChip` — "EN / हि" toggle → `SessionCubit.setLanguage`.
- `_ApplyCard` — "Apply for an education loan" → `apply` → push the overview.
- `_KeepReadyCard` — list of things to keep ready (PAN, admission letter…).

### `home/presentation/loan_card.dart`
- `LoanCard` — one application: status pill, headline, `ChariotProgress`, last activity ("2 min ago"), and the next action button (Continue / View). Used on Home and in My loans.

### `home/presentation/account_tab.dart`
- `AccountTab` — profile rows, language and answer-mode pickers, Sarvam key tile, My loans tile, Log out.
- `_VoiceKeyTile` — shows whether a speech key is set; tap opens `showKeySheet`.
- `_MyLoansTile` — opens `/loans`.

### `home/presentation/my_loans_cubit.dart`
- `LoanEntry` — record of (journey, last event).
- `started(userId)` — watches all the user's applications; for the list of ids, combines every journey + activity stream (`_entries`); `_sameIds` avoids rebuilding streams when only data changed.

### `home/presentation/my_loans_screen.dart`
- `MyLoansScreen` — every application, newest first, as `LoanCard`s.

---

## features/journey — the application itself (biggest feature)

### Domain — entities

#### `journey/domain/entities/application.dart`
- `AppStatus` — draft, submitted, needs_correction, verified, sanctioned, rejected.
- `SectionStatus` — locked, in_progress, complete, sent_back, approved.
- `Application` — id, number, user, status, current section, timestamps, rejection reason.
- `SectionState` — one section's status for one application (+ send-back message).

#### `journey/domain/entities/answer.dart`
- `InputMode` (typed / voice), `ProcessingStatus` (recording, uploading, processing, done, failed).
- `Answer` — value, transcript, translation, detected language, audio path, processing status/error, verified value. `englishValue` = typed value or the translation.
- `VoicePatch` — partial update for a voice answer (status, transcript, translation, error…).

#### `journey/domain/entities/loan_config.dart`
Typed model of `assets/config/education_loan.json`.
- `LocalizedText` — `en` + `hi`; `of(lang)`.
- Enums: `SectionKind` (questions/documents/review), `InputType` (voice/chips/keypad/picker), `VoiceMode` (translate/translit), `AnsweredBy`, `PickerType`, `KeypadFormat`.
- `ChoiceOption`, `Validation` (min/max length, min/max value, picker year range).
- `QuestionConfig` — id, text, why-we-ask, input type, options, validation, hint; `audioAsset(lang)`; `option(value)`.
- `DocumentConfig`, `SectionConfig`.
- `LoanConfig` — all sections, sorted; `section(id)`, `indexOf`, `after(id)` (next section), `reviewableSections`, `documentsSection`, `reviewSection`, `question(id)`.

### Domain — repository interfaces

#### `journey/domain/repositories/application_repository.dart`
- `SectionChange` — (section id, new status, optional send-back message).
- `ApplicationRepository` — `watchActive` / `watchLatest` / `watchAllForUser` / `watch` / `watchByStatus` streams; `get`; `create` (app + section rows: first in_progress, rest locked); `setStatus` (only TransitionApplication calls it); `watchSections` / `getSections`; `updateSections` (one transaction, optional activity event).

#### `journey/domain/repositories/answer_repository.dart`
- `AnswerRepository` — `watchForApplication`, `getForApplication`, `getById`, `answerIdFor` (existing id or new UUID), `saveTyped`, `delete`, `startVoice`, `updateVoice`, `setVerified`.

### Domain — use cases and rules

#### `journey/domain/usecases/journey_snapshot.dart`
- `JourneySnapshot` — one application + its sections + answers + documents, with lookups: `answer(qid)`, `section(id)`, `statusOf(id)`, `document(type)`.
- `WatchJourney` — `call(appId)` = live stream (combineLatest of the 4 watches); `once(appId)` = single read (used by guards and use cases).

#### `journey/domain/usecases/start_application.dart`
- `StartApplication.call(userId)` — returns the active application if one exists; otherwise creates a draft (none → draft).

#### `journey/domain/usecases/sync_section_progress.dart`
- `SyncSectionProgress.call(appId)` — after every borrower save in a draft: marks filled sections complete, unlocks the next, unlocks review when all done, turns a section back to in_progress if a required answer was cleared, updates `current_section_id`, logs `section_completed`. Never re-locks.

#### `journey/domain/usecases/transition_application.dart`
**The only way status changes.**
- `call(appId, to, actor, reason:)` — loads the snapshot, `_plan` checks the transition table (who can move from which status to which, preconditions like "all sections reviewed"), then `setStatus` writes status + section changes + activity in one transaction; then runs listeners (notifications).
- `addListener` / `TransitionListener` — hook for side effects.
- `_Plan` — the event, payload and section changes for one allowed move.

#### `journey/domain/usecases/section_rules.dart`
Pure functions used everywhere.
- `isSectionFilled` — all required questions done / required documents added.
- `canEditSection(app, status)` — draft and unlocked, or needs_correction and sent back.
- `isSectionDone`, `answeredCount`.
- `isSectionFixed` — a sent-back section is fixed once filled and changed after the send-back.
- `sectionEntryIndex` — which question to open on (first unanswered, or first when finished).

#### `journey/domain/usecases/progress.dart`
- `JourneyProgress` — percent, completed steps, current step, minutes left.
- `computeProgress(config, journey)` — answered required questions + documents over total; review counts once submitted.

#### `journey/domain/usecases/answer_validator.dart`
- `AnswerError` — tooShort, tooLong, belowMin, aboveMax, invalidMobile.
- `validateAnswer(question, raw)` — checks a value against the question's `validation` block; null = valid.

### Data

#### `journey/data/question_config_loader.dart`
- `QuestionConfigLoader.load(loanType)` — reads and caches `assets/config/<loanType>_loan.json`.
- `parse(json)` → `LoanConfig`; `_section`, `_question`, `_document`, `_text` build each part; questions with `"enabled": false` are skipped.

#### `journey/data/mappers.dart`
Extensions converting drift rows to domain entities: `ApplicationRow.toEntity()`, `SectionStateRow.toEntity()`, `AnswerRow.toEntity()`.

#### `journey/data/application_repository_impl.dart`
Drift implementation of `ApplicationRepository`: all the watch queries, `create` (application + section rows + `app_created` event in one transaction, application number `SA-…`), `setStatus` and `updateSections` (transaction + `touchAndLog`), `_writeSections` helper.

#### `journey/data/answer_repository_impl.dart`
Drift implementation of `AnswerRepository`.
- `saveTyped` — upsert as typed, keeps earlier transcript/translation, clears verification, deletes an old audio file.
- `delete` — removes the answer (+ audio file).
- `startVoice` — upsert as voice in `uploading` with the clip path.
- `updateVoice(id, patch)` — writes processing progress / results.
- `setVerified` — verifier's value; logs `answer_verified`.
- Each write is a transaction with `touchAndLog` (`_touch`); `_deleteFile` cleans audio.

### Presentation — shared journey pieces

#### `journey/presentation/journey_cubit.dart`
- `JourneyViewState` — snapshot + progress + `busy`.
- `JourneyCubit` — base Cubit: subscribes to `WatchJourney(appId)` and recomputes progress on every change; `runBusy(body)` shows a spinner while an action runs.
- `OverviewCubit` — just the base, for the overview screen.

#### `journey/presentation/journey_routes.dart`
- `sectionRoute(appId, section, q:)` — URL for a section by kind (questions → `section/:id?q=`, documents → `documents`, review → `review`).

#### `journey/presentation/journey_text.dart`
Display helpers.
- `statusLabel(status)` + status pill colours.
- `answerDisplay(question, answer, lang)` — human-readable answer (option label, ₹ amount, date, translation, or verified value).
- `formatAnswerValue`, `languageName('hi-IN')` → "Hindi".

### Presentation — overview

#### `journey/presentation/overview/overview_screen.dart`
The application's home: header, `ChariotProgress`, one card per section.
- `_OverviewScreenState` — freezes what's shown while a section is open on top (`_Frozen`), then on return `_settle` → `_newlyDone` / `_finishedWhileVisible` detect a section that just finished and `_celebrate` plays it step by step (tick → chariot moves → next unlocks) with timers.
- `_shownStatus` / `_shownCompleted` / `_shownCurrent` — what to draw: celebration step, frozen, or live.
- `_open(section, q:)` — pushes the section route.
- `_SectionCard` — section title, answered count, status, send-back message, Start/Continue/Edit; `_summary` builds its subtitle.
- `_Badge` — small status badge.

### Presentation — question screen

#### `journey/presentation/question/question_cubit.dart`
The most complex Cubit: one question at a time, autosave, voice.
- `QuestionState` — section, index, snapshot, validation errors, `listening`, one-shot `effect` (needKey / micDenied / noSpeech); `answerFor`, pending answers in this section.
- `textChanged` — 700 ms debounced save; `choose` — immediate save; `flush` — save pending text now.
- `micTapped` / `done` / `cancelListening` — start/stop/discard recording.
- `_arrive` / `_speakThenListen` / `_listenIfDue` — first visit in Speak mode: guide reads the question, then the mic opens. `_turn` token stops a late clip opening the mic on the wrong question.
- `askAgain`, `toggleMute`, `retry` (re-send a failed clip).
- `_onCapture(event)` — recorder events → hand finished clip to `VoiceAnswerCoordinator`, or show "no speech".
- `goTo(index)`, `leaveSection()` — flush + stop mic before moving.
- `_save` — validate → delete / skip unchanged / `saveTyped` → `SyncSectionProgress`.
- `close()` — stop mic, schedule nudge, flush.

#### `journey/presentation/question/question_screen.dart`
- `QuestionScreen` — header (section, `ChariotProgress`, mute, language toggle), prompt, answer input, Back/Next; `_next` flushes then goes to next question or leaves the section; system back flushes.
- `_AnswerInput` — picks the right input for the question type and mode.
- `_VoiceInput` — spoken-answer states (listening / processing / spoken / failed) above the manual input; text field with mic for free text, or chips/keypad/picker with "Or say it instead".
- `_PendingStrip` — "2 answers still processing" strip.
- `_LanguageToggle`, `_MuteButton`, `_AskAgain` — small header/prompt controls.

#### `journey/presentation/question/question_prompt.dart`
- `QuestionPrompt` — guide avatar + speech bubble: question in the UI language, the other language below, "for your parent" tag on parent questions.

#### `journey/presentation/question/talking_guide.dart`
- `TalkingGuide` — the guide avatar with a pulsing ring while audio plays.

#### `journey/presentation/question/typed_inputs.dart`
- `answerErrorText` — `AnswerError` → localized message.
- `TextAnswerField` (+ state) — free-text box with optional mic; `edit(text)` fills and focuses it (Edit on a spoken answer).
- `ChipsInput` — option chips.
- `KeypadInput` / `_KeypadField` — digits only with ₹ or +91 prefix; amount in words below.
- `PickerInput` — date or month via the platform picker, range from the question's validation.

#### `journey/presentation/question/voice_answer.dart`
Voice UI cards.
- `voiceErrorText` — error code → message.
- `ListeningCard` (+ `_Wave` animated bars) — while recording, with Done.
- `ProcessingCard` — uploading / processing spinner.
- `SpokenAnswerCard` — transcript + English translation, Say again / Edit text.
- `FailedAnswerCard` — error with Retry / type instead.
- `SpeakPromptCard` — big "Tap the mic and speak" button (Speak mode).
- `MicButton` — mic inside a text field; `_ActionRow` — shared action buttons.

### Presentation — review

#### `journey/presentation/review/review_cubit.dart`
- `ReviewCubit.submit()` — `TransitionApplication` draft → submitted, or needs_correction → submitted (resubmit).

#### `journey/presentation/review/review_screen.dart`
- `ReviewScreen` — every section's answers with Edit links, then Submit; `_submit` confirms and goes home.
- `_SectionSummary` — one section's answers (`_answerRow`: spoken = original + English, typed = value).
- `_ConfirmSheet` — "Submit application?" bottom sheet.

---

## features/documents — PAN and admission letter

### `documents/domain/document.dart`
- `DocType` (pan / admission_letter), `DocStatus` (uploaded / sent_back), `Document` entity.
- `DocumentRepository` — `watchForApplication`, `getForApplication`, `latestPanForUser` (PAN reuse), `save` (copy photo into app storage, replace this type's document).

### `documents/domain/photo_source.dart`
- `PhotoSource.pick(camera:)` — interface for camera/gallery; returns a temp path or null if cancelled.

### `documents/data/image_picker_photo_source.dart`
- `ImagePickerPhotoSource` — implements `PhotoSource` with image_picker (max width 1600, quality 80).

### `documents/data/document_repository_impl.dart`
- `DocumentRepositoryImpl` — drift + file copy; `save` writes the row and the activity in one transaction and deletes the old file; `latestPanForUser` finds a PAN whose file still exists.

### `documents/presentation/documents_cubit.dart`
- `DocumentsCubit` (extends `JourneyCubit`) — on open, `_reuseEarlierPan` pre-fills PAN from an earlier application; `capture(type, camera:)` picks and saves a photo, then syncs progress.

### `documents/presentation/documents_screen.dart`
- `DocumentsScreen` — the two document cards, PAN-reused notice, Continue.
- `_DocumentCard` — empty (camera / gallery buttons) or filled (thumbnail, Retake, send-back message); `_capture`, `_retake`.

---

## features/voice — recording and speech-to-text

### `voice/domain/voice.dart`
All voice interfaces (domain doesn't know about `record` or HTTP).
- `SpeechKeyStore` — holds the Sarvam key: `hasKey`, `restore`, `set(key, remember:)`, `clear`.
- `SpeechResult` — transcript, translation, detected language.
- `SpeechToText` — `understand(wavPath, mode)` (two parallel calls), `validate(key)`.
- `CaptureEvent` (sealed): `CaptureStarted`, `CaptureFinished(path)`, `CaptureCancelled`, `CaptureNoSpeech`.
- `AudioCapture` — `events`, `level`, `start`, `stop`, `cancel`.
- `AudioFileStore.keep(tempPath, answerId)` — move clip to permanent storage.
- `voiceErrorCode(failure)` — failure → short code stored in `answers.error_message`.

### `voice/domain/silence_detector.dart`
Pure logic deciding when to stop listening (fed a dB level every 100 ms).
- `SilenceVerdict` — keepListening / stopAndSend / discardNoSpeech.
- `add(level, atMs)` — first 500 ms calibrates the room; speech starts after 200 ms loud; stops after 1 s quiet; discards if no speech in 7 s.
- `_measureThreshold` — median of calibration + 12 dB (median ignores warm-up dropouts).
- `_isLoud` — while speaking, "quiet" also means 15 dB below the speaker's own level (works in noisy rooms).
- `_trackSpeechLevel` — follows voice peaks fast, falls slowly.

### `voice/domain/voice_answer_coordinator.dart`
Singleton that owns a spoken answer after recording, so the borrower can move on.
- `submit(appId, questionId, path, mode)` — keeps the clip, `startVoice` (uploading), then `_process` without awaiting.
- `retry(answerId, mode)` — failed → re-send the stored clip.
- `_process` — processing → `SpeechToText.understand` → `updateVoice` with result or error; skips writing if a newer recording replaced this one (stale-path check).
- `failures` stream — e.g. invalid key, so the screen can ask for a new key.

### `voice/data/record_audio_capture.dart`
- `RecordAudioCapture` — wraps the `record` package: WAV 16 kHz mono, amplitude every 100 ms into `SilenceDetector` (`_watchSilence`), 25 s cap.
- `start` (checks mic permission), `stop` (keep clip → `CaptureFinished`), `cancel` / `_discard` (delete clip), `_release`.

### `voice/data/sarvam_client.dart`
- `SarvamClient.understand(wav, mode)` — two multipart POSTs in parallel (`Future.wait`): `transcribe` and `translate` (or `translit` for names), model saaras:v4, language unknown, no `sample_rate`.
- `validate(key)` — sends a bundled 1 s silent clip (`_silence`) to test a key.
- `_call` — one request with 20 s timeout; maps 401/403 → invalid key, 429 → retry once after 2 s, 400/422 → bad audio, others → network.

### `voice/data/sarvam_key_store.dart`
- `SarvamKeyStore` — key in memory; written to Android Keystore-backed secure storage only if "Remember on this device"; `restore`, `set`, `clear`.

### `voice/data/audio_file_store_impl.dart`
- `AudioFileStoreImpl.keep` — moves the temp WAV to `<appDocs>/audio/<answerId>.wav`.

### `voice/presentation/key_sheet.dart`
- `showKeySheet(context)` — opens the bottom sheet; true if a key was saved.
- `KeySheet` — key field (obscured), Remember switch, Test (`_test` → `validate`), Save, Forget; `_Check` + `_CheckLine` show testing / valid / invalid / no network.

---

## features/evaluator — Verifier and Approver

### `evaluator/domain/watch_queue.dart`
- `QueueItem` — what a queue card needs: app, borrower name, course, number of spoken answers, languages used, resubmitted flag + changed sections, when it entered the queue.
- `WatchQueue.call(status)` — live list of applications in that status, each enriched by `_item`.

### `evaluator/presentation/queue_cubit.dart`
- `EvaluatorQueueCubit` — `combineLatest` of "submitted" (to verify) and "verified" (to approve) queues.

### `evaluator/presentation/queue_screen.dart`
- `EvaluatorQueueScreen` — two tabs (To verify / To approve), log out.
- `_Tab` — tab with count; `_QueueCard` — one application → push verify or approve route.

### `evaluator/presentation/verifier_review_cubit.dart`
- `suggestVerified(question, answer)` — pre-fills the verified value: translation for free text, the clearly named option for chips, the spoken digits for amounts; else empty.
- `VerifierState` — snapshot, selected section, drafts (edited verified values), send-back mode + message, invalid fields, notice; `reviewed(id)`, `draftFor`.
- `select(index)`, `draftChanged`, `toggleSendBack`, `messageChanged`.
- `approve()` — section approve: every spoken answer needs a valid verified value → `setVerified` → section approved.
- `sendBack()` — section sent back with a message (required).
- `finish()` — any section sent back → needs_correction, else → verified (via `TransitionApplication`).
- `_afterDecision` — moves to the next unreviewed section.

### `evaluator/presentation/verifier_review_screen.dart`
- `VerifierReviewScreen` — borrower header, section chips, answers of the selected section, actions.
- `_SectionChip` — section tab with reviewed/sent-back state.
- `_SpokenCard` — "said" (transcript) vs English, plus `_VerifiedEditor`.
- `_DocumentCard` — photo thumbnail.
- `_Actions` — Approve section / Send back (+ message) / Finish.
- `_VerifiedEditor` — verified value with the same control the borrower used (text, chips, keypad, date).

### `evaluator/presentation/approver_cubit.dart`
- `ApproverCubit` — read-only verified application + borrower name + activity; `approve()` → sanctioned, `reject(reason)` → rejected (via `_decide` → `TransitionApplication`).

### `evaluator/presentation/approver_screen.dart`
- `ApproverScreen` — summary, every answer, activity timeline, Sanction / Reject.
- `_Summary` — key figures (loan asked, co-borrower income, course and college) grid.
- `_SaidVsVerified` — what the borrower said vs the verified value.
- `_RejectDialog` — reason input (required).

---

## features/activity — history

### `activity/domain/activity.dart`
- `Actor` (borrower/verifier/approver), `ActivityType` (app_created, answer_saved, section_completed, submitted, section_sent_back, resubmitted, verified, sanctioned, rejected, document_uploaded, section_reviewed, answer_verified).
- `ActivityEvent` entity; `ActivityRepository` — `log`, `watch(appId)` newest first.

### `activity/data/activity_repository_impl.dart`
- `ActivityRepositoryImpl` — inserts / watches `activity_events` (payload stored as JSON).

### `activity/presentation/activity_text.dart`
- `timeAgo(ms)` — "just now", "5 min ago"…
- `describeActivity(event)` — event → localized sentence ("Verifier sent back Income").

### `activity/presentation/activity_timeline.dart`
- `ActivityTimeline` — vertical timeline of milestones only (per-answer saves hidden).

---

## shared/widgets — reusable UI

### `shared/widgets/basics.dart`
- `AppCard` (white rounded card), `Pill` (status label), `InfoStrip` (tinted message), `FieldLabel`.
- `FillScroll` — scrollable page that still lets `Spacer` push content down.
- `BottomBar` — bottom action area; `ScreenHeader` — back, title, subtitle, trailing; `BackChevronSlot`.
- `showSnack(message)`.

### `shared/widgets/buttons.dart`
- `PrimaryButton` (filled, 52 px, loading state), `OutlineButtonX` (bordered), `LinkButton` (text), `BackChevron` (44×44).

### `shared/widgets/brand.dart`
- `SaarathiLogo` — chariot wheel drawn with `CustomPainter` (`_WheelPainter`), optional colour.
- `GuideAvatar` — the guide face (`_GuidePainter`).

### `shared/widgets/chariot_progress.dart`
- `ChariotProgress` — the journey as a road: checkpoints per section, chariot at the current step, college at the end; animates the chariot rolling; `compact` variant for the question header.
- `_RoadPainter` — draws road, checkpoints (`_checkpoint`), chariot (`_chariot`), college (`_college`).

### `shared/widgets/photo_viewer.dart`
- `showPhoto(path)` — full-screen zoomable photo dialog; `PhotoThumb` — thumbnail that opens it.

### `shared/widgets/preference_pickers.dart`
- `LanguagePicker` — English / हिन्दी tiles (+ disabled "More, coming soon").
- `AnswerModePicker` — Speak / Type tiles.

### `shared/widgets/select_tile.dart`
- `SelectTile` — selectable tile (blue border + tint when selected).
- `DashedBox` / `_DashedPainter` — dashed-border box (empty document slot).

### `shared/widgets/splash_screen.dart`
- `SplashScreen` — cold-start animation: wheel rolls in to the centre, name + tagline fade in, overlay fades out, then `onDone`. Same blue as the native launch screen.
