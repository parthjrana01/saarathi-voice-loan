# Saarathi Loan App — Flow & Requirements

Dec 11, 2026 · @Parth Rana

## Overview

A Flutter app for an education loan application where the borrower answers every question by typing or speaking, in English or Hindi, and two internal evaluators verify and approve it.

- **Why education loan:** every application has two people — a student comfortable in English and a parent co-borrower often more comfortable in their own language. Voice + native language solves a real problem here, not a decorative one.
- **Platform:** Android APK + GitHub repo. Backend is mocked: a local database behind a repository interface, so real APIs can replace it later without touching the UI.
- **Sarvam APIs:** speech-to-text with transcript + translation (required); text-to-speech used once, offline, to pre-generate the guide's question audio.

## Roles and app entry

The app opens on a role picker so both sides can be demoed on one phone; logout always returns here.

1. **Role selection** — Borrower or Evaluator.
2. **Borrower login** — mobile number, then OTP. Two static OTPs shown on screen with labels: one succeeds, one shows the failure state.
3. **First-time profile setup** (new mobile numbers only) — first, middle and last name; email (optional); **app language** (English or Hindi, more marked "coming soon"); preferred way to answer (Speak or Type, changeable any time).
4. **Returning borrower** — straight to Home; the saved language and answer mode apply.
5. **Evaluator login** — pick one of two mock profiles: Verifier or Approver. No OTP needed.

Language is changeable from Account and from a quick switcher on the question screen. The UI language (English/Hindi) is separate from the **answer language**, which can be any language Sarvam's speech-to-text supports.

## Borrower home and application lifecycle

A borrower has at most one active application; a new one opens only after the last is sanctioned or rejected.

**Home** (bottom tabs: Home, Account)

- No application yet → a hero card with "Apply for an education loan", the time estimate (about 10 min) and the document checklist (PAN, admission letter).
- Active application → a resume card: current status, chariot progress, last activity ("Verifier sent back Course details · 2h ago"), and one button (Continue / Fix now / View).
- **Account** → profile details, app language, answer mode, logout.

**Statuses**

| Status | Set by | Borrower can edit? | Borrower sees |
| --- | --- | --- | --- |
| draft | Borrower starts the journey | Yes, all sections | Continue where you left off |
| submitted | Borrower final-submits | No | Under verification |
| needs\_correction | Verifier sends a section back | Only the sent-back sections | The evaluator's message on each section |
| verified | Verifier final-submits | No | Under approval |
| sanctioned | Approver approves | No | Congratulations, loan sanctioned |
| rejected | Approver rejects | No | Rejected, with the reason |

Disbursal, repayment and closure are shown as greyed future steps on the timeline; nothing in the app moves a loan into them. Every status change and every edit writes an **activity event** (who, what, when), which drives the last-activity card, the loan timeline and the notifications.

&#91;embedded content: application statuses · 6 states, 2 evaluators\]

The only loop is the correction loop between Verifier and borrower; the Approver either sanctions or rejects.

## Journey structure and questions

The journey is 6 steps: 4 question pages, 1 document page, 1 review page. All questions load from one config file (`education_loan.json`), so a new loan type is a new config, not new code.

A page unlocks only when the one before it is complete. Completed pages show the saved answers with Edit; the current page shows its % complete.

**Input types:** *voice* = can be spoken or typed; *chips* = tap one option; *keypad* = numbers only; *picker* = date picker. Spoken name fields store a transliteration instead of a translation.

