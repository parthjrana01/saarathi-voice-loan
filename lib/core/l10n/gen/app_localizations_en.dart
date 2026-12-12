// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Saarathi';

  @override
  String get back => 'Back';

  @override
  String get next => 'Next';

  @override
  String get continueLabel => 'Continue';

  @override
  String get edit => 'Edit';

  @override
  String get cancel => 'Cancel';

  @override
  String get retry => 'Retry';

  @override
  String get done => 'Done';

  @override
  String get view => 'View';

  @override
  String get required => 'Required';

  @override
  String get somethingWrong => 'Something went wrong. Please try again.';

  @override
  String get roleHeadline => 'Education loans, in your language.';

  @override
  String get roleSub =>
      'Answer by speaking or typing. Hindi or English. About 10 minutes.';

  @override
  String get continueAs => 'Continue as';

  @override
  String get roleBorrower => 'Borrower';

  @override
  String get roleBorrowerSub => 'Apply for an education loan';

  @override
  String get roleEvaluator => 'Evaluator';

  @override
  String get roleEvaluatorSub => 'Verify or approve applications';

  @override
  String get demoFooter => 'Demo build · all data stays on this phone';

  @override
  String get loginTitle => 'Log in with your mobile';

  @override
  String get loginSub =>
      'We\'ll send a 6-digit OTP. New here? We\'ll set up your profile next.';

  @override
  String get mobileLabel => 'Mobile number';

  @override
  String get mobileInvalid =>
      'Enter a 10-digit mobile number starting with 6, 7, 8 or 9';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get enterOtp => 'Enter OTP';

  @override
  String resendIn(String time) {
    return 'Resend OTP in $time';
  }

  @override
  String get resendOtp => 'Resend OTP';

  @override
  String get demoOtps => 'Demo OTPs';

  @override
  String get demoOtpSuccess => 'Success';

  @override
  String get demoOtpFailure => 'Failure (shows error)';

  @override
  String get otpWrong => 'That OTP is not correct. Check it and try again.';

  @override
  String get verifyContinue => 'Verify and continue';

  @override
  String get setupStep => 'Step 1 of 1 · One-time setup';

  @override
  String get setupTitle => 'Tell us about you';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get middleNameOptional => 'Middle name (optional)';

  @override
  String get middleNameHint => 'Middle name';

  @override
  String get emailOptional => 'Email (optional)';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailInvalid => 'Enter a valid email or leave it empty';

  @override
  String get appLanguage => 'App language';

  @override
  String get selected => 'Selected';

  @override
  String get more => 'More';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get howAnswer => 'How do you want to answer?';

  @override
  String get speak => 'Speak';

  @override
  String get type => 'Type';

  @override
  String get switchAnyTime =>
      'You can switch any time, even in the middle of a question.';

  @override
  String get saveContinue => 'Save and continue';

  @override
  String get namaste => 'Namaste,';

  @override
  String get navHome => 'Home';

  @override
  String get navAccount => 'Account';

  @override
  String get applyTitle => 'Apply for an education loan';

  @override
  String get applySub =>
      'Takes about 10 minutes. Speak or type, in Hindi or English.';

  @override
  String get applyButton => 'Start application';

  @override
  String get applyAgain => 'Start a new application';

  @override
  String get keepReady => 'Keep these ready';

  @override
  String get readyPan => 'Your PAN card';

  @override
  String get readyAdmission => 'Admission or offer letter';

  @override
  String get readyParent => 'A parent for the co-borrower part';

  @override
  String loanCardTitle(String no) {
    return 'Education loan · #$no';
  }

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusSubmitted => 'Under verification';

  @override
  String get statusNeedsCorrection => 'Needs a fix';

  @override
  String get statusVerified => 'Under approval';

  @override
  String get statusSanctioned => 'Sanctioned';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusResubmitted => 'Resubmitted';

  @override
  String headlineStart(String dest) {
    return 'Your road to $dest starts here';
  }

  @override
  String headlineOnWay(String dest) {
    return 'On your way to $dest';
  }

  @override
  String headlineHalfway(String dest) {
    return 'You\'re halfway to $dest';
  }

  @override
  String headlineAlmost(String dest) {
    return 'Almost at $dest';
  }

  @override
  String get headlineSubmitted => 'We\'re checking your application';

  @override
  String get headlineNeedsCorrection => 'Our team needs you to fix something';

  @override
  String get headlineVerified => 'Verified. Waiting for approval';

  @override
  String get headlineSanctioned => 'Congratulations, your loan is sanctioned!';

  @override
  String get headlineRejected => 'Your application was not approved';

  @override
  String rejectedReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String percentComplete(int percent) {
    return '$percent% complete';
  }

  @override
  String minutesLeft(int minutes) {
    return 'About $minutes min left';
  }

  @override
  String lastActivity(String text, String ago) {
    return 'Last activity: $text · $ago';
  }

  @override
  String get actContinue => 'Continue application';

  @override
  String get actFixNow => 'Fix now';

  @override
  String get actView => 'View application';

  @override
  String get evAppCreated => 'Application started';

  @override
  String evAnswerSaved(String section) {
    return 'answer saved in $section';
  }

  @override
  String evSectionCompleted(String section) {
    return 'completed $section';
  }

  @override
  String get evSubmitted => 'Application submitted';

  @override
  String evSentBack(String sections) {
    return 'Sent back $sections';
  }

  @override
  String evResubmitted(String sections) {
    return 'Borrower resubmitted $sections';
  }

  @override
  String get evVerified => 'Verified all sections';

  @override
  String get evSanctioned => 'Loan sanctioned';

  @override
  String get evRejected => 'Application rejected';

  @override
  String get evDocUploaded => 'document added';

  @override
  String evSectionReviewed(String section) {
    return 'Reviewed $section';
  }

  @override
  String evAnswerVerified(String section) {
    return 'Verified an answer in $section';
  }

  @override
  String get justNow => 'just now';

  @override
  String minutesAgo(int n) {
    return '$n min ago';
  }

  @override
  String hoursAgo(int n) {
    return '$n h ago';
  }

  @override
  String daysAgo(int n) {
    return '$n d ago';
  }

  @override
  String get accountTitle => 'Account';

  @override
  String get profile => 'Profile';

  @override
  String get nameLabel => 'Name';

  @override
  String get mobile => 'Mobile';

  @override
  String get email => 'Email';

  @override
  String get answerMode => 'Answer mode';

  @override
  String get logout => 'Log out';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get voiceKey => 'Voice key (Sarvam)';

  @override
  String get keySet => 'Entered';

  @override
  String get keyNotSet => 'Not entered';

  @override
  String get overviewTitle => 'Education loan';

  @override
  String overviewSub(String no, String status) {
    return '#$no · $status';
  }

  @override
  String countOf(int n, int total) {
    return '$n of $total';
  }

  @override
  String aboutMinutes(int n) {
    return '~$n min';
  }

  @override
  String get unlockTip =>
      'Sections unlock in order. Your answers save as you go, so you can stop and come back any time.';

  @override
  String get readOnlyTip =>
      'Your application is with our team. Answers are read-only unless we ask you to fix something.';

  @override
  String get correctionTip =>
      'Fix the sections marked Sent back, then resubmit from Review.';

  @override
  String get sentBack => 'Sent back';

  @override
  String get fixNow => 'Fix now';

  @override
  String get start => 'Start';

  @override
  String get messageFromTeam => 'Message from our team';

  @override
  String questionOf(int n, int total) {
    return 'Question $n of $total';
  }

  @override
  String whyWeAsk(String text) {
    return 'Why we ask: $text';
  }

  @override
  String get askParent => 'Ask your parent';

  @override
  String get typeHint => 'Or type your answer';

  @override
  String get typeHintPlain => 'Type your answer';

  @override
  String answeredOf(int n, int total) {
    return 'Answered $n of $total';
  }

  @override
  String get pickDate => 'Pick a date';

  @override
  String get pickMonth => 'Pick a month';

  @override
  String get change => 'Change';

  @override
  String get enterAmount => 'Enter amount';

  @override
  String get enterMobile => '10-digit mobile number';

  @override
  String get errTooShort => 'That looks too short';

  @override
  String get errTooLong => 'That is too long';

  @override
  String errBelowMin(String value) {
    return 'Minimum is ₹$value';
  }

  @override
  String errAboveMax(String value) {
    return 'Maximum is ₹$value';
  }

  @override
  String get errInvalidMobile => 'Enter a valid 10-digit mobile number';

  @override
  String get tapToSpeak => 'Tap the mic and speak';

  @override
  String get tapToSpeakSub => 'Any language is fine';

  @override
  String get listening => 'Listening… speak in any language';

  @override
  String get listeningAuto => 'Stops by itself when you pause';

  @override
  String get processing => 'Understanding your answer…';

  @override
  String get processingSub => 'You can go to the next question meanwhile';

  @override
  String youSaid(String language) {
    return 'You said · $language';
  }

  @override
  String get inEnglish => 'In English';

  @override
  String get inEnglishLetters => 'In English letters';

  @override
  String get sayAgain => 'Say again';

  @override
  String get editText => 'Edit text';

  @override
  String get typeInstead => 'Type instead';

  @override
  String get failedTitle => 'Couldn\'t understand that';

  @override
  String get failedNoSpeech => 'Didn\'t catch that. Tap the mic to try again.';

  @override
  String get failedNetwork =>
      'No connection to Sarvam. Check your internet and retry.';

  @override
  String get failedKey => 'The Sarvam key was rejected. Enter it again.';

  @override
  String get failedBadAudio =>
      'The recording couldn\'t be read. Please say it again.';

  @override
  String get failedRateLimited => 'Too many requests. Wait a moment and retry.';

  @override
  String stillProcessing(int n, String label) {
    return 'Q$n · $label is still processing';
  }

  @override
  String failedPending(int n, String label) {
    return 'Q$n · $label needs another try';
  }

  @override
  String get micPermission => 'Allow microphone access to answer by voice.';

  @override
  String get micFailed => 'Couldn\'t start the microphone.';

  @override
  String get readOnlySection => 'This section is read-only.';

  @override
  String get muteGuide => 'Mute guide voice';

  @override
  String get unmuteGuide => 'Unmute guide voice';

  @override
  String get askAgain => 'Ask again';

  @override
  String get switchLanguage => 'Switch language';

  @override
  String get guideHalfway => 'Halfway there. You\'re doing great.';

  @override
  String get langHindi => 'Hindi';

  @override
  String get langEnglish => 'English';

  @override
  String get langGujarati => 'Gujarati';

  @override
  String get langMarathi => 'Marathi';

  @override
  String get langBengali => 'Bengali';

  @override
  String get langTamil => 'Tamil';

  @override
  String get langTelugu => 'Telugu';

  @override
  String get langKannada => 'Kannada';

  @override
  String get langMalayalam => 'Malayalam';

  @override
  String get langPunjabi => 'Punjabi';

  @override
  String get langOdia => 'Odia';

  @override
  String get keyTitle => 'Sarvam API key';

  @override
  String get keyBody =>
      'Spoken answers are understood by Sarvam. Paste your API key. It stays in memory and is never saved in the app\'s database.';

  @override
  String get keyHint => 'Paste your key';

  @override
  String get keySave => 'Use this key';

  @override
  String get keyRemember => 'Remember on this device';

  @override
  String get keyRememberSub =>
      'Stored encrypted in the Android Keystore. Off by default.';

  @override
  String get keyTest => 'Test key';

  @override
  String get keyTesting => 'Testing…';

  @override
  String get keyValid => 'Key works';

  @override
  String get keyInvalid => 'Sarvam rejected this key';

  @override
  String get keyNetwork => 'Couldn\'t reach Sarvam';

  @override
  String get keyForget => 'Forget key';

  @override
  String docsAdded(int n, int total) {
    return '$n of $total added';
  }

  @override
  String get docAdded => 'Added';

  @override
  String get docMissing => 'Missing';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get chooseGallery => 'Choose from gallery instead';

  @override
  String get retake => 'Retake';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get continueReview => 'Continue to review';

  @override
  String get fromEarlier => 'From your earlier application';

  @override
  String get photoFailed => 'Couldn\'t get the photo. Please try again.';

  @override
  String get reviewSub => 'Check everything once';

  @override
  String spokenIn(String language) {
    return 'Spoken · $language';
  }

  @override
  String answersCount(int n) {
    return '$n answers';
  }

  @override
  String get notAnswered => 'Not answered';

  @override
  String get submitApplication => 'Submit application';

  @override
  String get readyToSubmit => 'Ready to submit?';

  @override
  String get submitBody =>
      'Once submitted, you can\'t change answers unless our team asks you to fix something. We\'ll notify you at every step.';

  @override
  String get yesSubmit => 'Yes, submit';

  @override
  String get goBackCheck => 'Go back and check';

  @override
  String get resubmit => 'Resubmit application';

  @override
  String get submitSuccess =>
      'Submitted. Saarathi will take it from here and notify you.';

  @override
  String get submittedReadOnly => 'Submitted · read-only';

  @override
  String get fixFirst => 'Fix every section that was sent back first.';

  @override
  String get evaluator => 'Evaluator';

  @override
  String get yourQueue => 'Your queue';

  @override
  String tabVerifier(int n) {
    return 'Verifier · $n';
  }

  @override
  String tabApprover(int n) {
    return 'Approver · $n';
  }

  @override
  String get waitingVerification => 'Waiting for verification';

  @override
  String get waitingApproval => 'Waiting for approval';

  @override
  String get queueEmpty => 'Nothing waiting right now.';

  @override
  String get queueFooter =>
      'Verifiers see applications in Submitted. Approvers see only Verified ones. Mock profiles, no login needed.';

  @override
  String spokenAnswers(int n) {
    return '$n spoken answers';
  }

  @override
  String sectionsChanged(int n) {
    return '$n section changed';
  }

  @override
  String submittedAgo(String ago) {
    return 'Submitted $ago';
  }

  @override
  String resubmittedAgo(String ago) {
    return 'Resubmitted $ago';
  }

  @override
  String verifiedAgo(String ago) {
    return 'Verified $ago';
  }

  @override
  String verifierSectionOf(int n, int total) {
    return 'Verifier · section $n of $total';
  }

  @override
  String get transcriptLabel => 'TRANSCRIPT';

  @override
  String get translationLabel => 'TRANSLATION';

  @override
  String get transliterationLabel => 'IN ENGLISH LETTERS';

  @override
  String get verifiedValue => 'Verified value';

  @override
  String verifiedPrefix(String value) {
    return 'Verified: $value';
  }

  @override
  String get messageToBorrower => 'Message to borrower';

  @override
  String get messageHint => 'What needs fixing in this section?';

  @override
  String get sendBack => 'Send back';

  @override
  String get confirmSendBack => 'Send back section';

  @override
  String get approveSection => 'Approve section';

  @override
  String get approved => 'Approved';

  @override
  String get changed => 'Changed';

  @override
  String get finishReview => 'Finish review';

  @override
  String get finishSendBack => 'Return to borrower';

  @override
  String get finishVerify => 'Mark as verified';

  @override
  String get verifyAllFirst =>
      'Fill a verified value for every spoken answer first.';

  @override
  String get messageRequired => 'Write a message for the borrower.';

  @override
  String get noDocument => 'No photo';

  @override
  String get approverReadOnly => 'Approver · read-only';

  @override
  String get loanAsked => 'Loan asked';

  @override
  String get coIncome => 'Co-borrower income';

  @override
  String get courseLabel => 'Course';

  @override
  String get documentsLabel => 'Documents';

  @override
  String perMonth(String amount) {
    return '$amount/mo';
  }

  @override
  String get saidVsVerified => 'Borrower said vs verified';

  @override
  String get originalCol => 'ORIGINAL';

  @override
  String get verifiedCol => 'VERIFIED';

  @override
  String verifiedBy(String time) {
    return 'Verified by Verifier · $time';
  }

  @override
  String get activityTitle => 'Activity';

  @override
  String get reject => 'Reject';

  @override
  String get approveSanction => 'Approve · sanction';

  @override
  String get rejectReasonTitle => 'Reason for rejection';

  @override
  String get rejectReasonHint => 'Tell the borrower why';

  @override
  String get confirmReject => 'Reject application';

  @override
  String get notifChannelUpdates => 'Application updates';

  @override
  String get notifChannelReminders => 'Reminders';

  @override
  String get notifSentBackTitle => 'Please fix your application';

  @override
  String get notifSentBackBody => 'Our team sent back a section with a note.';

  @override
  String get notifVerifiedTitle => 'Application verified';

  @override
  String get notifVerifiedBody => 'It\'s now with our approver.';

  @override
  String get notifSanctionedTitle => 'Loan sanctioned!';

  @override
  String get notifSanctionedBody =>
      'Congratulations, your education loan is sanctioned.';

  @override
  String get notifRejectedTitle => 'Application not approved';

  @override
  String get notifRejectedBody => 'Open the app to see the reason.';

  @override
  String get nudgeTitle => 'Pick up where you left off';

  @override
  String nudgeBody(int n, String section) {
    return 'Only $n questions left in $section';
  }

  @override
  String nudgeBodySection(String section) {
    return 'Your application is waiting at $section';
  }

  @override
  String get orSayIt => 'Or say it instead';

  @override
  String get spokenVerifyNote =>
      'Our team will confirm this from what you said, or choose it below yourself.';

  @override
  String get verifyInvalid =>
      'One verified value isn\'t valid. Check the amounts and dates.';

  @override
  String get verifyPick => 'Pick the value the borrower said';

  @override
  String editedFromSpoken(String text) {
    return 'Edited from what you said: “$text”';
  }

  @override
  String get myLoans => 'My loans';

  @override
  String get myLoansEmpty => 'No loan applications yet.';

  @override
  String get typedLabel => 'Typed';

  @override
  String get selectedLabel => 'Selected';

  @override
  String get splashTagline => 'Your guide to an education loan';
}
