# Saarathi — change guide (future enhancements)

How to make the common changes safely: what to edit, in which order, what to regenerate, and how to check it.
Paths are from the project root.

---

## 0. Quick map

| Change | Files | Regenerate | Reinstall needed? |
|---|---|---|---|
| UI string (button, label, error, notification) | `lib/core/l10n/app_en.arb` + `app_hi.arb` | `flutter gen-l10n` | No, hot restart |
| Question text / options / validation / order | `assets/config/education_loan.json` | — (guide audio if text changed) | No, hot restart |
| Hide a question | JSON: `"enabled": false` | — | No |
| New question | JSON (+ guide audio) | `dart run tool/generate_guide_audio.dart` (optional) | No |
| New section | JSON | — | Existing applications: see §2.6 |
| New document type | JSON + `DocType` enum | — | No |
| New DB column / table | `tables.dart`, `app_database.dart`, entity, mapper, repository | `dart run build_runner build --delete-conflicting-outputs` | **No — test the upgrade without uninstalling** |
| Timings, limits, demo values | Constants listed in §4 | — | No |

After **every** change: `flutter analyze` → run the app → check English **and** Hindi.

---

## 1. Strings (AppLocalizations)

### 1.1 How it works (one paragraph)
UI strings live in two ARB files: `lib/core/l10n/app_en.arb` (the **template**: every key must exist here) and `app_hi.arb`.
`flutter gen-l10n` reads `l10n.yaml` and generates `lib/core/l10n/gen/app_localizations*.dart`: one getter (or method, if it has placeholders) per key.
Widgets use `context.l10n.<key>`. The language comes from `SessionCubit` → `MaterialApp.router(locale:)`.
The "Because l10n.yaml exists…" message from `gen-l10n` is normal — it just means it used `l10n.yaml`.

> **Not in ARB:** question text, options, hints, section titles, document titles. Those are content and live in the JSON config (§2), with `en` + `hi` side by side.

### 1.2 Change an existing string
Example: Home's "Keep these ready" list — change "Your PAN card".
1. Find the key: search the text in `app_en.arb` → `"readyPan": "Your PAN card"`.
2. Edit **both** files:
   ```json
   // app_en.arb
   "readyPan": "Your PAN card (front side)",
   // app_hi.arb
   "readyPan": "आपका पैन कार्ड (सामने की तरफ़)",
   ```
3. `flutter gen-l10n`.
4. Hot restart; check both languages (Account → language, or the EN / हि chip on Home).

No Dart change: every widget using `l.readyPan` picks it up.

### 1.3 Add a new string
Example: a "Need help?" link on the Home tab.
1. `app_en.arb` — add the key (camelCase, named for meaning, not position):
   ```json
   "needHelp": "Need help?",
   ```
2. `app_hi.arb` — same key, **real Hindi** (Devanagari, not transliteration):
   ```json
   "needHelp": "मदद चाहिए?",
   ```
3. `flutter gen-l10n` → `AppLocalizations` now has `String get needHelp`.
4. Use it:
   ```dart
   final l = context.l10n;
   LinkButton(label: l.needHelp, onPressed: ...);
   ```
If you forget the Hindi key, gen-l10n warns about an untranslated message and Hindi shows the English text. Fix the warning — don't leave it.

### 1.4 String with a value (placeholder)
Example: "Hi, Parth".
```json
// app_en.arb
"greeting": "Hi, {name}",
"@greeting": { "placeholders": { "name": { "type": "String" } } },
// app_hi.arb
"greeting": "नमस्ते, {name}",
```
- The `@greeting` metadata goes in the **template (en) only**.
- Generated as a method: `l.greeting(user.firstName)`.
- Existing examples to copy: `loanCardTitle` (`#{no}`), `resendIn` (`{time}`), `headlineStart` (`{dest}`).
- Numbers: use `"type": "int"` and format in Dart (e.g. `formatInr`) before passing, or keep it `String`.