| # | Page | Question | Answered by | Input | Required |
| --- | --- | --- | --- | --- | --- |
| 1 | About you | Full name as on PAN | Student | voice (name) | Yes |
| 1 | About you | Date of birth | Student | picker | Yes |
| 1 | About you | Gender | Student | chips | Yes |
| 1 | About you | Current home address | Student | voice | Yes |
| 2 | Your course | Course level (UG / PG / Diploma) | Student | chips | Yes |
| 2 | Your course | Course name | Student | voice | Yes |
| 2 | Your course | College or university name | Student | voice | Yes |
| 2 | Your course | Studying in India or abroad | Student | chips | Yes |
| 2 | Your course | Course start date | Student | picker | Yes |
| 2 | Your course | Admission status (confirmed / awaiting) | Student | chips | Yes |
| 3 | Loan needs | Total course fee (₹) | Student | keypad | Yes |
| 3 | Loan needs | Living and other expenses (₹) | Student | keypad | No |
| 3 | Loan needs | Scholarship or own contribution (₹) | Student | keypad | No |
| 3 | Loan needs | Loan amount needed (₹) | Student | keypad | Yes |
| 3 | Loan needs | Your plan after the course | Student | voice | No |
| 4 | Co-borrower | Relationship to student | Parent | chips | Yes |
| 4 | Co-borrower | Co-borrower's full name | Parent | voice (name) | Yes |
| 4 | Co-borrower | Co-borrower's mobile number | Parent | keypad | Yes |
| 4 | Co-borrower | Occupation (salaried / self-employed / business / retired) | Parent | chips | Yes |
| 4 | Co-borrower | Employer or business name | Parent | voice | Yes |
| 4 | Co-borrower | Monthly income (₹) | Parent | keypad | Yes |
| 4 | Co-borrower | Any existing loan EMIs? | Parent | chips | Yes |
| 5 | Documents | Student PAN card photo | Student | camera | Yes |
| 5 | Documents | Admission or offer letter photo | Student | camera | Yes |
| 6 | Review | All answers, then final confirm and submit | Student | — | — |

**Why we ask (one line shown on each page):**

- About you — to confirm your identity and match it with your PAN.
- Your course — the loan is paid to your college, so we need its details.
- Loan needs — so we lend what the course actually costs, not more.
- Co-borrower — a parent shares repayment, so their income decides how much you can borrow.
- Documents — to complete your KYC and confirm your admission.

## Answering questions

One question is shown at a time, asked aloud by the guide; the borrower can speak or type without ever hunting for a mic button.

**Question screen**

- Guide character (Lottie) at the top; the question text below it, with a replay button.
- The question audio plays on arrival (pre-generated per question per UI language, bundled as assets). A mute toggle sits in the app bar.
- **Speak mode:** when the audio ends, the mic opens by itself. Recording stops after about 1.5 s of silence or on "Done".
- **Type mode / always:** the text field is always visible. Typing cancels listening for that question.
- Chips, keypad and picker questions never use the mic.
- Page footer: Back, Next, and "Answered 3 of 5".

**Voice pipeline** — each spoken answer moves through these states, shown as a chip on the answer:

1. recording
2. uploading — audio sent to Sarvam speech-to-text
3. processing — transcript (answer language) and translation (English; transliteration for name fields)
4. done — both shown to the borrower, who can re-record or edit the transcript
5. failed — Retry, or type instead

The borrower can move to the next question while an earlier one is still processing. A page cannot be marked complete while any answer is uploading, processing or failed.

**What is stored per answer**

| Field | Typed answer | Spoken answer |
| --- | --- | --- |
| inputMode | typed | voice |
| value | the typed value | — |
| transcript | — | original language text |
| translation | — | English (or transliteration for names) |
| answerLanguage | UI language | language spoken |
| verifiedValue | — | filled by Verifier |
| status | done | recording → done / failed |

The borrower's own answer is never overwritten by an evaluator; the verified value is a separate field with who and when.

## Documents

Step 5 collects two photos: the student's PAN card and the admission or offer letter. Dummy documents are fine for the demo.

- Capture with the camera (gallery allowed as a fallback); preview, retake or confirm.
- Each document card shows: name, why it is needed, status (missing / uploaded / sent back).
- Files are saved locally; the database keeps the path, type and upload time.
- No blur or glare checks in this build (roadmap item).

**PAN reuse (stretch):** documents belong to the user, not the application. If the same user starts a new application later, the PAN card is already attached and can be replaced.

## Review, submit and corrections

After final submit the application is read-only, except for sections an evaluator sends back.

1. **Review page** — every section collapsed with its answers; spoken answers show transcript and translation; Edit on each section returns to that page.
2. **Final confirm** — a bottom sheet: "Once submitted, you can't change answers unless our team asks you to." Confirm → status `submitted`.
3. **Sent back** — the Verifier marks one or more sections with a message. Status becomes `needs_correction`; the borrower gets a notification.
4. **Fixing** — only the sent-back sections unlock, each showing the evaluator's message at the top. Other sections stay read-only.
5. **Resubmit** — back to `submitted`; the Verifier sees which sections changed.

