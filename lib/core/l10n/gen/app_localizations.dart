import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Saarathi'**
  String get appName;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @view.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get view;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @somethingWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get somethingWrong;

  /// No description provided for @roleHeadline.
  ///
  /// In en, this message translates to:
  /// **'Education loans, in your language.'**
  String get roleHeadline;

  /// No description provided for @roleSub.
  ///
  /// In en, this message translates to:
  /// **'Answer by speaking or typing. Hindi or English. About 10 minutes.'**
  String get roleSub;

  /// No description provided for @continueAs.
  ///
  /// In en, this message translates to:
  /// **'Continue as'**
  String get continueAs;

  /// No description provided for @roleBorrower.
  ///
  /// In en, this message translates to:
  /// **'Borrower'**
  String get roleBorrower;

  /// No description provided for @roleBorrowerSub.
  ///
  /// In en, this message translates to:
  /// **'Apply for an education loan'**
  String get roleBorrowerSub;

  /// No description provided for @roleEvaluator.
  ///
  /// In en, this message translates to:
  /// **'Evaluator'**
  String get roleEvaluator;

  /// No description provided for @roleEvaluatorSub.
  ///
  /// In en, this message translates to:
  /// **'Verify or approve applications'**
  String get roleEvaluatorSub;

  /// No description provided for @demoFooter.
  ///
  /// In en, this message translates to:
  /// **'Demo build · all data stays on this phone'**
  String get demoFooter;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in with your mobile'**
  String get loginTitle;

  /// No description provided for @loginSub.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a 6-digit OTP. New here? We\'ll set up your profile next.'**
  String get loginSub;

  /// No description provided for @mobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get mobileLabel;

  /// No description provided for @mobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number starting with 6, 7, 8 or 9'**
  String get mobileInvalid;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @enterOtp.
  ///
  /// In en, this message translates to:
  /// **'Enter OTP'**
  String get enterOtp;

  /// No description provided for @resendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP in {time}'**
  String resendIn(String time);

  /// No description provided for @resendOtp.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOtp;

  /// No description provided for @demoOtps.
  ///
  /// In en, this message translates to:
  /// **'Demo OTPs'**
  String get demoOtps;

  /// No description provided for @demoOtpSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get demoOtpSuccess;

  /// No description provided for @demoOtpFailure.
  ///
  /// In en, this message translates to:
  /// **'Failure (shows error)'**
  String get demoOtpFailure;

  /// No description provided for @otpWrong.
  ///
  /// In en, this message translates to:
  /// **'That OTP is not correct. Check it and try again.'**
  String get otpWrong;

  /// No description provided for @verifyContinue.
  ///
  /// In en, this message translates to:
  /// **'Verify and continue'**
  String get verifyContinue;

  /// No description provided for @setupStep.
  ///
  /// In en, this message translates to:
  /// **'Step 1 of 1 · One-time setup'**
  String get setupStep;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about you'**
  String get setupTitle;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @middleNameOptional.
  ///
  /// In en, this message translates to:
  /// **'Middle name (optional)'**
  String get middleNameOptional;

  /// No description provided for @middleNameHint.
  ///
  /// In en, this message translates to:
  /// **'Middle name'**
  String get middleNameHint;

  /// No description provided for @emailOptional.
  ///
  /// In en, this message translates to:
  /// **'Email (optional)'**
  String get emailOptional;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'you@example.com'**
  String get emailHint;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email or leave it empty'**
  String get emailInvalid;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get appLanguage;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @howAnswer.
  ///
  /// In en, this message translates to:
  /// **'How do you want to answer?'**
  String get howAnswer;

  /// No description provided for @speak.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get speak;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @switchAnyTime.
  ///
  /// In en, this message translates to:
  /// **'You can switch any time, even in the middle of a question.'**
  String get switchAnyTime;

  /// No description provided for @saveContinue.
  ///
  /// In en, this message translates to:
  /// **'Save and continue'**
  String get saveContinue;

  /// No description provided for @namaste.
  ///
  /// In en, this message translates to:
  /// **'Namaste,'**
  String get namaste;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get navAccount;

  /// No description provided for @applyTitle.
  ///
  /// In en, this message translates to:
  /// **'Apply for an education loan'**
  String get applyTitle;

  /// No description provided for @applySub.
  ///
  /// In en, this message translates to:
  /// **'Takes about 10 minutes. Speak or type, in Hindi or English.'**
  String get applySub;

  /// No description provided for @applyButton.
  ///
  /// In en, this message translates to:
  /// **'Start application'**
  String get applyButton;

  /// No description provided for @applyAgain.
  ///
  /// In en, this message translates to:
  /// **'Start a new application'**
  String get applyAgain;

  /// No description provided for @keepReady.
  ///
  /// In en, this message translates to:
  /// **'Keep these ready'**
  String get keepReady;

  /// No description provided for @readyPan.
  ///
  /// In en, this message translates to:
  /// **'Your PAN card'**
  String get readyPan;

  /// No description provided for @readyAdmission.
  ///
  /// In en, this message translates to:
  /// **'Admission or offer letter'**
  String get readyAdmission;

  /// No description provided for @readyParent.
  ///
  /// In en, this message translates to:
  /// **'A parent for the co-borrower part'**
  String get readyParent;

  /// No description provided for @loanCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Education loan · #{no}'**
  String loanCardTitle(String no);

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Under verification'**
  String get statusSubmitted;

  /// No description provided for @statusNeedsCorrection.
  ///
  /// In en, this message translates to:
  /// **'Needs a fix'**
  String get statusNeedsCorrection;

  /// No description provided for @statusVerified.
  ///
  /// In en, this message translates to:
  /// **'Under approval'**
  String get statusVerified;

  /// No description provided for @statusSanctioned.
  ///
  /// In en, this message translates to:
  /// **'Sanctioned'**
  String get statusSanctioned;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusResubmitted.
  ///
  /// In en, this message translates to:
  /// **'Resubmitted'**
  String get statusResubmitted;

  /// No description provided for @headlineStart.
  ///
  /// In en, this message translates to:
  /// **'Your road to {dest} starts here'**
  String headlineStart(String dest);

  /// No description provided for @headlineOnWay.
  ///
  /// In en, this message translates to:
  /// **'On your way to {dest}'**
  String headlineOnWay(String dest);

  /// No description provided for @headlineHalfway.
  ///
  /// In en, this message translates to:
  /// **'You\'re halfway to {dest}'**
  String headlineHalfway(String dest);

  /// No description provided for @headlineAlmost.
  ///
  /// In en, this message translates to:
  /// **'Almost at {dest}'**
  String headlineAlmost(String dest);

  /// No description provided for @headlineSubmitted.
  ///
  /// In en, this message translates to:
  /// **'We\'re checking your application'**
  String get headlineSubmitted;

  /// No description provided for @headlineNeedsCorrection.
  ///
  /// In en, this message translates to:
  /// **'Our team needs you to fix something'**
  String get headlineNeedsCorrection;

  /// No description provided for @headlineVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified. Waiting for approval'**
  String get headlineVerified;

  /// No description provided for @headlineSanctioned.
  ///
  /// In en, this message translates to:
  /// **'Congratulations, your loan is sanctioned!'**
  String get headlineSanctioned;

  /// No description provided for @headlineRejected.
  ///
  /// In en, this message translates to:
  /// **'Your application was not approved'**
  String get headlineRejected;

  /// No description provided for @rejectedReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String rejectedReason(String reason);

  /// No description provided for @percentComplete.
  ///
  /// In en, this message translates to:
  /// **'{percent}% complete'**
  String percentComplete(int percent);

  /// No description provided for @minutesLeft.
  ///
  /// In en, this message translates to:
  /// **'About {minutes} min left'**
  String minutesLeft(int minutes);

  /// No description provided for @lastActivity.
  ///
  /// In en, this message translates to:
  /// **'Last activity: {text} · {ago}'**
  String lastActivity(String text, String ago);

  /// No description provided for @actContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue application'**
  String get actContinue;

  /// No description provided for @actFixNow.
  ///
  /// In en, this message translates to:
  /// **'Fix now'**
  String get actFixNow;

  /// No description provided for @actView.
  ///
  /// In en, this message translates to:
  /// **'View application'**
  String get actView;

  /// No description provided for @evAppCreated.
  ///
  /// In en, this message translates to:
  /// **'Application started'**
  String get evAppCreated;

  /// No description provided for @evAnswerSaved.
  ///
  /// In en, this message translates to:
  /// **'answer saved in {section}'**
  String evAnswerSaved(String section);

  /// No description provided for @evSectionCompleted.
  ///
  /// In en, this message translates to:
  /// **'completed {section}'**
  String evSectionCompleted(String section);

  /// No description provided for @evSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Application submitted'**
  String get evSubmitted;

  /// No description provided for @evSentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back {sections}'**
  String evSentBack(String sections);

  /// No description provided for @evResubmitted.
  ///
  /// In en, this message translates to:
  /// **'Borrower resubmitted {sections}'**
  String evResubmitted(String sections);

  /// No description provided for @evVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified all sections'**
  String get evVerified;

  /// No description provided for @evSanctioned.
  ///
  /// In en, this message translates to:
  /// **'Loan sanctioned'**
  String get evSanctioned;

  /// No description provided for @evRejected.
  ///
  /// In en, this message translates to:
  /// **'Application rejected'**
  String get evRejected;

  /// No description provided for @evDocUploaded.
  ///
  /// In en, this message translates to:
  /// **'document added'**
  String get evDocUploaded;

  /// No description provided for @evSectionReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed {section}'**
  String evSectionReviewed(String section);

  /// No description provided for @evAnswerVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified an answer in {section}'**
  String evAnswerVerified(String section);

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get justNow;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} min ago'**
  String minutesAgo(int n);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} h ago'**
  String hoursAgo(int n);

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{n} d ago'**
  String daysAgo(int n);

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @mobile.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get mobile;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @answerMode.
  ///
  /// In en, this message translates to:
  /// **'Answer mode'**
  String get answerMode;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageHindi.
  ///
  /// In en, this message translates to:
  /// **'हिन्दी'**
  String get languageHindi;

  /// No description provided for @voiceKey.
  ///
  /// In en, this message translates to:
  /// **'Voice key (Sarvam)'**
  String get voiceKey;

  /// No description provided for @keySet.
  ///
  /// In en, this message translates to:
  /// **'Entered'**
  String get keySet;

  /// No description provided for @keyNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not entered'**
  String get keyNotSet;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Education loan'**
  String get overviewTitle;

  /// No description provided for @overviewSub.
  ///
  /// In en, this message translates to:
  /// **'#{no} · {status}'**
  String overviewSub(String no, String status);

  /// No description provided for @countOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total}'**
  String countOf(int n, int total);

  /// No description provided for @aboutMinutes.
  ///
  /// In en, this message translates to:
  /// **'~{n} min'**
  String aboutMinutes(int n);

  /// No description provided for @unlockTip.
  ///
  /// In en, this message translates to:
  /// **'Sections unlock in order. Your answers save as you go, so you can stop and come back any time.'**
  String get unlockTip;

  /// No description provided for @readOnlyTip.
  ///
  /// In en, this message translates to:
  /// **'Your application is with our team. Answers are read-only unless we ask you to fix something.'**
  String get readOnlyTip;

  /// No description provided for @correctionTip.
  ///
  /// In en, this message translates to:
  /// **'Fix the sections marked Sent back, then resubmit from Review.'**
  String get correctionTip;

  /// No description provided for @sentBack.
  ///
  /// In en, this message translates to:
  /// **'Sent back'**
  String get sentBack;

  /// No description provided for @fixNow.
  ///
  /// In en, this message translates to:
  /// **'Fix now'**
  String get fixNow;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @messageFromTeam.
  ///
  /// In en, this message translates to:
  /// **'Message from our team'**
  String get messageFromTeam;

  /// No description provided for @questionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {n} of {total}'**
  String questionOf(int n, int total);

  /// No description provided for @whyWeAsk.
  ///
  /// In en, this message translates to:
  /// **'Why we ask: {text}'**
  String whyWeAsk(String text);

  /// No description provided for @askParent.
  ///
  /// In en, this message translates to:
  /// **'Ask your parent'**
  String get askParent;

  /// No description provided for @typeHint.
  ///
  /// In en, this message translates to:
  /// **'Or type your answer'**
  String get typeHint;

  /// No description provided for @typeHintPlain.
  ///
  /// In en, this message translates to:
  /// **'Type your answer'**
  String get typeHintPlain;

  /// No description provided for @answeredOf.
  ///
  /// In en, this message translates to:
  /// **'Answered {n} of {total}'**
  String answeredOf(int n, int total);

  /// No description provided for @pickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get pickDate;

  /// No description provided for @pickMonth.
  ///
  /// In en, this message translates to:
  /// **'Pick a month'**
  String get pickMonth;

  /// No description provided for @change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get change;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter amount'**
  String get enterAmount;

  /// No description provided for @enterMobile.
  ///
  /// In en, this message translates to:
  /// **'10-digit mobile number'**
  String get enterMobile;

  /// No description provided for @errTooShort.
  ///
  /// In en, this message translates to:
  /// **'That looks too short'**
  String get errTooShort;

  /// No description provided for @errTooLong.
  ///
  /// In en, this message translates to:
  /// **'That is too long'**
  String get errTooLong;

  /// No description provided for @errBelowMin.
  ///
  /// In en, this message translates to:
  /// **'Minimum is ₹{value}'**
  String errBelowMin(String value);

  /// No description provided for @errAboveMax.
  ///
  /// In en, this message translates to:
  /// **'Maximum is ₹{value}'**
  String errAboveMax(String value);

  /// No description provided for @errInvalidMobile.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get errInvalidMobile;

  /// No description provided for @tapToSpeak.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and speak'**
  String get tapToSpeak;

  /// No description provided for @tapToSpeakSub.
  ///
  /// In en, this message translates to:
  /// **'Any language is fine'**
  String get tapToSpeakSub;

  /// No description provided for @listening.
  ///
  /// In en, this message translates to:
  /// **'Listening… speak in any language'**
  String get listening;

  /// No description provided for @listeningAuto.
  ///
  /// In en, this message translates to:
  /// **'Stops by itself when you pause'**
  String get listeningAuto;

  /// No description provided for @processing.
  ///
  /// In en, this message translates to:
  /// **'Understanding your answer…'**
  String get processing;

  /// No description provided for @processingSub.
  ///
  /// In en, this message translates to:
  /// **'You can go to the next question meanwhile'**
  String get processingSub;

  /// No description provided for @youSaid.
  ///
  /// In en, this message translates to:
  /// **'You said · {language}'**
  String youSaid(String language);

  /// No description provided for @inEnglish.
  ///
  /// In en, this message translates to:
  /// **'In English'**
  String get inEnglish;

  /// No description provided for @inEnglishLetters.
  ///
  /// In en, this message translates to:
  /// **'In English letters'**
  String get inEnglishLetters;

  /// No description provided for @sayAgain.
  ///
  /// In en, this message translates to:
  /// **'Say again'**
  String get sayAgain;

  /// No description provided for @editText.
  ///
  /// In en, this message translates to:
  /// **'Edit text'**
  String get editText;

  /// No description provided for @typeInstead.
  ///
  /// In en, this message translates to:
  /// **'Type instead'**
  String get typeInstead;

  /// No description provided for @failedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t understand that'**
  String get failedTitle;

  /// No description provided for @failedNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t catch that. Tap the mic to try again.'**
  String get failedNoSpeech;

  /// No description provided for @failedNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection to Sarvam. Check your internet and retry.'**
  String get failedNetwork;

  /// No description provided for @failedKey.
  ///
  /// In en, this message translates to:
  /// **'The Sarvam key was rejected. Enter it again.'**
  String get failedKey;

  /// No description provided for @failedBadAudio.
  ///
  /// In en, this message translates to:
  /// **'The recording couldn\'t be read. Please say it again.'**
  String get failedBadAudio;

  /// No description provided for @failedRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Wait a moment and retry.'**
  String get failedRateLimited;

  /// No description provided for @stillProcessing.
  ///
  /// In en, this message translates to:
  /// **'Q{n} · {label} is still processing'**
  String stillProcessing(int n, String label);

  /// No description provided for @failedPending.
  ///
  /// In en, this message translates to:
  /// **'Q{n} · {label} needs another try'**
  String failedPending(int n, String label);

  /// No description provided for @micPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access to answer by voice.'**
  String get micPermission;

  /// No description provided for @micFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t start the microphone.'**
  String get micFailed;

  /// No description provided for @readOnlySection.
  ///
  /// In en, this message translates to:
  /// **'This section is read-only.'**
  String get readOnlySection;

  /// No description provided for @muteGuide.
  ///
  /// In en, this message translates to:
  /// **'Mute guide voice'**
  String get muteGuide;

  /// No description provided for @unmuteGuide.
  ///
  /// In en, this message translates to:
  /// **'Unmute guide voice'**
  String get unmuteGuide;

  /// No description provided for @askAgain.
  ///
  /// In en, this message translates to:
  /// **'Ask again'**
  String get askAgain;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get switchLanguage;

  /// No description provided for @guideHalfway.
  ///
  /// In en, this message translates to:
  /// **'Halfway there. You\'re doing great.'**
  String get guideHalfway;

  /// No description provided for @langHindi.
  ///
  /// In en, this message translates to:
  /// **'Hindi'**
  String get langHindi;

  /// No description provided for @langEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get langEnglish;

  /// No description provided for @langGujarati.
  ///
  /// In en, this message translates to:
  /// **'Gujarati'**
  String get langGujarati;

  /// No description provided for @langMarathi.
  ///
  /// In en, this message translates to:
  /// **'Marathi'**
  String get langMarathi;

  /// No description provided for @langBengali.
  ///
  /// In en, this message translates to:
  /// **'Bengali'**
  String get langBengali;

  /// No description provided for @langTamil.
  ///
  /// In en, this message translates to:
  /// **'Tamil'**
  String get langTamil;

  /// No description provided for @langTelugu.
  ///
  /// In en, this message translates to:
  /// **'Telugu'**
  String get langTelugu;

  /// No description provided for @langKannada.
  ///
  /// In en, this message translates to:
  /// **'Kannada'**
  String get langKannada;

  /// No description provided for @langMalayalam.
  ///
  /// In en, this message translates to:
  /// **'Malayalam'**
  String get langMalayalam;

  /// No description provided for @langPunjabi.
  ///
  /// In en, this message translates to:
  /// **'Punjabi'**
  String get langPunjabi;

  /// No description provided for @langOdia.
  ///
  /// In en, this message translates to:
  /// **'Odia'**
  String get langOdia;

  /// No description provided for @keyTitle.
  ///
  /// In en, this message translates to:
  /// **'Sarvam API key'**
  String get keyTitle;

  /// No description provided for @keyBody.
  ///
  /// In en, this message translates to:
  /// **'Spoken answers are understood by Sarvam. Paste your API key. It stays in memory and is never saved in the app\'s database.'**
  String get keyBody;

  /// No description provided for @keyHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your key'**
  String get keyHint;

  /// No description provided for @keySave.
  ///
  /// In en, this message translates to:
  /// **'Use this key'**
  String get keySave;

  /// No description provided for @keyRemember.
  ///
  /// In en, this message translates to:
  /// **'Remember on this device'**
  String get keyRemember;

  /// No description provided for @keyRememberSub.
  ///
  /// In en, this message translates to:
  /// **'Stored encrypted in the Android Keystore. Off by default.'**
  String get keyRememberSub;

  /// No description provided for @keyTest.
  ///
  /// In en, this message translates to:
  /// **'Test key'**
  String get keyTest;

  /// No description provided for @keyTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing…'**
  String get keyTesting;

  /// No description provided for @keyValid.
  ///
  /// In en, this message translates to:
  /// **'Key works'**
  String get keyValid;

  /// No description provided for @keyInvalid.
  ///
  /// In en, this message translates to:
  /// **'Sarvam rejected this key'**
  String get keyInvalid;

  /// No description provided for @keyNetwork.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach Sarvam'**
  String get keyNetwork;

  /// No description provided for @keyForget.
  ///
  /// In en, this message translates to:
  /// **'Forget key'**
  String get keyForget;

  /// No description provided for @docsAdded.
  ///
  /// In en, this message translates to:
  /// **'{n} of {total} added'**
  String docsAdded(int n, int total);

  /// No description provided for @docAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get docAdded;

  /// No description provided for @docMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get docMissing;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhoto;

  /// No description provided for @chooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery instead'**
  String get chooseGallery;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @continueReview.
  ///
  /// In en, this message translates to:
  /// **'Continue to review'**
  String get continueReview;

  /// No description provided for @fromEarlier.
  ///
  /// In en, this message translates to:
  /// **'From your earlier application'**
  String get fromEarlier;

  /// No description provided for @photoFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t get the photo. Please try again.'**
  String get photoFailed;

  /// No description provided for @reviewSub.
  ///
  /// In en, this message translates to:
  /// **'Check everything once'**
  String get reviewSub;

  /// No description provided for @spokenIn.
  ///
  /// In en, this message translates to:
  /// **'Spoken · {language}'**
  String spokenIn(String language);

  /// No description provided for @answersCount.
  ///
  /// In en, this message translates to:
  /// **'{n} answers'**
  String answersCount(int n);

  /// No description provided for @notAnswered.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get notAnswered;

  /// No description provided for @submitApplication.
  ///
  /// In en, this message translates to:
  /// **'Submit application'**
  String get submitApplication;

  /// No description provided for @readyToSubmit.
  ///
  /// In en, this message translates to:
  /// **'Ready to submit?'**
  String get readyToSubmit;

  /// No description provided for @submitBody.
  ///
  /// In en, this message translates to:
  /// **'Once submitted, you can\'t change answers unless our team asks you to fix something. We\'ll notify you at every step.'**
  String get submitBody;

  /// No description provided for @yesSubmit.
  ///
  /// In en, this message translates to:
  /// **'Yes, submit'**
  String get yesSubmit;

  /// No description provided for @goBackCheck.
  ///
  /// In en, this message translates to:
  /// **'Go back and check'**
  String get goBackCheck;

  /// No description provided for @resubmit.
  ///
  /// In en, this message translates to:
  /// **'Resubmit application'**
  String get resubmit;

  /// No description provided for @submitSuccess.
  ///
  /// In en, this message translates to:
  /// **'Submitted. Saarathi will take it from here and notify you.'**
  String get submitSuccess;

  /// No description provided for @submittedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Submitted · read-only'**
  String get submittedReadOnly;

  /// No description provided for @fixFirst.
  ///
  /// In en, this message translates to:
  /// **'Fix every section that was sent back first.'**
  String get fixFirst;

  /// No description provided for @evaluator.
  ///
  /// In en, this message translates to:
  /// **'Evaluator'**
  String get evaluator;

  /// No description provided for @yourQueue.
  ///
  /// In en, this message translates to:
  /// **'Your queue'**
  String get yourQueue;

  /// No description provided for @tabVerifier.
  ///
  /// In en, this message translates to:
  /// **'Verifier · {n}'**
  String tabVerifier(int n);

  /// No description provided for @tabApprover.
  ///
  /// In en, this message translates to:
  /// **'Approver · {n}'**
  String tabApprover(int n);

  /// No description provided for @waitingVerification.
  ///
  /// In en, this message translates to:
  /// **'Waiting for verification'**
  String get waitingVerification;

  /// No description provided for @waitingApproval.
  ///
  /// In en, this message translates to:
  /// **'Waiting for approval'**
  String get waitingApproval;

  /// No description provided for @queueEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting right now.'**
  String get queueEmpty;

  /// No description provided for @queueFooter.
  ///
  /// In en, this message translates to:
  /// **'Verifiers see applications in Submitted. Approvers see only Verified ones. Mock profiles, no login needed.'**
  String get queueFooter;

  /// No description provided for @spokenAnswers.
  ///
  /// In en, this message translates to:
  /// **'{n} spoken answers'**
  String spokenAnswers(int n);

  /// No description provided for @sectionsChanged.
  ///
  /// In en, this message translates to:
  /// **'{n} section changed'**
  String sectionsChanged(int n);

  /// No description provided for @submittedAgo.
  ///
  /// In en, this message translates to:
  /// **'Submitted {ago}'**
  String submittedAgo(String ago);

  /// No description provided for @resubmittedAgo.
  ///
  /// In en, this message translates to:
  /// **'Resubmitted {ago}'**
  String resubmittedAgo(String ago);

  /// No description provided for @verifiedAgo.
  ///
  /// In en, this message translates to:
  /// **'Verified {ago}'**
  String verifiedAgo(String ago);

  /// No description provided for @verifierSectionOf.
  ///
  /// In en, this message translates to:
  /// **'Verifier · section {n} of {total}'**
  String verifierSectionOf(int n, int total);

  /// No description provided for @transcriptLabel.
  ///
  /// In en, this message translates to:
  /// **'TRANSCRIPT'**
  String get transcriptLabel;

  /// No description provided for @translationLabel.
  ///
  /// In en, this message translates to:
  /// **'TRANSLATION'**
  String get translationLabel;

  /// No description provided for @transliterationLabel.
  ///
  /// In en, this message translates to:
  /// **'IN ENGLISH LETTERS'**
  String get transliterationLabel;

  /// No description provided for @verifiedValue.
  ///
  /// In en, this message translates to:
  /// **'Verified value'**
  String get verifiedValue;

  /// No description provided for @verifiedPrefix.
  ///
  /// In en, this message translates to:
  /// **'Verified: {value}'**
  String verifiedPrefix(String value);

  /// No description provided for @messageToBorrower.
  ///
  /// In en, this message translates to:
  /// **'Message to borrower'**
  String get messageToBorrower;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'What needs fixing in this section?'**
  String get messageHint;

  /// No description provided for @sendBack.
  ///
  /// In en, this message translates to:
  /// **'Send back'**
  String get sendBack;

  /// No description provided for @confirmSendBack.
  ///
  /// In en, this message translates to:
  /// **'Send back section'**
  String get confirmSendBack;

  /// No description provided for @approveSection.
  ///
  /// In en, this message translates to:
  /// **'Approve section'**
  String get approveSection;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @changed.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get changed;

  /// No description provided for @finishReview.
  ///
  /// In en, this message translates to:
  /// **'Finish review'**
  String get finishReview;

  /// No description provided for @finishSendBack.
  ///
  /// In en, this message translates to:
  /// **'Return to borrower'**
  String get finishSendBack;

  /// No description provided for @finishVerify.
  ///
  /// In en, this message translates to:
  /// **'Mark as verified'**
  String get finishVerify;

  /// No description provided for @verifyAllFirst.
  ///
  /// In en, this message translates to:
  /// **'Fill a verified value for every spoken answer first.'**
  String get verifyAllFirst;

  /// No description provided for @messageRequired.
  ///
  /// In en, this message translates to:
  /// **'Write a message for the borrower.'**
  String get messageRequired;

  /// No description provided for @noDocument.
  ///
  /// In en, this message translates to:
  /// **'No photo'**
  String get noDocument;

  /// No description provided for @approverReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Approver · read-only'**
  String get approverReadOnly;

  /// No description provided for @loanAsked.
  ///
  /// In en, this message translates to:
  /// **'Loan asked'**
  String get loanAsked;

  /// No description provided for @coIncome.
  ///
  /// In en, this message translates to:
  /// **'Co-borrower income'**
  String get coIncome;

  /// No description provided for @courseLabel.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get courseLabel;

  /// No description provided for @documentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get documentsLabel;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount}/mo'**
  String perMonth(String amount);

  /// No description provided for @saidVsVerified.
  ///
  /// In en, this message translates to:
  /// **'Borrower said vs verified'**
  String get saidVsVerified;

  /// No description provided for @originalCol.
  ///
  /// In en, this message translates to:
  /// **'ORIGINAL'**
  String get originalCol;

  /// No description provided for @verifiedCol.
  ///
  /// In en, this message translates to:
  /// **'VERIFIED'**
  String get verifiedCol;

  /// No description provided for @verifiedBy.
  ///
  /// In en, this message translates to:
  /// **'Verified by Verifier · {time}'**
  String verifiedBy(String time);

  /// No description provided for @activityTitle.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activityTitle;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approveSanction.
  ///
  /// In en, this message translates to:
  /// **'Approve · sanction'**
  String get approveSanction;

  /// No description provided for @rejectReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection'**
  String get rejectReasonTitle;

  /// No description provided for @rejectReasonHint.
  ///
  /// In en, this message translates to:
  /// **'Tell the borrower why'**
  String get rejectReasonHint;

  /// No description provided for @confirmReject.
  ///
  /// In en, this message translates to:
  /// **'Reject application'**
  String get confirmReject;

  /// No description provided for @notifChannelUpdates.
  ///
  /// In en, this message translates to:
  /// **'Application updates'**
  String get notifChannelUpdates;

  /// No description provided for @notifChannelReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get notifChannelReminders;

  /// No description provided for @notifSentBackTitle.
  ///
  /// In en, this message translates to:
  /// **'Please fix your application'**
  String get notifSentBackTitle;

  /// No description provided for @notifSentBackBody.
  ///
  /// In en, this message translates to:
  /// **'Our team sent back a section with a note.'**
  String get notifSentBackBody;

  /// No description provided for @notifVerifiedTitle.
  ///
  /// In en, this message translates to:
  /// **'Application verified'**
  String get notifVerifiedTitle;

  /// No description provided for @notifVerifiedBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s now with our approver.'**
  String get notifVerifiedBody;

  /// No description provided for @notifSanctionedTitle.
  ///
  /// In en, this message translates to:
  /// **'Loan sanctioned!'**
  String get notifSanctionedTitle;

  /// No description provided for @notifSanctionedBody.
  ///
  /// In en, this message translates to:
  /// **'Congratulations, your education loan is sanctioned.'**
  String get notifSanctionedBody;

  /// No description provided for @notifRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Application not approved'**
  String get notifRejectedTitle;

  /// No description provided for @notifRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'Open the app to see the reason.'**
  String get notifRejectedBody;

  /// No description provided for @nudgeTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off'**
  String get nudgeTitle;

  /// No description provided for @nudgeBody.
  ///
  /// In en, this message translates to:
  /// **'Only {n} questions left in {section}'**
  String nudgeBody(int n, String section);

  /// No description provided for @nudgeBodySection.
  ///
  /// In en, this message translates to:
  /// **'Your application is waiting at {section}'**
  String nudgeBodySection(String section);

  /// No description provided for @orSayIt.
  ///
  /// In en, this message translates to:
  /// **'Or say it instead'**
  String get orSayIt;

  /// No description provided for @spokenVerifyNote.
  ///
  /// In en, this message translates to:
  /// **'Our team will confirm this from what you said, or choose it below yourself.'**
  String get spokenVerifyNote;

  /// No description provided for @verifyInvalid.
  ///
  /// In en, this message translates to:
  /// **'One verified value isn\'t valid. Check the amounts and dates.'**
  String get verifyInvalid;

  /// No description provided for @verifyPick.
  ///
  /// In en, this message translates to:
  /// **'Pick the value the borrower said'**
  String get verifyPick;

  /// No description provided for @editedFromSpoken.
  ///
  /// In en, this message translates to:
  /// **'Edited from what you said: “{text}”'**
  String editedFromSpoken(String text);

  /// No description provided for @myLoans.
  ///
  /// In en, this message translates to:
  /// **'My loans'**
  String get myLoans;

  /// No description provided for @myLoansEmpty.
  ///
  /// In en, this message translates to:
  /// **'No loan applications yet.'**
  String get myLoansEmpty;

  /// No description provided for @typedLabel.
  ///
  /// In en, this message translates to:
  /// **'Typed'**
  String get typedLabel;

  /// No description provided for @selectedLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selectedLabel;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Your guide to an education loan'**
  String get splashTagline;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