### 1.5 Rename or delete a key
- **Rename:** change it in both ARBs, run `gen-l10n`, then `flutter analyze` lists every broken use — fix each.
- **Delete:** search the key in `lib/` first; remove from both ARBs; `gen-l10n`; `analyze`.

### 1.6 Notification text
Notifications are built outside widgets, so they use `lookupAppLocalizations(Locale(lang))` (see `application_alerts.dart`, `main.dart`). Add the key to both ARBs the same way; then use it there. Channel names are created once at first launch — renaming a channel string shows only on a fresh install.

### 1.7 Checklist
- [ ] Key in **both** ARB files, Hindi is real Hindi
- [ ] Placeholders: `@key` metadata in `app_en.arb`
- [ ] `flutter gen-l10n` ran; generated files changed (commit them too — they're tracked)
- [ ] No hard-coded string left in the widget
- [ ] Checked in both languages; long Hindi text doesn't overflow

---

## 2. Questions, sections and documents (config)

Everything the borrower is asked comes from `assets/config/education_loan.json`, parsed by `QuestionConfigLoader` into `LoanConfig`.
Overview cards, progress / chariot, question screens, review, verifier and approver screens all read from it — **no widget change** for normal content changes.

> Tip: turn off format-on-save for JSON (or keep the file's style), so the diff shows only your change.

### 2.1 Shape reference

```jsonc
{
  "loanType": "education",
  "version": 1,
  "destination": { "icon": "college", "label": { "en": "your college", "hi": "आपका कॉलेज" } },
  "sections": [
    {
      "id": "course",                 // stable key, stored in section_states — never rename once used
      "order": 2,                     // sorted by this
      "kind": "questions",            // questions | documents | review
      "title":     { "en": "...", "hi": "..." },
      "whyWeAsk":  { "en": "...", "hi": "..." },
      "estimatedMinutes": 3,          // "minutes left" on the overview
      "questions": [ /* see below */ ],
      "documents": [ /* only for kind: documents */ ]
    }
  ]
}
```

**Question fields**

| Field | Required | Values / notes |
|---|---|---|
| `id` | yes | Unique, snake_case. Stored in `answers.question_id` and used as the audio file name. **Never rename** once answers exist (old answers would be orphaned). |
| `order` | yes | Position inside the section |
| `label` | yes | `{en, hi}` — the question |
| `shortLabel` | no | `{en, hi}` — used on review / evaluator screens; falls back to `label` |
| `hint` | no | `{en, hi}` — example under the question ("e.g. B.Tech, MBA") |
| `answeredBy` | yes | `student` \| `parent` (parent shows a "for your parent" tag) |
| `inputType` | yes | `voice` \| `chips` \| `keypad` \| `picker` |
| `voiceMode` | voice | `translate` (English meaning) \| `translit` (names, IDs: same words in Latin letters) |
| `pickerType` | picker | `date` \| `month` |
| `options` | chips | `[{ "value": "pg", "label": {en, hi} }]` — `value` is stored, label is shown |
| `required` | no | default `false`. Only required questions decide "section complete" and progress |
| `enabled` | no | `false` hides it without deleting |
| `validation` | no | `minLength`, `maxLength` (text) · `format: inr \| mobile`, `min`, `max` (keypad) · `yearsFrom`, `yearsTo` (picker, relative to today, negative = past) |

A missing `hi` falls back to English — but always write the Hindi.

### 2.2 Add a question
Example: "What is your PAN number?" in *About you*.

1. Add to `sections[about_you].questions`:
   ```json
   {
     "id": "pan_number",
     "order": 5,
     "label": { "en": "What is your PAN number?", "hi": "आपका पैन नंबर क्या है?" },
     "shortLabel": { "en": "PAN number", "hi": "पैन नंबर" },
     "hint": { "en": "10 characters, e.g. ABCDE1234F", "hi": "10 अक्षर, जैसे ABCDE1234F" },
     "answeredBy": "student",
     "inputType": "voice",
     "voiceMode": "translit",
     "required": true,
     "validation": { "minLength": 10, "maxLength": 10 }
   }
   ```
   - `translit` because a PAN should come back as the same letters, not "translated".
   - Keypad is digits-only, so it can't take a PAN.
2. Check `order` values don't clash (renumber if inserting in the middle).
3. Guide audio (optional — a missing clip is skipped silently): see §2.5.
4. Hot restart → open the section → answer by voice and by typing → check review, verifier and approver screens show it.

**Other input types — copy-paste starters**
```jsonc
// Chips
{ "id": "hostel_needed", "order": 7, "answeredBy": "student", "inputType": "chips", "required": true,
  "label": { "en": "Will you stay in a hostel?", "hi": "क्या आप हॉस्टल में रहेंगे?" },
  "options": [
    { "value": "yes", "label": { "en": "Yes", "hi": "हाँ" } },
    { "value": "no",  "label": { "en": "No",  "hi": "नहीं" } } ] }

// Amount (₹, Indian grouping, words below)
{ "id": "hostel_fee", "order": 8, "answeredBy": "student", "inputType": "keypad", "required": false,
  "label": { "en": "What is the yearly hostel fee?", "hi": "हॉस्टल की सालाना फ़ीस कितनी है?" },
  "validation": { "format": "inr", "min": 0, "max": 2000000 } }

// Mobile (+91, 10 digits)
{ "id": "alt_mobile", "order": 9, "answeredBy": "student", "inputType": "keypad",
  "label": { "en": "Another mobile number", "hi": "दूसरा मोबाइल नंबर" },
  "validation": { "format": "mobile" } }

// Month picker (from 1 year ago to 3 years ahead)
{ "id": "course_end", "order": 10, "answeredBy": "student", "inputType": "picker", "pickerType": "month",
  "label": { "en": "When does your course end?", "hi": "आपका कोर्स कब ख़त्म होगा?" },
  "validation": { "yearsFrom": -1, "yearsTo": 6 } }
```

### 2.3 Change, reorder, hide or remove a question
- **Text / options / hint:** edit in place, both languages. Regenerate its guide audio if `label` changed.
- **Validation:** edit the `validation` block. Existing saved answers aren't re-checked; new edits are.
- **Reorder:** change `order` values.
- **Hide:** `"enabled": false` (safe; answers stay in the DB).
- **Make required / optional:** flip `required`. For drafts, section status is recomputed on the next save (a section can go back to *in progress* if a new required answer is missing).
- **Remove:** prefer `enabled: false`. If you delete it, also delete its two mp3 files.
- **Changing a chip `value`:** old answers keep the old value and won't match an option — add a new option instead, or migrate data.

### 2.4 Question IDs used in code (don't rename / remove without updating)

| ID | Used in | For |
|---|---|---|
| `course_name` | `evaluator/domain/watch_queue.dart` | Course on the queue card |
| `course_name`, `college_name`, `loan_amount`, `monthly_income` | `evaluator/presentation/approver_screen.dart` (`_Summary`) | Approver summary figures |
| `loan_amount` | `journey/presentation/review/review_screen.dart` | Shown in bold on review |

To put a new key figure on the approver summary: add a `cell(...)` in `_Summary` with `value('<question_id>')` and a label key in both ARBs.

### 2.5 Guide audio for questions
The guide reads questions from `assets/audio/<en|hi>/<questionId>.mp3` (already declared in `pubspec.yaml`).
```bash
# Put the key in the git-ignored .env as SARVAM_KEY=... (or export SARVAM_KEY in the shell), then:
dart run tool/generate_guide_audio.dart
# Clear the key from .env afterwards. Never commit it.
```
- It regenerates clips for **every** question (both languages) with Sarvam Bulbul — voice, speed and model are constants at the top of `tool/generate_guide_audio.dart` (`_speaker`, `_pace`, `_model`).
- No key? Skip it: the question works without audio (the mic opens straight away in Speak mode).

### 2.6 Add a section
Example: a *Hostel* section between *Loan needs* and *Co-borrower*.
1. Add the section object with a new `id`, `"kind": "questions"`, title, whyWeAsk, estimatedMinutes and its questions.
2. Renumber `order` of the following sections (co_borrower → 5, documents → 6, review → 7).
3. Nothing else for **new** applications: overview card, chariot checkpoint, unlocking, progress, review and evaluator section chips all come from the config.

⚠ **Existing applications:** section rows (`section_states`) are created once, when an application starts, one per section in the config at that time. An older application has no row for the new section, so it shows as *locked* forever and its draft can't reach review.
- For a demo: clear app data (or start a new application) after adding a section.
- Properly: make `_writeSections` in `application_repository_impl.dart` **upsert** (insert the row if it doesn't exist), or add a one-time backfill in a DB migration that inserts the missing `section_states` rows for drafts.

**Removing a section:** set its questions to `enabled: false` rather than deleting the section (same row issue in reverse). Never remove the `documents` or `review` sections — code looks them up (`LoanConfig.documentsSection`, `reviewSection`).

### 2.7 Add or change a document
**Change** title / hint / why / required / reusable: edit the item in `sections[documents].documents`. Done.

**Add a new document type** (example: last year's marksheet):
1. Domain enum — `lib/features/documents/domain/document.dart`:
   ```dart
   enum DocType implements WireEnum {
     pan('pan'),
     admissionLetter('admission_letter'),
     marksheet('marksheet');          // new; wire value = the JSON "type"
     ...
   }
   ```
   The loader maps the JSON `type` with `byWire(DocType.values, ...)` — without this enum value the app fails at startup.
2. JSON:
   ```json
   {
     "type": "marksheet",
     "required": false,
     "reusable": false,
     "title": { "en": "Last marksheet", "hi": "पिछली मार्कशीट" },
     "hint":  { "en": "Latest year · first page", "hi": "पिछला साल · पहला पन्ना" },
     "why":   { "en": "Shows your academic record.", "hi": "आपका पढ़ाई का रिकॉर्ड दिखाता है।" }
   }
   ```
3. No DB migration: `documents.doc_type` is a text column.
4. Check: documents screen shows the new card; camera/gallery save it; verifier shows the photo; a `required: true` document blocks the section until added.

`reusable` is only implemented for PAN (copied from an earlier application in `DocumentsCubit._reuseEarlierPan` / `latestPanForUser`). Making another type reusable means generalising those two to take a `DocType`.

---

## 3. Adding a column to the database (with migration)

### 3.1 Why a migration
drift creates tables only on the first install (schema version 1). A phone that already has the app keeps the old table, so a new column in code but not in the file → `no such column` crash. The fix: raise `schemaVersion` and add the column in `onUpgrade`.

### 3.2 Worked example — borrower's city on the profile

**Step 1 — table** · `lib/core/db/tables.dart`, in `Users`:
```dart
TextColumn get city => text().nullable()();
```
Nullable (or `.withDefault(const Constant(''))`), because existing rows need a value. A plain non-null column fails on upgrade.

**Step 2 — version + migration** · `lib/core/db/app_database.dart`:
```dart
@override
int get schemaVersion => 2; // was 1

@override
MigrationStrategy get migration => MigrationStrategy(
  onCreate: (m) => m.createAll(),
  onUpgrade: (m, from, to) async {
    if (from < 2) await m.addColumn(users, users.city);
  },
  beforeOpen: (_) => customStatement('PRAGMA foreign_keys = ON'), // keep
);
```
- Fresh install → `onCreate` (all tables, already with `city`).
- Existing install (version 1) → `onUpgrade` adds the column; data is kept.
- `if (from < 2)` (not `== 1`) so future steps stack: `if (from < 3) ...`.

**Step 3 — regenerate**
```bash
dart run build_runner build --delete-conflicting-outputs
```
Updates `app_database.g.dart` (`UserRow.city`, `UsersCompanion.city`, `users.city`).

**Step 4 — domain entity** · `lib/features/session/domain/entities/user.dart`:
- `User`: add `final String? city;`, constructor param, add to `props`, to `copyWith` if editable.
- `NewUser`: add `final String? city;`.

**Step 5 — data layer** · `lib/features/session/data/user_repository_impl.dart`:
```dart
User _toEntity(UserRow r) => User(..., city: r.city);
// create():
city: Value(_blankToNull(u.city)),
```
To edit it later: add a parameter to `updatePreferences` (and to the `UserRepository` interface) or a new `updateProfile` method — interface first (domain), then the impl.

**Step 6 — presentation**
- `ProfileSetupCubit`: `city` in state + `copyWith` + `cityChanged(String v)`; pass it in `submit()` → `NewUser(city: ...)`.
- `ProfileSetupScreen`: one more `_Field`.
- ARB: `"cityLabel": "City"` / `"cityLabel": "शहर"` → `flutter gen-l10n`.
- Optional: a row in `AccountTab`.

**Step 7 — verify**
1. `flutter analyze` — no issues.
2. **Upgrade test:** with the old build installed and a user created, `flutter run` **without uninstalling** → app opens, old user still logged in, `city` empty.
3. Fresh install test → setup form saves the city.
4. Hindi screen check.

### 3.3 Column on an application-related table
Same steps, plus the project rules:
- Write it through the repository inside `_db.transaction(...)`, together with `_db.touchAndLog(...)` (updates `last_activity_at` + one `activity_events` row).
- Status-like columns: store enums as text with a `WireEnum` (`wire` value) and map with `byWire`.
- Timestamps: `integer()` UTC epoch ms (`nowMs()`); ids: UUID v4 text (`newId()`).
- Add it to the mapper in `journey/data/mappers.dart` and to the entity.

Example `onUpgrade` for two versions:
```dart
onUpgrade: (m, from, to) async {
  if (from < 2) await m.addColumn(users, users.city);
  if (from < 3) await m.addColumn(applications, applications.sanctionedAmount);
},
```

### 3.4 New table
1. Class in `tables.dart` (`@DataClassName('XRow')`, primary key, indexes if queried by a column).
2. Add it to `@DriftDatabase(tables: [...])`.
3. `schemaVersion++`; `onUpgrade`: `if (from < N) await m.createTable(xTable);`.
4. `build_runner`.
5. Domain entity + repository interface (domain) → impl with drift (data) → register in `injection.dart` → use in a Cubit.

### 3.5 Rename / remove / change a column
SQLite can't easily alter columns. Options:
- `m.renameColumn(table, 'old', table.newCol)` (drift helper) for renames.
- `m.alterTable(TableMigration(table))` to rebuild a table after removing or changing a column (drift copies data across).
- Simplest safe path: add a new column, copy data in `onUpgrade` with `customStatement('UPDATE ...')`, stop using the old one.

### 3.6 Checklist
- [ ] New column nullable or with default
- [ ] `schemaVersion` raised; `onUpgrade` step with `if (from < N)`
- [ ] `build_runner` ran
- [ ] Entity + mapper / `_toEntity` + repository (interface first)
- [ ] Application writes in a transaction with `touchAndLog`
- [ ] UI + ARB strings in both languages
- [ ] Tested **upgrade** (no uninstall) and fresh install

---

## 4. Other things you can configure

### 4.1 Timings and limits

| What | Where | Now |
|---|---|---|
| Autosave delay after typing | `question_cubit.dart` → `textChanged` (`Timer(... 700 ms)`) | 700 ms |
| Pause before the guide speaks on arrival | `question_cubit.dart` → `_arrivalPause` | 700 ms |
| Mic opens after arrival when muted | `question_cubit.dart` → `_speakThenListen` (400 ms timer) | 400 ms |
| Max recording length | `record_audio_capture.dart` → `maxRecord` | 25 s |
| Mic level sample rate | `record_audio_capture.dart` → `_levelEvery` | 100 ms |
| Room calibration / speech start / stop after silence / no-speech timeout | `silence_detector.dart` → `calibrationMs`, `speechStartMs`, `silenceStopMs`, `noSpeechTimeoutMs` | 500 ms / 200 ms / 1 s / 7 s |
| How loud counts as speech | `silence_detector.dart` → `marginDb`, `minThresholdDb`, `dropFromSpeechDb` | 12 dB, −45 dB, 15 dB |
| Sarvam request timeout | `sarvam_client.dart` → `_timeout` | 20 s |
| Retry wait on 429 | `sarvam_client.dart` → `_call` | 2 s, once |
| Draft reminder delay | `application_alerts.dart` → `nudgeAfter` | 10 min |
| Splash length | `splash_screen.dart` (controller duration) | 1.6 s |
| Chariot roll animation | `chariot_progress.dart` | 800 ms |

Silence settings: change one at a time and test on a real phone in a quiet **and** a noisy room — the emulator mic behaves differently.

### 4.2 Demo / business values
| What | Where |
|---|---|
| Demo OTP (works) | `login_cubit.dart` → `successOtp = '123456'` (and the `_DemoOtps` hint on `login_screen.dart`) |
| OTP resend countdown | `login_cubit.dart` → `sendOtp` (1 s periodic timer) |
| Application number format | `application_repository_impl.dart` → `create`: `'SA-${1042 + count}'` |
| Status → allowed moves | `transition_application.dart` → `_plan` (the transition table) |
| Which section is editable when | `section_rules.dart` → `canEditSection` |
| Progress formula | `progress.dart` → `computeProgress` |
| Verifier's pre-filled value | `verifier_review_cubit.dart` → `suggestVerified` |

### 4.3 Look and feel
- Colours: `lib/core/theme/app_colors.dart` (`AppColors`), corner radii `AppRadius`.
- Fonts / text sizes: `lib/core/theme/app_text.dart`; global widget styling: `app_theme.dart`.
- App icon / launch colour: `android/app/src/main/res/values/colors.xml` + `drawable/ic_launcher_foreground.xml`.
- Status pill colours: `journey_text.dart`.

### 4.4 Voice / guide
- Sarvam model and modes: `sarvam_client.dart` (`saaras:v4`, `transcribe` + `translate`/`translit`, `language_code=unknown`). Never add `sample_rate`.
- Guide voice: `tool/generate_guide_audio.dart` (`_speaker`, `_pace`, `_model`), then regenerate.
- Mute default / behaviour: `guide_audio_player.dart`.

### 4.5 Bigger changes (outline)
**Add a third language (e.g. Gujarati, `gu`)**
1. `app_gu.arb` with every key → `gen-l10n` (supportedLocales updates itself).
2. `LocalizedText` (`loan_config.dart`) has only `en` / `hi`: add `gu` (or change it to a map) and read it in `QuestionConfigLoader._text`.
3. Add `gu` text to every JSON item.
4. `LanguagePicker` tile; font support (Noto Sans Gujarati) in `app_text.dart`.
5. Guide audio: add `'gu': 'gu-IN'` to `_languages` in the tool + `assets/audio/gu/` in `pubspec.yaml`.

**Add another loan type (e.g. vehicle)**
- `QuestionConfigLoader.load(type)` reads `assets/config/<type>_loan.json`; `injection.dart` currently registers only `load('education')`.
- Add the JSON, register/choose the config per application (`applications.loan_type` already exists), and let screens read the config for that application's type.

---

## 5. Before you call a change done
1. `flutter analyze` → No issues.
2. Regenerated what the change needs (`gen-l10n`, `build_runner`, audio).
3. Ran it: the changed flow in **English and Hindi**, typed and spoken where relevant.
4. DB changes: upgrade tested without uninstalling.
5. Keys and personal data: none in code, assets, JSON or commits.
6. Note any non-obvious decision (and why) where the team will see it — e.g. the commit message.