## Evaluator flow

Two evaluators in a maker–checker pair: the Verifier prepares clean data, the Approver decides. This mirrors DV → CM/CC in a real LOS, at the smallest useful size.

**Queue (both roles)** — a list of applications at their stage: borrower name, amount, submitted time, a "voice answers: 4" badge. Verifier sees `submitted`; Approver sees `verified`.

**Verifier**

- Opens an application and goes section by section.
- Each spoken answer shows a "Spoken in Hindi" badge, the transcript and the translation side by side, plus a field to fill the **verified value**.
- Typed, chip, keypad and picker answers are shown as plain values to check.
- Each section: Approve, or Send back with a required message.
- Final action: if any section was sent back → `needs_correction`; if all approved → `verified`.

**Approver**

- Read-only view: borrower's original answer and the verified value side by side, documents, and the activity timeline.
- Two buttons: Approve → `sanctioned`, or Reject with a reason → `rejected`.

**Notifications to the borrower** (local notifications, same device): sent back, verified, sanctioned, rejected. Tapping one opens the application.

## Progress, guide and nudges

Engagement here lowers anxiety and makes progress feel real; there are no points, streaks or countdowns, because this is a borrowing decision.

- **Chariot progress bar** — a road with 6 checkpoints (one per step). A small chariot sits at the borrower's position; the road ends at a college icon. Shown on the application overview and in the question screen header, with % complete and "about N min left".
- **The guide ("Saarathi")** — the company name means charioteer; the same character drives the chariot and asks the questions. One line of encouragement at halfway and at submit, in the UI language.
- **Why we ask** — one line under each page title (see the journey table).
- **Drop-off nudge** — when the borrower leaves a question page with the application in `draft`, schedule one local notification for 10 minutes later, e.g. "Only 2 questions left in Your course", in the UI language. Only one pending nudge per application: leaving another page replaces it; returning or submitting cancels it.

## Data entities

Six tables in the local database are enough; the question config stays a bundled JSON file, not a table. Starting point for the LLD.

| Entity | Key fields | Notes |
| --- | --- | --- |
| User | id, mobile, firstName, middleName, lastName, email, uiLanguage, answerMode, createdAt | Borrowers only; evaluators are two hard-coded profiles |
| Application | id, userId, loanType, status, currentStep, createdAt, submittedAt, lastActivityAt | One active per user |
| SectionState | applicationId, sectionId, status (locked / in\_progress / complete / sent\_back / approved), evaluatorMessage, updatedAt | One row per page per application |
| Answer | id, applicationId, questionId, inputMode, value, transcript, translation, answerLanguage, audioPath, processingStatus, verifiedValue, verifiedBy, verifiedAt, updatedAt | Borrower fields and evaluator fields kept apart |
| Document | id, userId, applicationId, docType, filePath, status, uploadedAt | userId enables PAN reuse |
| ActivityEvent | id, applicationId, actor (borrower / verifier / approver), type, payload, createdAt | Feeds last-activity card, timeline, notifications |

**Question config (per question):** id, sectionId, order, label (en, hi), audioAsset (en, hi), answeredBy, inputType (voice / name / chips / keypad / picker), options, required, validation.

**Section config (per page):** id, order, title (en, hi), whyWeAsk (en, hi), estimatedMinutes.

## Out of scope and open questions

These are designed but not built; each goes into the README roadmap with its reason.

- Automatic value extraction from speech ("paanch lakh" → ₹5,00,000) — the Verifier fills values for now.
- Hand the phone to the parent for the co-borrower page, with its own answer language — parked, revisit if time remains.
- Photo quality checks (blur, glare, edges) and reading the PAN from the photo.
- Application strength meter, DigiLocker prefill, more loan types, separate DV / CM / CC roles.
- A real backend; the Sarvam key stays in the app for the demo, which is flagged in the README as a known risk (a small proxy would hide it).

**Open questions**

- [ ] Exact Sarvam call shape: one speech-to-text call in translate mode plus one in transcribe mode, or transcribe plus text translation? Check the docs before the LLD.
- [ ] Answer language: same as UI language by default, or asked once at the start of the journey?
- [ ] Is the guide's audio voice male or female, and which Bulbul speaker?
