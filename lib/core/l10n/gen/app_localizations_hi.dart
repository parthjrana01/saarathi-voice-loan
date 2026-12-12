// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'सारथी';

  @override
  String get back => 'पीछे';

  @override
  String get next => 'आगे';

  @override
  String get continueLabel => 'जारी रखें';

  @override
  String get edit => 'बदलें';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get done => 'हो गया';

  @override
  String get view => 'देखें';

  @override
  String get required => 'ज़रूरी है';

  @override
  String get somethingWrong => 'कुछ गड़बड़ हो गई। कृपया फिर से कोशिश करें।';

  @override
  String get roleHeadline => 'शिक्षा लोन, आपकी अपनी भाषा में।';

  @override
  String get roleSub =>
      'बोलकर या लिखकर जवाब दें। हिन्दी या अंग्रेज़ी में। लगभग 10 मिनट।';

  @override
  String get continueAs => 'आगे बढ़ें बतौर';

  @override
  String get roleBorrower => 'उधारकर्ता';

  @override
  String get roleBorrowerSub => 'शिक्षा लोन के लिए आवेदन करें';

  @override
  String get roleEvaluator => 'जाँचकर्ता';

  @override
  String get roleEvaluatorSub => 'आवेदनों की जाँच या मंज़ूरी करें';

  @override
  String get demoFooter => 'डेमो बिल्ड · सारा डेटा इसी फ़ोन में रहता है';

  @override
  String get loginTitle => 'अपने मोबाइल से लॉग इन करें';

  @override
  String get loginSub =>
      'हम 6 अंकों का OTP भेजेंगे। नए हैं? इसके बाद हम आपकी प्रोफ़ाइल बनाएँगे।';

  @override
  String get mobileLabel => 'मोबाइल नंबर';

  @override
  String get mobileInvalid =>
      '6, 7, 8 या 9 से शुरू होने वाला 10 अंकों का मोबाइल नंबर डालें';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get enterOtp => 'OTP डालें';

  @override
  String resendIn(String time) {
    return '$time में OTP दोबारा भेजें';
  }

  @override
  String get resendOtp => 'OTP दोबारा भेजें';

  @override
  String get demoOtps => 'डेमो OTP';

  @override
  String get demoOtpSuccess => 'सफल';

  @override
  String get demoOtpFailure => 'असफल (त्रुटि दिखाता है)';

  @override
  String get otpWrong => 'यह OTP सही नहीं है। जाँचकर फिर से डालें।';

  @override
  String get verifyContinue => 'जाँचें और आगे बढ़ें';

  @override
  String get setupStep => 'चरण 1 में से 1 · एक बार की सेटिंग';

  @override
  String get setupTitle => 'अपने बारे में बताइए';

  @override
  String get firstName => 'पहला नाम';

  @override
  String get lastName => 'उपनाम';

  @override
  String get middleNameOptional => 'बीच का नाम (वैकल्पिक)';

  @override
  String get middleNameHint => 'बीच का नाम';

  @override
  String get emailOptional => 'ईमेल (वैकल्पिक)';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get emailInvalid => 'सही ईमेल डालें या इसे खाली छोड़ दें';

  @override
  String get appLanguage => 'ऐप की भाषा';

  @override
  String get selected => 'चुना गया';

  @override
  String get more => 'और';

  @override
  String get comingSoon => 'जल्द आ रहा है';

  @override
  String get howAnswer => 'आप जवाब कैसे देना चाहेंगे?';

  @override
  String get speak => 'बोलकर';

  @override
  String get type => 'लिखकर';

  @override
  String get switchAnyTime => 'आप इसे कभी भी बदल सकते हैं, सवाल के बीच में भी।';

  @override
  String get saveContinue => 'सेव करें और आगे बढ़ें';

  @override
  String get namaste => 'नमस्ते,';

  @override
  String get navHome => 'होम';

  @override
  String get navAccount => 'खाता';

  @override
  String get applyTitle => 'शिक्षा लोन के लिए आवेदन करें';

  @override
  String get applySub =>
      'लगभग 10 मिनट लगते हैं। हिन्दी या अंग्रेज़ी में, बोलकर या लिखकर।';

  @override
  String get applyButton => 'आवेदन शुरू करें';

  @override
  String get applyAgain => 'नया आवेदन शुरू करें';

  @override
  String get keepReady => 'ये तैयार रखें';

  @override
  String get readyPan => 'आपका पैन कार्ड';

  @override
  String get readyAdmission => 'एडमिशन या ऑफ़र लेटर';

  @override
  String get readyParent => 'सह-उधारकर्ता वाले हिस्से के लिए माता या पिता';

  @override
  String loanCardTitle(String no) {
    return 'शिक्षा लोन · #$no';
  }

  @override
  String get statusDraft => 'ड्राफ़्ट';

  @override
  String get statusSubmitted => 'जाँच चल रही है';

  @override
  String get statusNeedsCorrection => 'सुधार ज़रूरी';

  @override
  String get statusVerified => 'मंज़ूरी बाकी';

  @override
  String get statusSanctioned => 'मंज़ूर';

  @override
  String get statusRejected => 'अस्वीकृत';

  @override
  String get statusResubmitted => 'दोबारा जमा';

  @override
  String headlineStart(String dest) {
    return '$dest तक का सफ़र यहीं से शुरू';
  }

  @override
  String headlineOnWay(String dest) {
    return '$dest की ओर बढ़ रहे हैं';
  }

  @override
  String headlineHalfway(String dest) {
    return 'आप $dest के आधे रास्ते पर हैं';
  }

  @override
  String headlineAlmost(String dest) {
    return '$dest बस पहुँचने ही वाले हैं';
  }

  @override
  String get headlineSubmitted => 'हम आपका आवेदन जाँच रहे हैं';

  @override
  String get headlineNeedsCorrection => 'हमारी टीम चाहती है कि आप कुछ सुधारें';

  @override
  String get headlineVerified => 'जाँच पूरी। मंज़ूरी का इंतज़ार';

  @override
  String get headlineSanctioned => 'बधाई हो, आपका लोन मंज़ूर हो गया!';

  @override
  String get headlineRejected => 'आपका आवेदन मंज़ूर नहीं हुआ';

  @override
  String rejectedReason(String reason) {
    return 'कारण: $reason';
  }

  @override
  String percentComplete(int percent) {
    return '$percent% पूरा';
  }

  @override
  String minutesLeft(int minutes) {
    return 'लगभग $minutes मिनट बाकी';
  }

  @override
  String lastActivity(String text, String ago) {
    return 'पिछली गतिविधि: $text · $ago';
  }

  @override
  String get actContinue => 'आवेदन जारी रखें';

  @override
  String get actFixNow => 'अभी सुधारें';

  @override
  String get actView => 'आवेदन देखें';

  @override
  String get evAppCreated => 'आवेदन शुरू हुआ';

  @override
  String evAnswerSaved(String section) {
    return '$section में जवाब सेव हुआ';
  }

  @override
  String evSectionCompleted(String section) {
    return '$section पूरा हुआ';
  }

  @override
  String get evSubmitted => 'आवेदन जमा हुआ';

  @override
  String evSentBack(String sections) {
    return '$sections सुधार के लिए लौटाया गया';
  }

  @override
  String evResubmitted(String sections) {
    return 'उधारकर्ता ने $sections दोबारा जमा किया';
  }

  @override
  String get evVerified => 'सभी हिस्सों की जाँच पूरी';

  @override
  String get evSanctioned => 'लोन मंज़ूर हुआ';

  @override
  String get evRejected => 'आवेदन अस्वीकार हुआ';

  @override
  String get evDocUploaded => 'दस्तावेज़ जोड़ा गया';

  @override
  String evSectionReviewed(String section) {
    return '$section की जाँच हुई';
  }

  @override
  String evAnswerVerified(String section) {
    return '$section में एक जवाब की पुष्टि हुई';
  }

  @override
  String get justNow => 'अभी-अभी';

  @override
  String minutesAgo(int n) {
    return '$n मिनट पहले';
  }

  @override
  String hoursAgo(int n) {
    return '$n घंटे पहले';
  }

  @override
  String daysAgo(int n) {
    return '$n दिन पहले';
  }

  @override
  String get accountTitle => 'खाता';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get nameLabel => 'नाम';

  @override
  String get mobile => 'मोबाइल';

  @override
  String get email => 'ईमेल';

  @override
  String get answerMode => 'जवाब देने का तरीका';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageHindi => 'हिन्दी';

  @override
  String get voiceKey => 'आवाज़ की कुंजी (Sarvam)';

  @override
  String get keySet => 'डाली गई';

  @override
  String get keyNotSet => 'नहीं डाली गई';

  @override
  String get overviewTitle => 'शिक्षा लोन';

  @override
  String overviewSub(String no, String status) {
    return '#$no · $status';
  }

  @override
  String countOf(int n, int total) {
    return '$total में से $n';
  }

  @override
  String aboutMinutes(int n) {
    return '~$n मिनट';
  }

  @override
  String get unlockTip =>
      'हिस्से क्रम से खुलते हैं। आपके जवाब साथ-साथ सेव होते रहते हैं, इसलिए आप कभी भी रुककर बाद में लौट सकते हैं।';

  @override
  String get readOnlyTip =>
      'आपका आवेदन हमारी टीम के पास है। जब तक हम सुधार के लिए न कहें, जवाब सिर्फ़ देखे जा सकते हैं।';

  @override
  String get correctionTip =>
      '\"लौटाया गया\" वाले हिस्से सुधारें, फिर जाँच वाले पेज से दोबारा जमा करें।';

  @override
  String get sentBack => 'लौटाया गया';

  @override
  String get fixNow => 'अभी सुधारें';

  @override
  String get start => 'शुरू करें';

  @override
  String get messageFromTeam => 'हमारी टीम का संदेश';

  @override
  String questionOf(int n, int total) {
    return 'सवाल $total में से $n';
  }

  @override
  String whyWeAsk(String text) {
    return 'हम क्यों पूछते हैं: $text';
  }

  @override
  String get askParent => 'अपने माता या पिता से पूछें';

  @override
  String get typeHint => 'या अपना जवाब लिखें';

  @override
  String get typeHintPlain => 'अपना जवाब लिखें';

  @override
  String answeredOf(int n, int total) {
    return '$total में से $n जवाब दिए';
  }

  @override
  String get pickDate => 'तारीख़ चुनें';

  @override
  String get pickMonth => 'महीना चुनें';

  @override
  String get change => 'बदलें';

  @override
  String get enterAmount => 'रकम डालें';

  @override
  String get enterMobile => '10 अंकों का मोबाइल नंबर';

  @override
  String get errTooShort => 'यह बहुत छोटा लग रहा है';

  @override
  String get errTooLong => 'यह बहुत लंबा है';

  @override
  String errBelowMin(String value) {
    return 'कम से कम ₹$value';
  }

  @override
  String errAboveMax(String value) {
    return 'ज़्यादा से ज़्यादा ₹$value';
  }

  @override
  String get errInvalidMobile => 'सही 10 अंकों का मोबाइल नंबर डालें';

  @override
  String get tapToSpeak => 'माइक दबाएँ और बोलें';

  @override
  String get tapToSpeakSub => 'किसी भी भाषा में बोल सकते हैं';

  @override
  String get listening => 'सुन रहे हैं… किसी भी भाषा में बोलें';

  @override
  String get listeningAuto => 'आपके रुकते ही अपने-आप बंद हो जाएगा';

  @override
  String get processing => 'आपका जवाब समझ रहे हैं…';

  @override
  String get processingSub => 'तब तक आप अगले सवाल पर जा सकते हैं';

  @override
  String youSaid(String language) {
    return 'आपने कहा · $language';
  }

  @override
  String get inEnglish => 'अंग्रेज़ी में';

  @override
  String get inEnglishLetters => 'अंग्रेज़ी अक्षरों में';

  @override
  String get sayAgain => 'फिर से बोलें';

  @override
  String get editText => 'लिखकर बदलें';

  @override
  String get typeInstead => 'लिखकर दें';

  @override
  String get failedTitle => 'समझ नहीं पाए';

  @override
  String get failedNoSpeech => 'आवाज़ सुनाई नहीं दी। माइक दबाकर फिर से बोलें।';

  @override
  String get failedNetwork =>
      'Sarvam से कनेक्शन नहीं हुआ। इंटरनेट जाँचें और फिर कोशिश करें।';

  @override
  String get failedKey => 'Sarvam ने कुंजी नहीं मानी। कुंजी फिर से डालें।';

  @override
  String get failedBadAudio =>
      'रिकॉर्डिंग पढ़ी नहीं जा सकी। कृपया फिर से बोलें।';

  @override
  String get failedRateLimited =>
      'बहुत ज़्यादा अनुरोध। थोड़ा रुककर फिर कोशिश करें।';

  @override
  String stillProcessing(int n, String label) {
    return 'सवाल $n · $label अभी समझा जा रहा है';
  }

  @override
  String failedPending(int n, String label) {
    return 'सवाल $n · $label दोबारा कोशिश माँगता है';
  }

  @override
  String get micPermission =>
      'आवाज़ से जवाब देने के लिए माइक्रोफ़ोन की अनुमति दें।';

  @override
  String get micFailed => 'माइक्रोफ़ोन चालू नहीं हो सका।';

  @override
  String get readOnlySection => 'यह हिस्सा सिर्फ़ देखा जा सकता है।';

  @override
  String get muteGuide => 'गाइड की आवाज़ बंद करें';

  @override
  String get unmuteGuide => 'गाइड की आवाज़ चालू करें';

  @override
  String get askAgain => 'फिर से पूछें';

  @override
  String get switchLanguage => 'भाषा बदलें';

  @override
  String get guideHalfway => 'आधा रास्ता पूरा। आप बढ़िया कर रहे हैं।';

  @override
  String get langHindi => 'हिन्दी';

  @override
  String get langEnglish => 'अंग्रेज़ी';

  @override
  String get langGujarati => 'गुजराती';

  @override
  String get langMarathi => 'मराठी';

  @override
  String get langBengali => 'बांग्ला';

  @override
  String get langTamil => 'तमिल';

  @override
  String get langTelugu => 'तेलुगु';

  @override
  String get langKannada => 'कन्नड़';

  @override
  String get langMalayalam => 'मलयालम';

  @override
  String get langPunjabi => 'पंजाबी';

  @override
  String get langOdia => 'ओड़िया';

  @override
  String get keyTitle => 'Sarvam API कुंजी';

  @override
  String get keyBody =>
      'बोले गए जवाब Sarvam समझता है। अपनी API कुंजी यहाँ डालें। यह सिर्फ़ मेमोरी में रहती है, ऐप के डेटाबेस में कभी सेव नहीं होती।';

  @override
  String get keyHint => 'अपनी कुंजी डालें';

  @override
  String get keySave => 'यह कुंजी इस्तेमाल करें';

  @override
  String get keyRemember => 'इस फ़ोन पर याद रखें';

  @override
  String get keyRememberSub =>
      'Android Keystore में सुरक्षित रूप से रखी जाती है। शुरू में बंद।';

  @override
  String get keyTest => 'कुंजी जाँचें';

  @override
  String get keyTesting => 'जाँच हो रही है…';

  @override
  String get keyValid => 'कुंजी काम कर रही है';

  @override
  String get keyInvalid => 'Sarvam ने यह कुंजी नहीं मानी';

  @override
  String get keyNetwork => 'Sarvam तक नहीं पहुँच सके';

  @override
  String get keyForget => 'कुंजी भूल जाएँ';

  @override
  String docsAdded(int n, int total) {
    return '$total में से $n जोड़े गए';
  }

  @override
  String get docAdded => 'जोड़ा गया';

  @override
  String get docMissing => 'बाकी';

  @override
  String get takePhoto => 'फ़ोटो लें';

  @override
  String get chooseGallery => 'इसके बजाय गैलरी से चुनें';

  @override
  String get retake => 'फिर से लें';

  @override
  String get camera => 'कैमरा';

  @override
  String get gallery => 'गैलरी';

  @override
  String get continueReview => 'जाँच के लिए आगे बढ़ें';

  @override
  String get fromEarlier => 'आपके पिछले आवेदन से';

  @override
  String get photoFailed => 'फ़ोटो नहीं मिल सकी। कृपया फिर से कोशिश करें।';

  @override
  String get reviewSub => 'एक बार सब कुछ जाँच लें';

  @override
  String spokenIn(String language) {
    return 'बोला गया · $language';
  }

  @override
  String answersCount(int n) {
    return '$n जवाब';
  }

  @override
  String get notAnswered => 'जवाब नहीं दिया';

  @override
  String get submitApplication => 'आवेदन जमा करें';

  @override
  String get readyToSubmit => 'जमा करने के लिए तैयार?';

  @override
  String get submitBody =>
      'जमा करने के बाद आप जवाब नहीं बदल सकते, जब तक हमारी टीम कुछ सुधारने को न कहे। हर कदम पर हम आपको सूचना देंगे।';

  @override
  String get yesSubmit => 'हाँ, जमा करें';

  @override
  String get goBackCheck => 'वापस जाकर जाँचें';

  @override
  String get resubmit => 'आवेदन दोबारा जमा करें';

  @override
  String get submitSuccess =>
      'जमा हो गया। अब सारथी इसे आगे ले जाएगा और आपको सूचना देगा।';

  @override
  String get submittedReadOnly => 'जमा हो चुका · सिर्फ़ देखने के लिए';

  @override
  String get fixFirst => 'पहले लौटाए गए सभी हिस्से सुधारें।';

  @override
  String get evaluator => 'जाँचकर्ता';

  @override
  String get yourQueue => 'आपकी सूची';

  @override
  String tabVerifier(int n) {
    return 'सत्यापक · $n';
  }

  @override
  String tabApprover(int n) {
    return 'मंज़ूरकर्ता · $n';
  }

  @override
  String get waitingVerification => 'जाँच का इंतज़ार';

  @override
  String get waitingApproval => 'मंज़ूरी का इंतज़ार';

  @override
  String get queueEmpty => 'अभी कुछ भी बाकी नहीं है।';

  @override
  String get queueFooter =>
      'सत्यापक \"जमा\" वाले आवेदन देखते हैं। मंज़ूरकर्ता सिर्फ़ जाँचे गए आवेदन देखते हैं। डेमो प्रोफ़ाइल, लॉग इन की ज़रूरत नहीं।';

  @override
  String spokenAnswers(int n) {
    return '$n बोले गए जवाब';
  }

  @override
  String sectionsChanged(int n) {
    return '$n हिस्से बदले';
  }

  @override
  String submittedAgo(String ago) {
    return 'जमा हुआ $ago';
  }

  @override
  String resubmittedAgo(String ago) {
    return 'दोबारा जमा हुआ $ago';
  }

  @override
  String verifiedAgo(String ago) {
    return 'जाँच हुई $ago';
  }

  @override
  String verifierSectionOf(int n, int total) {
    return 'सत्यापक · हिस्सा $total में से $n';
  }

  @override
  String get transcriptLabel => 'जो बोला गया';

  @override
  String get translationLabel => 'अनुवाद';

  @override
  String get transliterationLabel => 'अंग्रेज़ी अक्षरों में';

  @override
  String get verifiedValue => 'पुष्टि की गई जानकारी';

  @override
  String verifiedPrefix(String value) {
    return 'पुष्टि: $value';
  }

  @override
  String get messageToBorrower => 'उधारकर्ता के लिए संदेश';

  @override
  String get messageHint => 'इस हिस्से में क्या सुधारना है?';

  @override
  String get sendBack => 'वापस भेजें';

  @override
  String get confirmSendBack => 'हिस्सा वापस भेजें';

  @override
  String get approveSection => 'हिस्सा मंज़ूर करें';

  @override
  String get approved => 'मंज़ूर';

  @override
  String get changed => 'बदला गया';

  @override
  String get finishReview => 'जाँच पूरी करें';

  @override
  String get finishSendBack => 'उधारकर्ता को लौटाएँ';

  @override
  String get finishVerify => 'जाँचा हुआ मानें';

  @override
  String get verifyAllFirst =>
      'पहले हर बोले गए जवाब की पुष्टि की गई जानकारी भरें।';

  @override
  String get messageRequired => 'उधारकर्ता के लिए संदेश लिखें।';

  @override
  String get noDocument => 'फ़ोटो नहीं';

  @override
  String get approverReadOnly => 'मंज़ूरकर्ता · सिर्फ़ देखने के लिए';

  @override
  String get loanAsked => 'माँगा गया लोन';

  @override
  String get coIncome => 'सह-उधारकर्ता की आय';

  @override
  String get courseLabel => 'कोर्स';

  @override
  String get documentsLabel => 'दस्तावेज़';

  @override
  String perMonth(String amount) {
    return '$amount/महीना';
  }

  @override
  String get saidVsVerified => 'उधारकर्ता ने कहा बनाम पुष्टि';

  @override
  String get originalCol => 'मूल';

  @override
  String get verifiedCol => 'पुष्टि';

  @override
  String verifiedBy(String time) {
    return 'सत्यापक द्वारा पुष्टि · $time';
  }

  @override
  String get activityTitle => 'गतिविधि';

  @override
  String get reject => 'अस्वीकार करें';

  @override
  String get approveSanction => 'मंज़ूर करें · लोन दें';

  @override
  String get rejectReasonTitle => 'अस्वीकार करने का कारण';

  @override
  String get rejectReasonHint => 'उधारकर्ता को कारण बताएँ';

  @override
  String get confirmReject => 'आवेदन अस्वीकार करें';

  @override
  String get notifChannelUpdates => 'आवेदन की जानकारी';

  @override
  String get notifChannelReminders => 'याद दिलाना';

  @override
  String get notifSentBackTitle => 'कृपया अपना आवेदन सुधारें';

  @override
  String get notifSentBackBody =>
      'हमारी टीम ने एक हिस्सा संदेश के साथ लौटाया है।';

  @override
  String get notifVerifiedTitle => 'आवेदन की जाँच पूरी';

  @override
  String get notifVerifiedBody => 'अब यह मंज़ूरी के लिए गया है।';

  @override
  String get notifSanctionedTitle => 'लोन मंज़ूर!';

  @override
  String get notifSanctionedBody =>
      'बधाई हो, आपका शिक्षा लोन मंज़ूर हो गया है।';

  @override
  String get notifRejectedTitle => 'आवेदन मंज़ूर नहीं हुआ';

  @override
  String get notifRejectedBody => 'कारण देखने के लिए ऐप खोलें।';

  @override
  String get nudgeTitle => 'जहाँ छोड़ा था, वहीं से शुरू करें';

  @override
  String nudgeBody(int n, String section) {
    return '$section में बस $n सवाल बाकी हैं';
  }

  @override
  String nudgeBodySection(String section) {
    return 'आपका आवेदन $section पर आपका इंतज़ार कर रहा है';
  }

  @override
  String get orSayIt => 'या बोलकर बताएँ';

  @override
  String get spokenVerifyNote =>
      'आपने जो कहा, उससे हमारी टीम इसे पक्का करेगी — या नीचे खुद चुन लें।';

  @override
  String get verifyInvalid =>
      'एक पक्की की गई जानकारी सही नहीं है। रकम और तारीख़ें जाँचें।';

  @override
  String get verifyPick => 'उधारकर्ता ने जो कहा, वह चुनें';

  @override
  String editedFromSpoken(String text) {
    return 'आपके बोले गए जवाब से बदला गया: “$text”';
  }

  @override
  String get myLoans => 'मेरे लोन';

  @override
  String get myLoansEmpty => 'अभी तक कोई लोन आवेदन नहीं है।';

  @override
  String get typedLabel => 'टाइप किया';

  @override
  String get selectedLabel => 'चुना गया';

  @override
  String get splashTagline => 'शिक्षा ऋण की राह में आपका साथी';
}
