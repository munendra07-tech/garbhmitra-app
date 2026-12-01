// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'GarbhMitra';

  @override
  String get homeMotto =>
      'जो आपके पास है, उसका इस्तेमाल करें। जो कर सकती हैं, वह करें। सुरक्षित रहें।';

  @override
  String get homeDemoNotice =>
      'डेमो संस्करण। यहाँ की जानकारी सिर्फ़ नमूना है और डॉक्टरी सलाह नहीं है। हमेशा अपने डॉक्टर के निर्देश मानें।';

  @override
  String get homeTileTimeline => 'हफ़्ते-दर-हफ़्ते गर्भावस्था';

  @override
  String get homeTileAppointments => 'अपॉइंटमेंट';

  @override
  String get homeTileFood => 'खाना';

  @override
  String get homeTileMedication => 'दवाइयों की सूची';

  @override
  String get homeTileLearn => 'जानकारी';

  @override
  String get homeTileWarnings => 'खतरे के संकेत';

  @override
  String get homeTileMyData => 'मेरी जानकारी';

  @override
  String get homeTileAbout => 'ऐप के बारे में और गोपनीयता';

  @override
  String get homeGreetingMorning => 'सुप्रभात';

  @override
  String get homeGreetingAfternoon => 'नमस्ते';

  @override
  String get homeGreetingEvening => 'शुभ संध्या';

  @override
  String get homeHeroImageLabel => 'बगीचे की बेंच पर आराम करती गर्भवती महिला';

  @override
  String get homeWellbeingHeading => 'रोज़ की सेहत';

  @override
  String get wellWaterTitle => 'पानी';

  @override
  String get wellWaterBody => 'थोड़ा पानी पीने के लिए एक हल्का रिमाइंडर लगाएँ।';

  @override
  String get wellWaterImageLabel => 'गिलास से पानी पीती गर्भवती महिला';

  @override
  String get wellRestTitle => 'आराम और छोटा ब्रेक';

  @override
  String get wellRestBody => 'थोड़ा ब्रेक लेने के लिए रिमाइंडर लगाएँ।';

  @override
  String get wellRestImageLabel => 'सोफ़े पर आराम करती गर्भवती महिला';

  @override
  String get wellWalkTitle => 'हल्की चहल-क़दमी';

  @override
  String get wellWalkBody =>
      'सक्रिय रहने के बारे में पढ़ें। ड्राफ़्ट, अभी डॉक्टर ने नहीं देखा।';

  @override
  String get wellWalkImageLabel => 'बगीचे में धीरे-धीरे चलती गर्भवती महिला';

  @override
  String get homeJourneyHeading => 'आपका सफ़र';

  @override
  String get journeyBody =>
      'बढ़ता हुआ पौधा दिखाता है कि आपकी गर्भावस्था कितनी आगे बढ़ी है। यह सिर्फ़ एक प्यारी तस्वीर है, आपके बच्चे का माप नहीं।';

  @override
  String get journeySeedImageLabel => 'मिट्टी में अंकुरित होता बीज';

  @override
  String get journeySproutImageLabel => 'बढ़ता हुआ छोटा हरा पौधा';

  @override
  String get journeyBloomImageLabel => 'गुलाबी फूल वाला पौधा';

  @override
  String get careAppointmentsImageLabel => 'दिल के निशान वाला मेज़ कैलेंडर';

  @override
  String get careQuestionsImageLabel =>
      'किताब के ऊपर सवाल के निशान वाले बातचीत के बुलबुले';

  @override
  String get homeKitchenHeading => 'भारतीय रसोई';

  @override
  String get homeKitchenHint =>
      'किसी व्यंजन पर टैप करें, घर में मौजूद खाने पर टिक लगाएँ और आसान भोजन के सुझाव देखें।';

  @override
  String get kitchenDalChawal => 'दाल चावल';

  @override
  String get kitchenDalChawalImageLabel => 'चावल की प्लेट और दाल की कटोरी';

  @override
  String get kitchenRotiSabzi => 'रोटी सब्ज़ी';

  @override
  String get kitchenRotiSabziImageLabel => 'रोटियाँ और सब्ज़ी की कटोरी';

  @override
  String get kitchenMillets => 'मोटा अनाज';

  @override
  String get kitchenMilletsImageLabel => 'सब्ज़ियों के साथ पका मोटा अनाज';

  @override
  String get kitchenFruitCurd => 'फल और दही';

  @override
  String get kitchenFruitCurdImageLabel => 'दही की कटोरी, सेब और केले';

  @override
  String get moreLearnImageLabel => 'बगीचे में झूले पर पढ़ती गर्भवती महिला';

  @override
  String get moreMyDataImageLabel => 'अपना फ़ोन देखती गर्भवती महिला';

  @override
  String get moreAboutImageLabel => 'परिवार के साथ चाय पीती गर्भवती महिला';

  @override
  String get homeAddDateTitle => 'अपनी गर्भावस्था की तारीख़ डालें';

  @override
  String get homeAddDateBody => 'अपना हफ़्ता और अनुमानित प्रसव तारीख़ देखें।';

  @override
  String get homeDateCheck =>
      'कृपया अपनी सेव की गई गर्भावस्था की तारीख़ जाँच लें।';

  @override
  String homeWeekTitle(int week) {
    return 'हफ़्ता $week';
  }

  @override
  String homeWeekDetail(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks हफ़्ते',
      one: '1 हफ़्ता',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days दिन',
      one: '1 दिन',
    );
    return '$_temp0 और $_temp1';
  }

  @override
  String homeDueAround(String date) {
    return 'प्रसव लगभग $date';
  }

  @override
  String get homeEstimateOnly =>
      'यह सिर्फ़ अनुमान है। अपने डॉक्टर की बताई तारीख़ मानें।';

  @override
  String get homeTodayHeading => 'आगे क्या है';

  @override
  String get homeNextCheckup => 'अगली जाँच';

  @override
  String get homeNoCheckup => 'अभी कुछ नहीं जोड़ा';

  @override
  String get homeNextReminder => 'अगला रिमाइंडर';

  @override
  String get homeNoReminder => 'कोई चालू नहीं';

  @override
  String homeWhenToday(String time) {
    return 'आज, $time';
  }

  @override
  String homeWhenTomorrow(String time) {
    return 'कल, $time';
  }

  @override
  String get homeCareHeading => 'आपकी देखभाल';

  @override
  String get homeMoreHeading => 'जानकारी और बहुत कुछ';

  @override
  String homeWarningsHint(String number) {
    return 'जानें कि मदद कब लेनी है। आपातकाल: $number';
  }

  @override
  String get homeTilePersonal => 'रोज़ के रिमाइंडर';

  @override
  String get homeTileQuestions => 'डॉक्टर से पूछने के सवाल';

  @override
  String get questionsNotice =>
      'जैसे-जैसे सवाल याद आएँ, लिख लें और यह सूची अगली जाँच पर ले जाएँ। यह ऐप डॉक्टरी सवालों के जवाब नहीं देता।';

  @override
  String get questionsNone =>
      'अभी कोई सवाल नहीं। सवाल लिखने के लिए \"सवाल जोड़ें\" दबाएँ।';

  @override
  String get questionsAdd => 'सवाल जोड़ें';

  @override
  String get questionsAddTitle => 'आपका सवाल';

  @override
  String get questionsHint => 'जैसे: क्या यह कमर दर्द सामान्य है?';

  @override
  String questionsToAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'पूछने के लिए $count सवाल',
      one: 'पूछने के लिए 1 सवाल',
      zero: 'पूछने को कुछ नहीं बचा',
    );
    return '$_temp0';
  }

  @override
  String get questionsAsked => 'पूछ लिया';

  @override
  String get questionsClearAsked => 'पूछे हुए हटाएँ';

  @override
  String get questionsSaveFailed => 'सेव नहीं हो सका। आपके सवाल नहीं बदले।';

  @override
  String get questionsUnreadableLocked =>
      'कुछ सेव किए सवाल पढ़े नहीं जा सके। उन्हें सुरक्षित रखने के लिए बदलाव बंद कर दिए गए हैं।';

  @override
  String get questionsClearUnreadableBody =>
      'कुछ सेव किए सवाल पढ़े नहीं जा सके। साफ़ करने से इस फ़ोन से सभी सवाल हट जाएँगे। इसे वापस नहीं किया जा सकता।';

  @override
  String myDataQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सवाल',
      one: '1 सवाल',
      zero: 'कोई सवाल नहीं',
    );
    return '$_temp0';
  }

  @override
  String get personalNotice =>
      'रिमाइंडर जो आप अपने लिए लगाती हैं, जैसे पानी पीना या थोड़ा ब्रेक लेना। अगर डॉक्टर ने पानी या काम कम करने को कहा है, तो डॉक्टर की सलाह मानें। रिमाइंडर देर से आ सकते हैं या छूट सकते हैं, इसलिए सिर्फ़ इन पर भरोसा न करें।';

  @override
  String get personalNone =>
      'अभी कोई रोज़ का रिमाइंडर नहीं। जोड़ने के लिए \"रिमाइंडर जोड़ें\" दबाएँ।';

  @override
  String get personalAdd => 'रिमाइंडर जोड़ें';

  @override
  String get personalChooseKind => 'किस बात की याद दिलाए?';

  @override
  String get personalKindWater => 'पानी पिएँ';

  @override
  String get personalKindBreak => 'थोड़ा ब्रेक लें';

  @override
  String get personalKindWalk => 'थोड़ी सैर';

  @override
  String get personalKindCustom => 'कुछ और (अपने शब्दों में)';

  @override
  String get personalCustomTitle => 'आपका रिमाइंडर';

  @override
  String get personalCustomHint => 'जैसे: पैर सीधे करने हैं';

  @override
  String get personalNotificationTitle => 'GarbhMitra रिमाइंडर';

  @override
  String get personalBodyWater => 'आपका लगाया रिमाइंडर: थोड़ा पानी पिएँ।';

  @override
  String get personalBodyBreak => 'आपका लगाया रिमाइंडर: थोड़ा ब्रेक लें।';

  @override
  String get personalBodyWalk => 'आपका लगाया रिमाइंडर: थोड़ी सैर।';

  @override
  String personalBodyCustom(String label) {
    return 'आपका लगाया रिमाइंडर: $label';
  }

  @override
  String get personalSaveFailed => 'सेव नहीं हो सका। आपके रिमाइंडर नहीं बदले।';

  @override
  String get personalSetFailed =>
      'यह रिमाइंडर नहीं लग सका। कुछ भी सेव नहीं हुआ।';

  @override
  String get personalUnreadableLocked =>
      'कुछ सेव किए रिमाइंडर पढ़े नहीं जा सके। उन्हें सुरक्षित रखने के लिए बदलाव बंद कर दिए गए हैं।';

  @override
  String get personalClearUnreadableBody =>
      'कुछ सेव किए रोज़ के रिमाइंडर पढ़े नहीं जा सके। साफ़ करने से इस फ़ोन से सभी रोज़ के रिमाइंडर हट जाएँगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get myDataPersonalReminders => 'रोज़ के रिमाइंडर';

  @override
  String get aboutTitle => 'ऐप के बारे में और गोपनीयता';

  @override
  String get aboutWhatHeading => 'GarbhMitra क्या है';

  @override
  String get aboutWhatBody =>
      'GarbhMitra आपकी गर्भावस्था की तारीख़ें, अपॉइंटमेंट, डॉक्टर की दी हुई दवाइयाँ और घर में मौजूद खाना याद रखने में मदद करता है। यह सामान्य जानकारी भी दिखाता है।';

  @override
  String get aboutNotHeading => 'यह क्या नहीं है';

  @override
  String get aboutNotBody =>
      'यह डॉक्टर नहीं है और आपकी जाँच की जगह नहीं ले सकता। यह बीमारी नहीं पहचानता, दवा नहीं लिखता और इलाज नहीं बदलता। हमेशा अपने डॉक्टर, नर्स या ASHA कार्यकर्ता की बात मानें।';

  @override
  String get aboutSavedHeading => 'क्या सेव होता है, और कहाँ';

  @override
  String get aboutSavedBody =>
      'सिर्फ़ वही जो आप लिखती या टिक करती हैं: गर्भावस्था की तारीख़, खाने के टिक, दवाइयाँ, रिमाइंडर, अपॉइंटमेंट और सवाल। यह सिर्फ़ इसी फ़ोन में सेव होता है। GarbhMitra में कोई अकाउंट नहीं है और यह आपकी जानकारी कहीं नहीं भेजता। अगर आप \'कॉपी सेव करें\' (मेरी जानकारी में) इस्तेमाल करती हैं, तो फ़ाइल सिर्फ़ वहीं जाती है जहाँ आप उसे सेव करती हैं। जो भी यह फ़ोन खोल सकता है, वह आपकी जानकारी देख सकता है।';

  @override
  String get aboutDeleteHeading => 'इसे कैसे मिटाएँ';

  @override
  String get aboutDeleteBody =>
      'जो कुछ सेव है उसे देखने और सब मिटाने के लिए \'मेरी जानकारी\' खोलें। ऐप अनइंस्टॉल करने से भी यह हट जाता है।';

  @override
  String get aboutOpenMyData => 'मेरी जानकारी खोलें';

  @override
  String aboutEmergency(String number) {
    return 'आपातकाल में इस ऐप का इंतज़ार न करें। $number पर कॉल करें या नज़दीकी अस्पताल जाएँ।';
  }

  @override
  String get aboutDraftStatus =>
      'डेमो संस्करण। इस ऐप की ज़्यादातर जानकारी ड्राफ़्ट है और अभी डॉक्टर ने नहीं देखी है।';

  @override
  String get commonCancel => 'रद्द करें';

  @override
  String get commonSave => 'सेव करें';

  @override
  String get commonDelete => 'मिटाएँ';

  @override
  String get commonAdd => 'जोड़ें';

  @override
  String get commonClear => 'साफ़ करें';

  @override
  String get commonChooseDate => 'तारीख़ चुनें';

  @override
  String get commonChooseTime => 'समय चुनें';

  @override
  String get commonClearUnreadableTitle => 'ख़राब जानकारी हटाएँ?';

  @override
  String get commonClearUnreadableButton => 'ख़राब जानकारी हटाएँ';

  @override
  String get commonClearFailed => 'जानकारी साफ़ नहीं हो सकी।';

  @override
  String get commonEdit => 'बदलें';

  @override
  String get commonDraftNotReviewed => 'ड्राफ़्ट: अभी डॉक्टर ने नहीं देखा';

  @override
  String commonSource(String source) {
    return 'स्रोत: $source';
  }

  @override
  String commonReviewedBy(String name, String date) {
    return '$name ने $date को जाँचा';
  }

  @override
  String get timelineDateQuestion => 'आपके पास कौन-सी तारीख़ है?';

  @override
  String get timelineKindLmp => 'आख़िरी माहवारी की तारीख़';

  @override
  String get timelineKindDue => 'प्रसव की तारीख़ (स्कैन से)';

  @override
  String get timelineUnreadable =>
      'आपकी सेव की गई तारीख़ पढ़ी नहीं जा सकी। कृपया फिर से चुनें।';

  @override
  String timelineDateChosen(String date) {
    return 'चुनी गई तारीख़: $date';
  }

  @override
  String get timelineSavedOnPhone => 'आपकी तारीख़ सिर्फ़ इसी फ़ोन में सेव है।';

  @override
  String get timelineRemoveButton => 'सेव की गई तारीख़ हटाएँ';

  @override
  String get timelineRemoveTitle => 'सेव की गई तारीख़ हटाएँ?';

  @override
  String get timelineRemoveBody =>
      'इससे आपकी गर्भावस्था की तारीख़ इस फ़ोन से हट जाएगी। आप इसे कभी भी फिर से डाल सकती हैं।';

  @override
  String get timelineRemoveAction => 'हटाएँ';

  @override
  String get timelineRemoveFailed => 'तारीख़ हट नहीं सकी।';

  @override
  String get timelineSaveFailed => 'इस फ़ोन में तारीख़ सेव नहीं हो सकी।';

  @override
  String get timelineEstimateNotice =>
      'यह सिर्फ़ अनुमान है। अगर डॉक्टर ने कोई और तारीख़ बताई है, जैसे स्कैन से, तो डॉक्टर की तारीख़ मानें। डेमो संस्करण, डॉक्टरी सलाह नहीं।';

  @override
  String get timelineFutureDate =>
      'यह तारीख़ अभी आई नहीं है। कृपया तारीख़ जाँचें, या डॉक्टर से पक्का कर लें।';

  @override
  String get timelineTooLongAgo =>
      'यह तारीख़ ठीक से गिनने के लिए बहुत पुरानी लगती है। कृपया डॉक्टर से जाँच लें।';

  @override
  String timelineProgress(int weeks, int days, String dueDate) {
    return 'आप लगभग $weeks हफ़्ते और $days दिन की गर्भवती हैं।\nअनुमानित प्रसव तारीख़: $dueDate';
  }

  @override
  String get timelineWeekNotAvailable =>
      'इस हफ़्ते की जानकारी अभी उपलब्ध नहीं है।';

  @override
  String get learnDraftNotice =>
      'ड्राफ़्ट: इन विषयों को अभी डॉक्टर ने नहीं देखा है। कुछ अभी सिर्फ़ नमूने हैं।';

  @override
  String get learnGeneralInfo =>
      'यह सिर्फ़ सामान्य जानकारी है। हमेशा अपने डॉक्टर की सलाह मानें।';

  @override
  String learnPointSources(String numbers) {
    return 'स्रोत: $numbers';
  }

  @override
  String get learnSourcesHeading => 'यह जानकारी कहाँ से है';

  @override
  String learnSourceLine(int number, String name, String date) {
    return '$number. $name ($date को देखा)';
  }

  @override
  String get learnReworded =>
      'ऊपर के स्रोतों से GarbhMitra ने अपने शब्दों में लिखा है। उन्होंने इसे मंज़ूरी नहीं दी है।';

  @override
  String get readAloudStart => 'पढ़कर सुनाएँ';

  @override
  String get readAloudStop => 'पढ़ना बंद करें';

  @override
  String get readAloudUnavailable =>
      'इस फ़ोन पर पढ़कर सुनाना उपलब्ध नहीं है। आप फ़ोन की सेटिंग्स में टेक्स्ट-टू-स्पीच के अंदर आवाज़ जोड़ सकती हैं।';

  @override
  String get learnOglAttribution =>
      'इसमें Open Government Licence v3.0 के तहत लाइसेंस प्राप्त सरकारी जानकारी है।';

  @override
  String get warnGetHelp => 'अभी मदद लें';

  @override
  String warnEmergencyNumber(String number) {
    return 'आपातकालीन नंबर: $number (अपने नज़दीकी अस्पताल और एम्बुलेंस के नंबर भी सेव कर लें)';
  }

  @override
  String get warnCannotDetect =>
      'यह ऐप आपातकाल नहीं पहचान सकता। ऐप का इंतज़ार न करें। अपने मन की बात पर भरोसा करें और मदद लें।';

  @override
  String get medReminderTitle => 'दवा रिमाइंडर';

  @override
  String medReminderBody(String name) {
    return 'अपनी दवाइयों की सूची देखने का समय: $name। अपने पर्चे के अनुसार ही करें।';
  }

  @override
  String get medReminderBodyNoName =>
      'अपनी दवाइयों की सूची देखने का समय। अपने पर्चे के अनुसार ही करें।';

  @override
  String get medSafetyNotice =>
      'यह सूची सिर्फ़ वही याद रखती है जो आपने लिखा। यह सुरक्षा नहीं जाँचती। डॉक्टर से पूछे बिना कोई दवा शुरू, बंद या बदलें नहीं।';

  @override
  String get medRemindersNotice =>
      'रिमाइंडर सिर्फ़ आपके चुने समय दोहराते हैं, खुराक के बारे में कुछ नहीं कहते। ये देर से आ सकते हैं या छूट सकते हैं, जैसे फ़ोन की बैटरी सेटिंग्स की वजह से। सिर्फ़ इन पर भरोसा न करें।';

  @override
  String get medUnreadableLocked =>
      'कुछ सेव की गई जानकारी पढ़ी नहीं जा सकी। ग़लती से कुछ न खोए, इसलिए बदलाव बंद हैं। असली निर्देशों के लिए अपना पर्चा देखें।';

  @override
  String get medClearUnreadableBody =>
      'कुछ सेव की गई जानकारी पढ़ी नहीं जा सकी। साफ़ करने से इस फ़ोन से सभी दवाइयाँ और रिमाइंडर हट जाएँगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get medNone => 'अभी कोई दवा दर्ज नहीं है।';

  @override
  String get medAddMedicine => 'दवा जोड़ें';

  @override
  String get medEditMedicine => 'दवा बदलें';

  @override
  String get medSaveFailed => 'सेव नहीं हो सका। आपकी सूची नहीं बदली।';

  @override
  String get medReminderSaveFailed =>
      'रिमाइंडर सेव नहीं हो सका। कुछ नहीं बदला।';

  @override
  String get medDeleteTitle => 'यह दवा मिटाएँ?';

  @override
  String medDeleteBody(String name) {
    return 'इससे \"$name\" और उसके रिमाइंडर इस फ़ोन से हट जाएँगे। इससे आपका इलाज नहीं बदलता। कोई भी दवा बंद करने से पहले डॉक्टर से पूछें।';
  }

  @override
  String get medReminderDuplicate => 'उस समय का रिमाइंडर पहले से है।';

  @override
  String get medNotificationsOff =>
      'इस ऐप के नोटिफ़िकेशन बंद हैं। रिमाइंडर के लिए फ़ोन की सेटिंग्स में इन्हें चालू करें।';

  @override
  String get medReminderSetFailed =>
      'यह रिमाइंडर नहीं लग सका। कुछ भी सेव नहीं हुआ।';

  @override
  String get medReminderTurnOnFailed => 'यह रिमाइंडर चालू नहीं हो सका।';

  @override
  String get medRemindersHeading => 'आपके लगाए रिमाइंडर';

  @override
  String get medNoReminders => 'अभी कोई रिमाइंडर नहीं।';

  @override
  String get medDeleteReminder => 'रिमाइंडर मिटाएँ';

  @override
  String get medAddReminder => 'रिमाइंडर का समय जोड़ें';

  @override
  String get medAsWritten => 'जैसा लिखा है:';

  @override
  String medReasonLine(String reason) {
    return 'कारण (डॉक्टर ने बताया): $reason';
  }

  @override
  String medPrescribedByLine(String name) {
    return 'लिखने वाले डॉक्टर: $name';
  }

  @override
  String get medNotChecked => 'अभी डॉक्टर से जाँचा हुआ नहीं चिह्नित';

  @override
  String medLastChecked(String date) {
    return 'डॉक्टर से आख़िरी बार जाँचा: $date';
  }

  @override
  String get medSourceShortPrescription => 'पर्चे से लिखा';

  @override
  String get medSourceShortDoctor => 'डॉक्टर ने बताया';

  @override
  String get medSourcePrescription => 'मेरे पर्चे से लिखा';

  @override
  String get medSourceDoctor => 'मेरे डॉक्टर ने बताया';

  @override
  String get medSourceOther => 'अन्य';

  @override
  String get medFormNotice =>
      'पर्चे पर जैसा लिखा है, बिलकुल वैसा ही लिखें। यह ऐप सिर्फ़ उसे याद रखता है। कुछ भी जाँचता या बदलता नहीं।';

  @override
  String get medFieldName => 'दवा का नाम';

  @override
  String get medFieldNameHelp =>
      'सिर्फ़ नाम। खुराक निर्देश वाले बॉक्स में लिखें।';

  @override
  String get medFieldInstructions => 'पर्चे पर जैसे लिखे हैं, वैसे ही निर्देश';

  @override
  String get medFieldReason => 'क्यों दी गई (सिर्फ़ अगर डॉक्टर ने बताया हो)';

  @override
  String get medFieldPrescribedBy => 'लिखने वाले डॉक्टर (वैकल्पिक)';

  @override
  String get medFieldSource => 'यह जानकारी कहाँ से आई?';

  @override
  String get medFieldChecked => 'डॉक्टर से आख़िरी बार जाँचा (वैकल्पिक)';

  @override
  String get medClearDate => 'तारीख़ साफ़ करें';

  @override
  String get medErrorName => 'कृपया दवा का नाम लिखें।';

  @override
  String get medErrorInstructions =>
      'कृपया निर्देश बिलकुल वैसे ही लिखें जैसे पर्चे पर लिखे हैं।';

  @override
  String get apptReminderTitle => 'अपॉइंटमेंट रिमाइंडर';

  @override
  String apptReminderBody(String title, String when) {
    return 'आपका अपॉइंटमेंट है: $title, $when।';
  }

  @override
  String apptReminderBodyNoTitle(String when) {
    return '$when को आपका अपॉइंटमेंट है।';
  }

  @override
  String get apptIntro =>
      'डॉक्टर, नर्स या ASHA कार्यकर्ता के दिए अपॉइंटमेंट लिख लें। यह ऐप तय नहीं करता कि आपको जाँच कब चाहिए।';

  @override
  String get apptUnreadableLocked =>
      'कुछ सेव किए अपॉइंटमेंट पढ़े नहीं जा सके। उन्हें सुरक्षित रखने के लिए बदलाव बंद कर दिए गए हैं।';

  @override
  String get apptClearUnreadableBody =>
      'कुछ सेव किए अपॉइंटमेंट पढ़े नहीं जा सके। साफ़ करने से इस फ़ोन से सभी अपॉइंटमेंट और उनके रिमाइंडर हट जाएँगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get apptUpcoming => 'आने वाले';

  @override
  String get apptNoneUpcoming =>
      'कोई आने वाला अपॉइंटमेंट नहीं। जोड़ने के लिए \"जोड़ें\" दबाएँ।';

  @override
  String get apptPast => 'पिछले';

  @override
  String get apptNoReminder => 'कोई रिमाइंडर नहीं';

  @override
  String get apptListReminderDayBefore => '1 दिन पहले रिमाइंडर';

  @override
  String get apptListReminderHourBefore => '1 घंटा पहले रिमाइंडर';

  @override
  String get apptReminderDayBefore => '1 दिन पहले';

  @override
  String get apptReminderHourBefore => '1 घंटा पहले';

  @override
  String get apptSaveFailed => 'सेव नहीं हो सका। आपके अपॉइंटमेंट नहीं बदले।';

  @override
  String get apptSavedNotificationsOff =>
      'अपॉइंटमेंट सेव हो गया। इस ऐप के नोटिफ़िकेशन बंद हैं, इसलिए रिमाइंडर नहीं लगा।';

  @override
  String get apptSavedReminderFailed =>
      'अपॉइंटमेंट सेव हो गया, पर रिमाइंडर नहीं लग सका।';

  @override
  String get apptDeleteTitle => 'यह अपॉइंटमेंट मिटाएँ?';

  @override
  String apptDeleteBody(String title) {
    return 'इससे \"$title\" और उसका रिमाइंडर इस फ़ोन से हट जाएगा।';
  }

  @override
  String get apptAddTitle => 'अपॉइंटमेंट जोड़ें';

  @override
  String get apptEditTitle => 'अपॉइंटमेंट बदलें';

  @override
  String get apptFieldTitle => 'यह किसलिए है?';

  @override
  String get apptFieldTitleHelp =>
      'जैसे: PHC में जाँच, अल्ट्रासाउंड, खून की जाँच';

  @override
  String get apptFieldPlace => 'जगह (वैकल्पिक)';

  @override
  String get apptFieldNotes => 'नोट या पूछने के सवाल (वैकल्पिक)';

  @override
  String get apptFieldNotesHelp =>
      'सिर्फ़ यहाँ दिखते हैं। नोटिफ़िकेशन में कभी नहीं दिखते।';

  @override
  String get apptReminderHeading => 'रिमाइंडर';

  @override
  String get apptReminderPassed =>
      'इस रिमाइंडर का समय निकल चुका है, इसलिए रिमाइंडर नहीं लगेगा।';

  @override
  String get apptErrorTitle => 'कृपया लिखें कि अपॉइंटमेंट किसलिए है।';

  @override
  String get apptErrorWhen => 'कृपया तारीख़ और समय चुनें।';

  @override
  String get foodTitle => 'खाना';

  @override
  String get foodDietQuestion => 'आपका खाना किस तरह का है?';

  @override
  String get foodDietVegetarian => 'शाकाहारी';

  @override
  String get foodDietEggs => 'शाकाहारी + अंडा';

  @override
  String get foodDietNonVeg => 'मांसाहारी';

  @override
  String get foodDietVegan => 'वीगन (दूध के बिना)';

  @override
  String get foodGroupGreens => 'हरी पत्तेदार सब्ज़ियाँ';

  @override
  String get foodGroupNuts => 'मेवे और बीज';

  @override
  String get foodGroupChicken => 'चिकन';

  @override
  String get foodGroupFish => 'मछली और समुद्री भोजन';

  @override
  String get foodGroupMeat => 'मटन और दूसरा मांस';

  @override
  String foodGroupAtHome(int count) {
    return 'घर में $count';
  }

  @override
  String foodNoteSource(String source) {
    return 'स्रोत: $source';
  }

  @override
  String get foodListSource =>
      'खाने के नाम ICMR-राष्ट्रीय पोषण संस्थान की भारतीय खाद्य संरचना तालिकाओं (2017) से।';

  @override
  String get foodDraftNotice =>
      'ड्राफ़्ट: सिर्फ़ आम खाने की सूची। यह सलाह नहीं है। अभी डाइटीशियन ने नहीं देखी।';

  @override
  String get foodTickHelp =>
      'घर में मौजूद खाने पर टिक लगाएँ। अगर आपको शुगर, एलर्जी या कोई और समस्या है, तो ख़ास तौर पर डॉक्टर या डाइटीशियन की सलाह मानें।';

  @override
  String foodAtHomeCount(int count) {
    return 'घर में मौजूद खाना: $count';
  }

  @override
  String get foodClearTicks => 'टिक हटाएँ';

  @override
  String get foodSavedOnPhone => 'आपके टिक सिर्फ़ इसी फ़ोन में सेव होते हैं।';

  @override
  String get foodShowMealIdeas => 'भोजन के सुझाव दिखाएँ';

  @override
  String get foodGroupGrains => 'अनाज और मोटा अनाज';

  @override
  String get foodGroupPulses => 'दालें';

  @override
  String get foodGroupVegetables => 'दूसरी सब्ज़ियाँ';

  @override
  String get foodGroupFruits => 'फल';

  @override
  String get foodGroupDairy => 'दूध और दूध से बनी चीज़ें';

  @override
  String get foodGroupEggs => 'अंडे';

  @override
  String get mealTitle => 'भोजन के सुझाव';

  @override
  String get mealDraftNotice =>
      'ड्राफ़्ट: सिर्फ़ रोज़ के भोजन के सुझाव। यह डाइट प्लान नहीं है और अभी डाइटीशियन ने नहीं देखा। अगर डॉक्टर या डाइटीशियन ने खाने की सलाह दी है, तो वही मानें।';

  @override
  String get mealReadyHeading => 'आप ये बना सकती हैं';

  @override
  String get mealNoMatch =>
      'अभी पूरा मेल नहीं मिला। पिछली स्क्रीन पर घर में मौजूद और खाने पर टिक लगाएँ।';

  @override
  String mealUses(String foods) {
    return 'इसमें: $foods';
  }

  @override
  String get mealAlmostHeading => 'बस एक चीज़ और चाहिए';

  @override
  String mealMissing(String food) {
    return 'कमी: $food';
  }

  @override
  String get myDataTitle => 'मेरी जानकारी';

  @override
  String get myDataIntro =>
      'नीचे की सारी जानकारी सिर्फ़ इसी फ़ोन में सेव है। GarbhMitra इसे कहीं नहीं भेजता।';

  @override
  String get myDataPregnancyDate => 'गर्भावस्था की तारीख़';

  @override
  String get myDataMedicines => 'दवाइयाँ';

  @override
  String get myDataMedicineReminders => 'दवा रिमाइंडर';

  @override
  String get myDataNoneSaved => 'कुछ सेव नहीं';

  @override
  String myDataLmpOn(String date) {
    return 'आख़िरी माहवारी की तारीख़: $date';
  }

  @override
  String myDataDueOn(String date) {
    return 'प्रसव की तारीख़: $date';
  }

  @override
  String myDataFoodTicks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खानों पर टिक',
      one: '1 खाने पर टिक',
      zero: 'किसी खाने पर टिक नहीं',
    );
    return '$_temp0';
  }

  @override
  String myDataMedicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दवाइयाँ',
      one: '1 दवा',
      zero: 'कोई दवा नहीं',
    );
    return '$_temp0';
  }

  @override
  String myDataReminderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count रिमाइंडर',
      one: '1 रिमाइंडर',
      zero: 'कोई रिमाइंडर नहीं',
    );
    return '$_temp0';
  }

  @override
  String myDataAppointmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count अपॉइंटमेंट',
      one: '1 अपॉइंटमेंट',
      zero: 'कोई अपॉइंटमेंट नहीं',
    );
    return '$_temp0';
  }

  @override
  String myDataUnreadable(String sections) {
    return 'कुछ सेव की गई जानकारी पढ़ी नहीं जा सकी: $sections। सारी जानकारी मिटाने से यह भी हट जाएगी।';
  }

  @override
  String get myDataChangeHint =>
      'किसी एक चीज़ को बदलने के लिए होम स्क्रीन से वह हिस्सा खोलें।';

  @override
  String get myDataDeleteButton => 'मेरी सारी जानकारी मिटाएँ';

  @override
  String get myDataNothingSaved => 'इस फ़ोन में कुछ सेव नहीं है।';

  @override
  String get myDataConfirmTitle => 'मेरी सारी जानकारी मिटाएँ?';

  @override
  String get myDataConfirmBody =>
      'इससे आपकी गर्भावस्था की तारीख़, खाने के टिक, दवाइयों की सूची, रिमाइंडर, अपॉइंटमेंट, सवाल, प्रसव योजना, सेव किए नंबर, अस्पताल बैग और MCP कार्ड की फ़ोटो इस फ़ोन से हट जाएँगी, और सभी रिमाइंडर बंद हो जाएँगे। इसे वापस नहीं किया जा सकता।\n\nइससे आपका इलाज नहीं बदलता। अपने काग़ज़ी पर्चे और अपॉइंटमेंट कार्ड संभालकर रखें।';

  @override
  String get myDataConfirmAction => 'सब मिटाएँ';

  @override
  String get myDataDeleted => 'आपकी सारी जानकारी मिटा दी गई।';

  @override
  String get myDataDeleteFailed =>
      'मिटाया नहीं जा सका। कृपया फिर से कोशिश करें।';

  @override
  String get backupHeading => 'अपनी जानकारी की कॉपी रखें';

  @override
  String get backupIntro =>
      'आपकी जानकारी सिर्फ़ इसी फ़ोन में सेव होती है। फ़ोन खो जाए या ऐप हटा दिया जाए, तो यह चली जाती है। आप एक कॉपी फ़ाइल के रूप में सेव करके सुरक्षित जगह रख सकती हैं, जैसे अपनी Google Drive या दूसरे फ़ोन में। आप फ़ाइल पर पासवर्ड लगा सकती हैं; पासवर्ड न हो तो इसे निजी रखें। MCP कार्ड की फ़ोटो इसमें शामिल नहीं हैं।';

  @override
  String get backupSaveButton => 'कॉपी सेव करें';

  @override
  String get backupRestoreButton => 'कॉपी से वापस लाएँ';

  @override
  String get backupSaved =>
      'कॉपी सेव हो गई। फ़ाइल को सुरक्षित और निजी जगह रखें।';

  @override
  String get backupSaveFailed =>
      'कॉपी सेव नहीं हो सकी। कृपया फिर से कोशिश करें।';

  @override
  String get backupNotBackup =>
      'यह फ़ाइल GarbhMitra की कॉपी नहीं है। कुछ नहीं बदला।';

  @override
  String get backupNewerVersion =>
      'यह कॉपी GarbhMitra के नए संस्करण से बनी है। पहले ऐप अपडेट करें। कुछ नहीं बदला।';

  @override
  String get backupDamaged =>
      'यह कॉपी ख़राब है और इस्तेमाल नहीं हो सकती। कुछ नहीं बदला।';

  @override
  String get backupUnknownDate => 'अनजान तारीख़';

  @override
  String get backupConfirmTitle => 'इस फ़ोन की जानकारी बदलें?';

  @override
  String backupConfirmBody(String date) {
    return 'इस फ़ोन में GarbhMitra में सेव सारी जानकारी $date की कॉपी से बदल जाएगी।\n\nसभी रिमाइंडर बंद हो जाएँगे। उसके बाद दवाइयों की सूची, अपॉइंटमेंट और रोज़ के रिमाइंडर खोलकर ज़रूरी रिमाइंडर चालू करें।';
  }

  @override
  String get backupConfirmAction => 'बदलें';

  @override
  String get backupRestored =>
      'आपकी कॉपी वापस आ गई। रिमाइंडर बंद हैं: ज़रूरी रिमाइंडर चालू करें।';

  @override
  String get backupRestoreFailed =>
      'कॉपी वापस नहीं लाई जा सकी। कृपया फिर से कोशिश करें।';

  @override
  String get homeReadyHeading => 'तैयार रहें';

  @override
  String get homeReadyPlan => 'प्रसव और आपातकाल योजना';

  @override
  String get homeReadyBag => 'अस्पताल का बैग';

  @override
  String get homeReadyMcp => 'MCP कार्ड की फ़ोटो';

  @override
  String get homeReadyFamily => 'परिवार से साझा करें';

  @override
  String get roleHospital => 'अस्पताल';

  @override
  String get roleAsha => 'ASHA कार्यकर्ता';

  @override
  String get roleAnm => 'ANM या नर्स';

  @override
  String get roleDoctor => 'डॉक्टर';

  @override
  String get roleFamily => 'परिवार';

  @override
  String get roleTransport => 'गाड़ी या ड्राइवर';

  @override
  String get roleOther => 'अन्य';

  @override
  String get planTitle => 'प्रसव और आपातकाल योजना';

  @override
  String get planIntro =>
      'अपनी योजना अभी लिख लें, ताकि दर्द शुरू होने पर या आपातकाल में आपको और आपके परिवार को पता हो कि क्या करना है। क्या लिखना है, यह आप तय करें। यह सिर्फ़ इसी फ़ोन में सेव होती है।';

  @override
  String get planContactsHeading => 'ज़रूरी नंबर';

  @override
  String get planContactsHint =>
      'अपनी ASHA कार्यकर्ता, ANM, डॉक्टर, अस्पताल और परिवार के नंबर सेव करें। कॉल करने के लिए फ़ोन का बटन दबाएँ।';

  @override
  String get planNoContacts => 'अभी कोई नंबर सेव नहीं।';

  @override
  String get planAddContact => 'नंबर जोड़ें';

  @override
  String get planEditContact => 'नंबर बदलें';

  @override
  String get planContactRole => 'यह कौन है?';

  @override
  String get planContactName => 'नाम';

  @override
  String get planContactPhone => 'फ़ोन नंबर';

  @override
  String get planNameMissing => 'कृपया नाम लिखें।';

  @override
  String get planPhoneInvalid => 'कृपया अंकों में फ़ोन नंबर लिखें।';

  @override
  String planCall(String name) {
    return '$name को कॉल करें';
  }

  @override
  String get planCallFailed => 'फ़ोन का डायलर नहीं खुल सका।';

  @override
  String get planDeleteContact => 'हटाएँ';

  @override
  String planDeleteContactConfirm(String name) {
    return '$name को अपने नंबरों से हटाएँ?';
  }

  @override
  String get planPlanHeading => 'आपकी योजना';

  @override
  String get planHospital =>
      'अस्पताल या स्वास्थ्य केंद्र जहाँ आप प्रसव कराना चाहती हैं';

  @override
  String get planHospitalAddress => 'उसका पता, या वहाँ कैसे पहुँचें';

  @override
  String get planTransport => 'आप वहाँ कैसे जाएँगी (गाड़ी, ड्राइवर, एम्बुलेंस)';

  @override
  String get planCompanion => 'आपके साथ कौन जाएगा';

  @override
  String get planHomeCare => 'आपके घर और बच्चों की देखभाल कौन करेगा';

  @override
  String get planOtherNotes => 'याद रखने के लिए कुछ और';

  @override
  String get planSave => 'योजना सेव करें';

  @override
  String get planSaved => 'योजना सेव हो गई।';

  @override
  String get planSaveFailed => 'सेव नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get planSavedOnPhone =>
      'सिर्फ़ इसी फ़ोन में सेव है। एक काग़ज़ पर भी लिखकर रखें।';

  @override
  String get planUnreadable =>
      'योजना की कुछ सेव की गई बातें पढ़ी नहीं जा सकीं। उन्हें सुरक्षित रखने के लिए बदलाव बंद कर दिए गए हैं।';

  @override
  String get warnQuickCall => 'आपके सेव किए नंबर';

  @override
  String get warnQuickCallNone =>
      'अपने अस्पताल, ASHA कार्यकर्ता या डॉक्टर का नंबर \'प्रसव और आपातकाल योजना\' में सेव करें, ताकि यहीं से कॉल कर सकें।';

  @override
  String get warnOpenPlan => 'प्रसव और आपातकाल योजना खोलें';

  @override
  String get bagTitle => 'अस्पताल का बैग';

  @override
  String get bagDraftNotice =>
      'ड्राफ़्ट: सुझाई गई चीज़ें, अभी डॉक्टर ने नहीं देखीं। अस्पताल जो लाने को कहे, वह ले जाएँ।';

  @override
  String get bagIntro =>
      'सामान रखते-रखते टिक लगाती जाएँ। आख़िरी हफ़्तों में बैग दरवाज़े के पास तैयार रखें।';

  @override
  String bagProgress(int done, int total) {
    return '$total में से $done तैयार';
  }

  @override
  String get bagForYou => 'आपके लिए';

  @override
  String get bagForBaby => 'बच्चे के लिए';

  @override
  String get bagYourItems => 'आपकी अपनी चीज़ें';

  @override
  String get bagNoCustom => 'याद रखने के लिए कुछ और जोड़ें।';

  @override
  String get bagAdd => 'चीज़ जोड़ें';

  @override
  String get bagAddTitle => 'चीज़ जोड़ें';

  @override
  String get bagAddHint => 'जैसे: शॉल';

  @override
  String get bagRemove => 'हटाएँ';

  @override
  String get bagSaveFailed => 'सेव नहीं हो सका। कृपया फिर से कोशिश करें।';

  @override
  String get bagUnreadable =>
      'कुछ सेव की गई चीज़ें पढ़ी नहीं जा सकीं और छोड़ दी गईं।';

  @override
  String get mcpTitle => 'MCP कार्ड की फ़ोटो';

  @override
  String get mcpIntro =>
      'अपने मातृ एवं शिशु सुरक्षा (MCP) कार्ड के हर भरे हुए पन्ने की फ़ोटो लें, ताकि कार्ड खो जाए तो भी जानकारी न खोए। काग़ज़ का कार्ड भी रखें: स्वास्थ्य कार्यकर्ता उसमें लिखते हैं।';

  @override
  String get mcpPrivacy =>
      'फ़ोटो सिर्फ़ इस फ़ोन में GarbhMitra के अंदर रहती हैं। ये \'कॉपी सेव करें\' में नहीं होतीं, और \'मेरी सारी जानकारी मिटाएँ\' इन्हें हटा देता है।';

  @override
  String get mcpTakePhoto => 'फ़ोटो लें';

  @override
  String get mcpFromGallery => 'फ़ोटो चुनें';

  @override
  String get mcpNone => 'अभी कोई फ़ोटो नहीं।';

  @override
  String get mcpAdded => 'फ़ोटो सेव हो गई।';

  @override
  String get mcpAddFailed => 'फ़ोटो सेव नहीं हो सकी। कृपया फिर से कोशिश करें।';

  @override
  String mcpPhotoNumber(int number) {
    return 'MCP कार्ड फ़ोटो $number';
  }

  @override
  String get mcpDelete => 'फ़ोटो मिटाएँ';

  @override
  String get mcpDeleteConfirm =>
      'यह फ़ोटो फ़ोन से मिटाएँ? इसे वापस नहीं किया जा सकता।';

  @override
  String get mcpDeleteFailed => 'फ़ोटो मिटाई नहीं जा सकी।';

  @override
  String get familyTitle => 'परिवार से साझा करें';

  @override
  String get familyIntro =>
      'अपने पति, माँ या जो भी आपका साथ देते हैं, उन्हें छोटा-सा सार भेजें। भेजने से पहले एक बार देख लें। दवाइयाँ और निजी नोट इसमें कभी नहीं होते।';

  @override
  String get familyIncludeDates => 'गर्भावस्था का हफ़्ता और प्रसव की तारीख़';

  @override
  String get familyIncludeAppointment => 'अगली जाँच';

  @override
  String get familyIncludePlan => 'प्रसव योजना';

  @override
  String get familyIncludeContacts => 'ज़रूरी नंबर';

  @override
  String get familyPreview => 'संदेश';

  @override
  String get familyShareButton => 'साझा करें';

  @override
  String get familyShareFailed => 'इस फ़ोन पर साझा करना नहीं खुल सका।';

  @override
  String get familyMessageHeader => 'मेरी गर्भावस्था योजना (GarbhMitra से):';

  @override
  String familyLineWeek(int weeks, String date) {
    return 'लगभग $weeks हफ़्ते की गर्भवती। प्रसव लगभग $date (यह अनुमान है; डॉक्टर की तारीख़ ही मानें)।';
  }

  @override
  String familyLineAppointment(String title, String when) {
    return 'अगली जाँच: $title, $when';
  }

  @override
  String familyLineAppointmentPlace(String title, String when, String place) {
    return 'अगली जाँच: $title, $when, $place में';
  }

  @override
  String familyLineHospital(String text) {
    return 'अस्पताल: $text';
  }

  @override
  String familyLineAddress(String text) {
    return 'पता: $text';
  }

  @override
  String familyLineTransport(String text) {
    return 'पहुँचने का तरीका: $text';
  }

  @override
  String familyLineCompanion(String text) {
    return 'मेरे साथ जाएँगे: $text';
  }

  @override
  String familyLineHomeCare(String text) {
    return 'घर की देखभाल: $text';
  }

  @override
  String familyLineOther(String text) {
    return 'और: $text';
  }

  @override
  String get familyContactsHeader => 'ज़रूरी नंबर:';

  @override
  String familyLineContact(String role, String name, String phone) {
    return '$role: $name, $phone';
  }

  @override
  String familyLineEmergency(String number) {
    return 'आपातकाल में $number पर कॉल करें या नज़दीकी अस्पताल जाएँ।';
  }

  @override
  String get shareAppButton => 'दोस्तों को GarbhMitra के बारे में बताएँ';

  @override
  String get shareAppText =>
      'मैं GarbhMitra इस्तेमाल करती हूँ, यह भारतीय महिलाओं के लिए बना मुफ़्त गर्भावस्था साथी ऐप है। यह आपकी जानकारी सिर्फ़ आपके फ़ोन में रखता है।';

  @override
  String get myDataPlan => 'प्रसव योजना और नंबर';

  @override
  String myDataContactCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नंबर',
      one: '1 नंबर',
      zero: 'कोई नंबर नहीं',
    );
    return '$_temp0';
  }

  @override
  String get myDataBag => 'अस्पताल का बैग';

  @override
  String myDataBagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चीज़ों पर टिक',
      one: '1 चीज़ पर टिक',
      zero: 'किसी पर टिक नहीं',
    );
    return '$_temp0';
  }

  @override
  String get myDataMcp => 'MCP कार्ड की फ़ोटो';

  @override
  String myDataPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोटो',
      one: '1 फ़ोटो',
      zero: 'कोई फ़ोटो नहीं',
    );
    return '$_temp0';
  }

  @override
  String get homeTileLanguage => 'Language · భాష · भाषा';

  @override
  String get languageTitle => 'भाषा';

  @override
  String get languagePhone => 'फ़ोन की भाषा जैसी';

  @override
  String get languageNote =>
      'सभी बटन, मेन्यू और फ़ॉर्म अंग्रेज़ी, तेलुगु और हिंदी में हैं। तेलुगु और हिंदी में स्वास्थ्य जानकारी की जाँच अभी किसी योग्य स्वास्थ्य विशेषज्ञ को करनी है। कुछ समझ न आए तो अंग्रेज़ी चुनें।';

  @override
  String get authPreviewEntry => 'साइन-इन स्क्रीन (प्रीव्यू)';

  @override
  String get authPreviewNotice =>
      'यह सिर्फ़ प्रीव्यू है: साइन-इन अभी चालू नहीं है। कोई कोड नहीं भेजा जाता और कुछ भी सेव नहीं होता।';

  @override
  String get authChangeLanguage => 'भाषा बदलें';

  @override
  String get authWelcomeTitle => 'फिर से स्वागत है';

  @override
  String get authWelcomeSubtitle =>
      'अपनी गर्भावस्था की यात्रा जारी रखने के लिए साइन इन करें';

  @override
  String get authRegisterTitle => 'अपना खाता बनाएँ';

  @override
  String get authRegisterSubtitle => 'शुरू करने के लिए अपना मोबाइल नंबर डालें';

  @override
  String get authMobileLabel => 'मोबाइल नंबर';

  @override
  String get authMobileHint => '10 अंकों का नंबर';

  @override
  String get authMobileInvalid =>
      '6, 7, 8 या 9 से शुरू होने वाला 10 अंकों का मोबाइल नंबर डालें।';

  @override
  String get authContinue => 'आगे बढ़ें';

  @override
  String get authSendCode => 'कोड भेजें';

  @override
  String get authOr => 'या';

  @override
  String get authNewUser => 'नई हैं? खाता बनाएँ';

  @override
  String get authHaveAccount => 'पहले से खाता है? साइन इन करें';

  @override
  String get authNumberUse => 'आपका नंबर सिर्फ़ साइन इन के लिए इस्तेमाल होगा।';

  @override
  String get authSendFailed =>
      'कोड नहीं भेजा जा सका। इंटरनेट देखें और फिर कोशिश करें।';

  @override
  String get authCodeTitle => 'अपना नंबर पक्का करें';

  @override
  String authCodeSentTo(String number) {
    return '$number पर भेजा गया 6 अंकों का कोड डालें';
  }

  @override
  String get authCodeLabel => '6 अंकों का कोड';

  @override
  String get authCodeInvalid => 'सभी 6 अंक डालें।';

  @override
  String get authCodeWrong => 'यह कोड मेल नहीं खाया। जाँचकर फिर कोशिश करें।';

  @override
  String get authVerify => 'पक्का करें';

  @override
  String authResendIn(String time) {
    return '$time बाद कोड फिर भेज सकते हैं';
  }

  @override
  String get authResend => 'कोड फिर भेजें';

  @override
  String get authResent => 'नया कोड भेज दिया गया है।';

  @override
  String get authChangeNumber => 'मोबाइल नंबर बदलें';

  @override
  String get authProfileTitle => 'अपने बारे में थोड़ा';

  @override
  String get authProfileSubtitle =>
      'दोनों ज़रूरी नहीं हैं। आप इन्हें बाद में बदल सकती हैं।';

  @override
  String get authNameLabel => 'हम आपको किस नाम से बुलाएँ?';

  @override
  String get authDueDateLabel => 'डिलीवरी की अनुमानित तारीख़';

  @override
  String get authDueDateChoose => 'तारीख़ चुनें';

  @override
  String get authDueDateNotChosen => 'नहीं चुनी';

  @override
  String get authDueDateClear => 'तारीख़ हटाएँ';

  @override
  String get authDoneTitle => 'GarbhMitra में आपका स्वागत है!';

  @override
  String get authDoneBody => 'आपका खाता तैयार है।';

  @override
  String get authDonePreview =>
      'यह सिर्फ़ प्रीव्यू था। कोई खाता नहीं बना और कुछ भी सेव नहीं हुआ।';

  @override
  String get authGoHome => 'होम पर जाएँ';

  @override
  String get authImagePhone => 'पत्तियों के बीच हरी ढाल वाला एक फ़ोन';

  @override
  String get authImageRegister => 'फ़ोन पकड़े मुस्कुराती गर्भवती महिला';

  @override
  String get authImageCode => 'हरे टिक वाला एक लिफ़ाफ़ा';

  @override
  String get authImageProfile => 'फ़ोन के साथ बैठी गर्भवती महिला';

  @override
  String get authImageDone => 'पत्तियों के बीच हरा टिक';

  @override
  String get backupChooseTitle => 'अपनी कॉपी पर पासवर्ड लगाएँ?';

  @override
  String get backupChooseBody =>
      'पासवर्ड हो तो सिर्फ़ उसे जानने वाला ही फ़ाइल खोल सकता है। पासवर्ड भूल गईं तो कोई भी यह कॉपी नहीं खोल पाएगा, GarbhMitra भी नहीं।';

  @override
  String get backupWithPassword => 'पासवर्ड लगाएँ';

  @override
  String get backupWithoutPassword => 'पासवर्ड नहीं';

  @override
  String get backupPasswordTitle => 'पासवर्ड चुनें';

  @override
  String get backupPasswordLabel => 'पासवर्ड';

  @override
  String get backupPasswordConfirmLabel => 'पासवर्ड फिर से लिखें';

  @override
  String get backupPasswordTooShort => 'कम से कम 8 अक्षर या अंक रखें।';

  @override
  String get backupPasswordMismatch => 'दोनों पासवर्ड एक जैसे नहीं हैं।';

  @override
  String get backupPasswordWarning =>
      'पासवर्ड लिखकर फ़ाइल से अलग, सुरक्षित जगह रखें। भूल गईं तो यह कॉपी नहीं खुलेगी।';

  @override
  String get backupPasswordShow => 'पासवर्ड दिखाएँ';

  @override
  String get backupPasswordHide => 'पासवर्ड छिपाएँ';

  @override
  String get backupPasswordContinue => 'आगे बढ़ें';

  @override
  String get backupLocking => 'आपकी कॉपी पर ताला लगा रहे हैं…';

  @override
  String get backupSavedProtected =>
      'कॉपी पासवर्ड के साथ सेव हो गई। फ़ाइल और पासवर्ड दोनों सुरक्षित रखें, पर एक साथ नहीं।';

  @override
  String get backupUnlockTitle => 'इस कॉपी पर पासवर्ड है';

  @override
  String get backupUnlockBody => 'यह कॉपी सेव करते समय चुना गया पासवर्ड लिखें।';

  @override
  String get backupUnlockAction => 'खोलें';

  @override
  String get backupUnlocking => 'आपकी कॉपी खोल रहे हैं…';

  @override
  String get backupWrongPassword =>
      'इस पासवर्ड से यह कॉपी नहीं खुली। फिर से कोशिश करें।';

  @override
  String get lockReason => 'GarbhMitra अनलॉक करें';

  @override
  String get lockTitle => 'GarbhMitra लॉक है';

  @override
  String get lockBody =>
      'खोलने के लिए अपने फ़ोन का PIN, पैटर्न, पासवर्ड या फ़िंगरप्रिंट इस्तेमाल करें।';

  @override
  String get lockUnlock => 'अनलॉक करें';

  @override
  String get lockNoScreenLockNow =>
      'आपके फ़ोन में अब स्क्रीन लॉक नहीं है, इसलिए ऐप लॉक बंद कर दिया गया।';

  @override
  String lockCallEmergency(String number) {
    return '$number पर कॉल करें';
  }

  @override
  String get lockHeading => 'ऐप लॉक';

  @override
  String get lockSwitch => 'GarbhMitra पर लॉक लगाएँ';

  @override
  String get lockSwitchHelp =>
      'GarbhMitra खुलने पर और 5 मिनट दूर रहने के बाद आपके फ़ोन का PIN, पैटर्न या फ़िंगरप्रिंट माँगा जाएगा। अगर यह फ़ोन दूसरे भी इस्तेमाल करते हैं तो काम का है। आपातकालीन नंबर हमेशा उपलब्ध रहता है।';

  @override
  String get lockReasonOn => 'ऐप लॉक चालू करने के लिए पुष्टि करें कि यह आप हैं';

  @override
  String get lockReasonOff => 'ऐप लॉक बंद करने के लिए पुष्टि करें कि यह आप हैं';

  @override
  String get lockOn => 'ऐप लॉक चालू है।';

  @override
  String get lockOff => 'ऐप लॉक बंद है।';

  @override
  String get lockNeedsScreenLock =>
      'पहले अपने फ़ोन की सेटिंग में स्क्रीन लॉक (PIN, पैटर्न या पासवर्ड) लगाएँ।';

  @override
  String get languageWelcomeTitle => 'अपनी भाषा चुनें';

  @override
  String get languageWelcomeNote =>
      'इसे आप कभी भी \'मेरी जानकारी\' में बदल सकती हैं।';

  @override
  String get languageWelcomeContinue => 'आगे बढ़ें';

  @override
  String get languageChangeHint => 'ऐप की भाषा बदलें';

  @override
  String get medicalReviewPendingNotice =>
      'इस स्क्रीन की स्वास्थ्य जानकारी को इस भाषा में अभी किसी योग्य स्वास्थ्य विशेषज्ञ ने नहीं जाँचा है। कुछ समझ न आए तो अपने डॉक्टर, नर्स या आशा दीदी से पूछें, या \'मेरी जानकारी\' में अंग्रेज़ी चुनें।';

  @override
  String get homeTileReadings => 'मेरी रीडिंग';

  @override
  String get readingsTitle => 'मेरी रीडिंग';

  @override
  String readingsNotice(String number) {
    return 'सिर्फ़ उन रीडिंग के लिए जो आपके डॉक्टर या नर्स ने लेने को कहा है। GarbhMitra इन्हें वैसे ही सेव करता है जैसे आप लिखती हैं, और यह नहीं बताता कि रीडिंग ठीक है या नहीं। कोई रीडिंग चिंता में डाले तो अपने डॉक्टर से संपर्क करें। आपातकाल में $number पर कॉल करें।';
  }

  @override
  String get readingsAdd => 'रीडिंग जोड़ें';

  @override
  String get readingsNone => 'अभी कोई रीडिंग नहीं।';

  @override
  String get readingsKindBp => 'बीपी (ब्लड प्रेशर)';

  @override
  String get readingsKindSugar => 'शुगर (ब्लड शुगर)';

  @override
  String get readingsKindWeight => 'वज़न';

  @override
  String get readingsKindOther => 'अन्य';

  @override
  String get readingsSystolic => 'ऊपर वाला नंबर (सिस्टोलिक)';

  @override
  String get readingsDiastolic => 'नीचे वाला नंबर (डायस्टोलिक)';

  @override
  String get readingsSugarValue => 'शुगर (mg/dL)';

  @override
  String get readingsSugarTiming => 'कब जाँची?';

  @override
  String get readingsTimingFasting => 'खाली पेट';

  @override
  String get readingsTimingAfterMeal => 'खाने के बाद';

  @override
  String get readingsTimingOther => 'किसी और समय';

  @override
  String get readingsWeightValue => 'वज़न (किलो)';

  @override
  String get readingsOtherLabel => 'क्या जाँचा?';

  @override
  String get readingsOtherValue => 'जो नंबर आया';

  @override
  String get readingsNote => 'नोट (वैकल्पिक)';

  @override
  String get readingsWhen => 'तारीख़ और समय';

  @override
  String get readingsErrorMissing => 'कृपया रीडिंग भरें।';

  @override
  String get readingsErrorCheck => 'कृपया लिखा हुआ नंबर एक बार देख लें।';

  @override
  String get readingsErrorTooLong => 'यह बहुत लंबा है।';

  @override
  String get readingsDeleteTitle => 'यह रीडिंग मिटाएँ?';

  @override
  String get readingsSaveFailed => 'सेव नहीं हो सका। आपकी रीडिंग नहीं बदलीं।';

  @override
  String get readingsUnreadable =>
      'कुछ सेव की गई रीडिंग पढ़ी नहीं जा सकीं। उन्हें बचाने के लिए बदलाव बंद हैं।';

  @override
  String get readingsClearUnreadableBody =>
      'हटाने से सारी सेव की गई रीडिंग इस फ़ोन से हट जाएँगी।';

  @override
  String readingsValueBp(String systolic, String diastolic) {
    return '$systolic/$diastolic mmHg';
  }

  @override
  String readingsValueSugar(String value, String timing) {
    return '$value mg/dL, $timing';
  }

  @override
  String readingsValueWeight(String value) {
    return '$value किलो';
  }

  @override
  String readingsValueOther(String label, String value) {
    return '$label: $value';
  }

  @override
  String get homeReadyContractions => 'दर्द (संकुचन) टाइमर';

  @override
  String get contractionsTitle => 'दर्द (संकुचन) टाइमर';

  @override
  String contractionsNotice(String number) {
    return 'यह सिर्फ़ समय लिखता है, ताकि आप अपने डॉक्टर, नर्स या आशा दीदी को दिखा सकें। यह नहीं बताता कि अस्पताल कब जाना है: उन्होंने जो कहा है वही करें। चिंता हो तो इंतज़ार न करें: अस्पताल जाएँ या $number पर कॉल करें।';
  }

  @override
  String get contractionsStart => 'शुरू होने पर दबाएँ';

  @override
  String get contractionsStop => 'रुकने पर दबाएँ';

  @override
  String contractionsRunning(String time) {
    return 'समय: $time';
  }

  @override
  String get contractionsNone =>
      'अभी कोई दर्द दर्ज नहीं। दर्द शुरू होने पर बटन दबाएँ, और रुकने पर फिर दबाएँ।';

  @override
  String contractionsItem(String time, String length) {
    return '$time: $length रहा';
  }

  @override
  String contractionsGap(String gap) {
    return 'पिछले वाले के $gap बाद';
  }

  @override
  String contractionsMinSec(String minutes, String seconds) {
    return '$minutes मिनट $seconds सेकंड';
  }

  @override
  String get contractionsShare => 'समय भेजें';

  @override
  String get contractionsClear => 'सब हटाएँ';

  @override
  String get contractionsClearTitle => 'दर्ज किए गए सभी समय हटाएँ?';

  @override
  String get contractionsShareHeader => 'दर्द के समय (GarbhMitra से):';

  @override
  String contractionsShareLineFirst(String time, String length) {
    return '$time: $length रहा';
  }

  @override
  String contractionsShareLine(String time, String length, String gap) {
    return '$time: $length रहा, पिछले वाले के $gap बाद';
  }

  @override
  String get contractionsSaveFailed => 'समय सेव नहीं हो सका।';

  @override
  String get contractionsUnreadable =>
      'कुछ सेव किए गए समय पढ़े नहीं जा सके। उन्हें हटाने तक टाइमर बंद है।';

  @override
  String get homeTileDoctorSummary => 'डॉक्टर के लिए सारांश';

  @override
  String get doctorTitle => 'डॉक्टर के लिए सारांश';

  @override
  String get doctorIntro =>
      'इसे अपने डॉक्टर, नर्स या आशा दीदी को दिखाएँ, या भेजें। चुनें कि इसमें क्या रहे। इसमें सिर्फ़ वही है जो आपने GarbhMitra में लिखा है।';

  @override
  String get doctorPrivacy =>
      'इसमें सेहत की जानकारी है। इसे सिर्फ़ भरोसे के लोगों को भेजें।';

  @override
  String get doctorIncludeDates => 'गर्भावस्था की तारीख़';

  @override
  String get doctorIncludeAppointments => 'आने वाले अपॉइंटमेंट';

  @override
  String get doctorIncludeMedicines => 'मेरी दवाइयाँ, जैसी मैंने लिखीं';

  @override
  String get doctorIncludeQuestions => 'मेरे सवाल';

  @override
  String get doctorIncludeReadings => 'मेरी रीडिंग (आख़िरी 20)';

  @override
  String get doctorShowFull => 'पूरी स्क्रीन पर दिखाएँ';

  @override
  String get doctorShare => 'भेजें';

  @override
  String get doctorHeader =>
      'डॉक्टर के लिए मेरे नोट (GarbhMitra में मैंने लिखे, यह मेडिकल रिकॉर्ड नहीं है):';

  @override
  String doctorLineWeek(int weeks) {
    return 'लगभग $weeks हफ़्ते की गर्भावस्था (ऐप का अनुमान)';
  }

  @override
  String get doctorAppointmentsHeader => 'आने वाले अपॉइंटमेंट:';

  @override
  String doctorLineAppointment(String title, String when) {
    return '- $title, $when';
  }

  @override
  String get doctorMedicinesHeader => 'मैंने जो दवाइयाँ लिखीं:';

  @override
  String doctorLineMedicine(String name, String instructions) {
    return '- $name: $instructions';
  }

  @override
  String doctorLineMedicineReason(String reason) {
    return 'मुझे बताया गया कारण: $reason';
  }

  @override
  String doctorLineMedicinePrescriber(String name) {
    return 'लिखने वाले डॉक्टर: $name';
  }

  @override
  String doctorLineMedicineTimes(String times) {
    return 'मेरे रिमाइंडर के समय: $times';
  }

  @override
  String get doctorQuestionsHeader => 'जो सवाल मैं पूछना चाहती हूँ:';

  @override
  String doctorLineQuestion(String text) {
    return '- $text';
  }

  @override
  String get doctorReadingsHeader => 'मेरी रीडिंग:';

  @override
  String doctorLineReading(String when, String kind, String value) {
    return '- $when: $kind $value';
  }

  @override
  String get doctorNothing => 'कुछ नहीं चुना गया।';

  @override
  String get reportButton => 'इस पेज की समस्या बताएँ';

  @override
  String get reportTitle => 'समस्या बताएँ';

  @override
  String reportEmergency(String number) {
    return 'तबीयत ठीक न लगे तो जवाब का इंतज़ार न करें: $number पर कॉल करें या पास के अस्पताल जाएँ।';
  }

  @override
  String get reportKindWrong => 'ग़लत या ख़तरनाक जानकारी';

  @override
  String get reportKindUnclear => 'समझने में मुश्किल';

  @override
  String get reportKindTranslation => 'अनुवाद में समस्या';

  @override
  String get reportKindOther => 'कुछ और';

  @override
  String get reportDetailsLabel => 'क्या ग़लत है? (वैकल्पिक)';

  @override
  String get reportDetailsHint => 'कृपया अपनी सेहत की निजी जानकारी न लिखें।';

  @override
  String get reportSend => 'भेजें';

  @override
  String get reportFailed => 'इस फ़ोन पर भेजने का विकल्प नहीं खुल सका।';

  @override
  String get reportMessageHeader => 'GarbhMitra: समस्या की रिपोर्ट';

  @override
  String reportMessageTo(String email) {
    return 'कृपया यहाँ भेजें: $email';
  }

  @override
  String reportMessagePage(String page) {
    return 'पेज: $page';
  }

  @override
  String reportMessageLanguage(String language) {
    return 'भाषा: $language';
  }

  @override
  String reportMessageVersion(String version) {
    return 'ऐप वर्ज़न: $version';
  }

  @override
  String reportMessageProblem(String problem) {
    return 'समस्या: $problem';
  }

  @override
  String reportMessageDetails(String details) {
    return 'विवरण: $details';
  }

  @override
  String get myDataReadings => 'मेरी रीडिंग';

  @override
  String get myDataContractions => 'दर्द के समय';

  @override
  String myDataCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सेव हैं',
      one: '1 सेव है',
      zero: 'कुछ नहीं',
    );
    return '$_temp0';
  }

  @override
  String get showcaseBanner =>
      'यह सिर्फ़ दिखाने के लिए शोकेस वर्ज़न है। इसमें नमूना जानकारी हो सकती है। GarbhMitra अभी असली इस्तेमाल के लिए तैयार नहीं है।';

  @override
  String get showcaseFill => 'नमूना जानकारी भरें';

  @override
  String get showcaseFillTitle => 'इस फ़ोन की जानकारी नमूना जानकारी से बदलें?';

  @override
  String get showcaseFillBody =>
      'इस फ़ोन में GarbhMitra में सेव की गई सारी जानकारी साफ़ तौर पर चिह्नित उदाहरणों से बदल जाएगी, ताकि हर स्क्रीन दिखाई जा सके। कोई रिमाइंडर चालू नहीं होगा।';

  @override
  String get showcaseFilled => 'नमूना जानकारी जोड़ दी गई।';

  @override
  String get roleAmbulance => 'एम्बुलेंस';

  @override
  String get roleBloodDonor => 'रक्तदाता';

  @override
  String get homeReadyEmergency => 'आपातकालीन कार्ड';

  @override
  String get emergencyCardTitle => 'आपातकालीन कार्ड';

  @override
  String get emergencyCardNotice =>
      'इस कार्ड में सिर्फ़ वही जानकारी दिखती है जो आपने खुद लिखी है। आपातकाल में सबसे पहले 112 पर कॉल करें। अपनी जानकारी समय-समय पर देखते रहें।';

  @override
  String get emergencyCardEmpty =>
      'अभी कुछ भी सेव नहीं है। अपना अस्पताल, गाड़ी और फ़ोन नंबर जोड़ें, ताकि सब एक जगह तैयार रहे।';

  @override
  String get emergencyCardAdd => 'मेरी जानकारी जोड़ें';

  @override
  String get emergencyCardEdit => 'मेरी जानकारी बदलें';

  @override
  String get emergencyCardShare => 'यह कार्ड शेयर करें';

  @override
  String get emergencyCardNumbers => 'फ़ोन नंबर';

  @override
  String get emergencyCardShareFailed => 'शेयर स्क्रीन नहीं खुल सकी।';

  @override
  String get homeWorkMode => 'काम के दिन';

  @override
  String get workTitle => 'काम के दिन';

  @override
  String get workNotice =>
      'ये रिमाइंडर सिर्फ़ आपके चुने हुए दिनों और समय पर दोहराए जाते हैं। आपको कितनी बार पानी पीना, आराम करना या टहलना चाहिए, यह ऐप तय नहीं करता। अगर आपके डॉक्टर ने पेय या गतिविधि सीमित करने को कहा है, तो वही मानें। काम की जगह के नियमों के बारे में अपने नियोक्ता या HR से पूछें।';

  @override
  String get workWeekHeading => 'मेरा गर्भावस्था सप्ताह';

  @override
  String get workNoDate =>
      'यहाँ अपना सप्ताह देखने के लिए \'हफ़्ते-दर-हफ़्ते गर्भावस्था\' में अपनी गर्भावस्था की तारीख़ जोड़ें।';

  @override
  String get workDaysHeading => 'मेरे काम के दिन';

  @override
  String get workDaysHint => 'नीचे के रिमाइंडर सिर्फ़ इन्हीं दिनों बजेंगे।';

  @override
  String get workRemindersHeading => 'मेरे काम के दिनों के रिमाइंडर';

  @override
  String get workAdd => 'रिमाइंडर जोड़ें';

  @override
  String get workNone => 'काम के दिनों के लिए अभी कोई रिमाइंडर नहीं है।';

  @override
  String get workNoDays => 'पहले कम से कम एक काम का दिन चुनें।';

  @override
  String get workAppointmentsHeading => 'मेरे अपॉइंटमेंट';

  @override
  String get workNoAppointments => 'आने वाला कोई अपॉइंटमेंट नहीं है।';

  @override
  String get workOpenAppointments => 'अपॉइंटमेंट खोलें';

  @override
  String get workSaveFailed => 'सेव नहीं हो सका। कुछ भी नहीं बदला।';

  @override
  String get workUnreadable =>
      'सेव किए हुए आपके काम के दिन पढ़े नहीं जा सके। उन्हें सुरक्षित रखने के लिए बदलाव बंद कर दिए गए हैं।';

  @override
  String get workClearUnreadableBody =>
      'सेव किए हुए आपके काम के दिन पढ़े नहीं जा सके। साफ़ करने पर काम के दिन और उनके रिमाइंडर इस फ़ोन से हट जाएँगे। इसे वापस नहीं किया जा सकता।';

  @override
  String get roleAnganwadi => 'आंगनवाड़ी कार्यकर्ता';

  @override
  String get homeTileAnganwadi => 'मेरा आंगनवाड़ी राशन';

  @override
  String get rationTitle => 'मेरा आंगनवाड़ी राशन';

  @override
  String get rationNotice =>
      'यह पेज दिखाता है कि आंध्र प्रदेश सरकार का एक आदेश क्या कहता है। खाना और नियम बदल सकते हैं, और आपके इलाक़े में अलग भी हो सकते हैं। आपको क्या मिलेगा, यह अपनी आंगनवाड़ी कार्यकर्ता से पूछें। यह चिकित्सा या पोषण की सलाह नहीं है।';

  @override
  String get rationOnlyAp =>
      'अभी सिर्फ़ आंध्र प्रदेश और तेलंगाना शामिल हैं। किसी और राज्य में हों तो अपनी आंगनवाड़ी कार्यकर्ता से पूछें।';

  @override
  String get rationSourceHeading => 'यह कहाँ से लिया गया है';

  @override
  String get rationSourceBody =>
      'आंध्र प्रदेश सरकार का आदेश G.O.Ms.No.16, दिनांक 26 नवंबर 2019 (वाई.एस.आर. संपूर्ण पोषण), अनुलग्नक II। इसमें गर्भवती महिलाओं और स्तनपान कराने वाली माताओं के लिए हर महीने 25 दिन का खाना बताया गया है। यह सूची में दिए 77 आदिवासी मंडलों के लिए लिखा गया था। हम यह पक्का नहीं कर पाए कि यह आज भी लागू है या दूसरे इलाक़ों तक बढ़ाया गया है।';

  @override
  String get rationChartHeading => 'आदेश के अनुसार, हर महीने';

  @override
  String get rationHot =>
      'आंगनवाड़ी केंद्र में गरम पका हुआ भोजन, हर दिन 25 दिन तक: चावल 125 ग्राम, दाल 30 ग्राम, तेल 16 ग्राम, सब्ज़ी 50 ग्राम, मसालों के साथ';

  @override
  String get rationEgg => 'हर दिन 1 अंडा, 25 दिन तक';

  @override
  String get rationMilk => 'हर दिन 200 मि.ली. दूध, 25 दिन तक';

  @override
  String get rationThrHeading => 'घर ले जाने वाला राशन, हर हफ़्ते एक चीज़';

  @override
  String get rationWeek1 =>
      'पहला हफ़्ता: मल्टीग्रेन आटा या गेहूँ का आटा, 2 किलो';

  @override
  String get rationWeek2 => 'दूसरा हफ़्ता: मूँगफली की चिक्की, 500 ग्राम';

  @override
  String get rationWeek3 =>
      'तीसरा हफ़्ता: रागी का आटा या गेहूँ का आटा 500 ग्राम, और गुड़ 500 ग्राम';

  @override
  String get rationWeek4 => 'चौथा हफ़्ता: तिल के लड्डू, 500 ग्राम';

  @override
  String get rationSameEveryMonth =>
      'स्रोत में हर महीने के लिए एक ही खाना है। गर्भावस्था के हर महीने की अलग सूची नहीं दी गई है।';

  @override
  String get rationAskWorker =>
      'अपनी आंगनवाड़ी कार्यकर्ता से पूछें: इस महीने मुझे क्या मिलेगा? किन दिनों में? मुझे कौन से कागज़ चाहिए?';

  @override
  String get rationMandalHeading => 'क्या मेरा मंडल आदेश की सूची में है?';

  @override
  String get rationMandalHint =>
      'आदेश में 77 मंडलों के नाम हैं। ज़िलों के नाम वैसे ही हैं जैसे 2019 में लिखे थे; उसके बाद ज़िले बदल गए हैं। मंडल देखने के लिए ज़िले पर टैप करें।';

  @override
  String rationMandalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मंडल',
      one: '1 मंडल',
    );
    return '$_temp0';
  }

  @override
  String get rationMandalNote =>
      'अगर आपका मंडल सूची में नहीं है, तब भी आपके आंगनवाड़ी केंद्र से खाना मिल सकता है। अपनी आंगनवाड़ी कार्यकर्ता से पूछें।';

  @override
  String get rationMyHeading => 'मेरा रिकॉर्ड';

  @override
  String get rationMyHint =>
      'गर्भावस्था के उन महीनों पर टिक करें जब आपको राशन मिला। यह सिर्फ़ आपका अपना नोट है।';

  @override
  String rationMonth(int n) {
    return 'महीना $n';
  }

  @override
  String get rationClearTicks => 'टिक हटाएँ';

  @override
  String get rationSaveFailed => 'सेव नहीं हो सका। कुछ भी नहीं बदला।';

  @override
  String get rationUnreadable =>
      'सेव किए हुए आपके टिक पढ़े नहीं जा सके। उन्हें सुरक्षित रखने के लिए बदलाव बंद कर दिए गए हैं।';

  @override
  String get rationContactHeading => 'मेरी आंगनवाड़ी कार्यकर्ता';

  @override
  String get rationContactNone =>
      'आंगनवाड़ी कार्यकर्ता का नंबर अभी सेव नहीं है।';

  @override
  String get rationContactAdd => 'आंगनवाड़ी कार्यकर्ता का नंबर जोड़ें';

  @override
  String get rationFindHeading => 'आंगनवाड़ी केंद्र खोजें';

  @override
  String get rationFindBody =>
      'हमारे पास केंद्रों की ऐसी सूची नहीं है जिसे दिखाने की हमें अनुमति हो। आपका सबसे नज़दीकी केंद्र कौन-सा है, यह आपकी आंगनवाड़ी कार्यकर्ता या आशा बता सकती हैं। आंध्र प्रदेश में ज़िला, प्रोजेक्ट और सेक्टर के हिसाब से ऑनलाइन खोज भी है।';

  @override
  String get rationFindLink => 'आधिकारिक खोज खोलें';

  @override
  String get rationLinkFailed => 'लिंक नहीं खुल सका।';

  @override
  String get rationApSourceBody =>
      'आंध्र प्रदेश महिला विकास एवं बाल कल्याण विभाग, सक्षम आंगनवाड़ी और पोषण 2.0 का पेज, 14 नवंबर 2026 को पढ़ा गया। इस पेज पर तारीख़ नहीं है। इसमें गर्भवती महिलाओं और स्तनपान कराने वाली माताओं के लिए घर ले जाने वाले मासिक राशन की सूची है।';

  @override
  String get rationApMonthly =>
      'हर महीने: चावल 3 किलो, दाल 1 किलो, तेल 500 मि.ली., 25 अंडे';

  @override
  String get rationApMilk => 'दूध: महीने में 5 लीटर';

  @override
  String get rationApKitNon =>
      'ग़ैर-आदिवासी इलाक़ों में पोषण किट: चिवड़ा 1 किलो, रागी का आटा 2 किलो, गुड़ 250 ग्राम, मूँगफली की चिक्की 250 ग्राम, सूखे खजूर 250 ग्राम';

  @override
  String get rationApKitTribal =>
      'आदिवासी इलाक़ों में पोषण किट: मल्टीग्रेन आटा 2 किलो, रागी का आटा 1 किलो, गुड़ 500 ग्राम, मूँगफली की चिक्की 500 ग्राम, सूखे खजूर 500 ग्राम';

  @override
  String get rationApWhen =>
      'पेज के अनुसार राशन महीने में दो बार, हो सके तो पहले और तीसरे शुक्रवार को, दिया जाता है, और महीने में लगभग 25 दिन अतिरिक्त पोषण दिया जाता है।';

  @override
  String get rationOlderHeading => 'एक पुराना आदेश (2019, कुछ आदिवासी मंडल)';

  @override
  String get rationOlderNote =>
      'यह 2019 का आदेश 77 नामित आदिवासी मंडलों के लिए लिखा गया था। हम यह पक्का नहीं कर पाए कि यह आज भी लागू है, और ऊपर का मौजूदा पेज इसे दोहराता नहीं है।';

  @override
  String get rationStateHeading => 'कौन-सा राज्य?';

  @override
  String get rationStateAp => 'आंध्र प्रदेश';

  @override
  String get rationStateTs => 'तेलंगाना';

  @override
  String get rationChooseState =>
      'अपना राज्य चुनें, फिर देखें कि उसका आधिकारिक स्रोत क्या कहता है।';

  @override
  String get rationTsSourceBody =>
      'तेलंगाना सरकार, महिला विकास एवं बाल कल्याण विभाग, आरोग्यलक्ष्मी कार्यक्रम का पेज (गर्भवती और स्तनपान कराने वाली माताओं के लिए एक पूरा भोजन), 13 नवंबर 2026 को पढ़ा गया। इस पेज पर तारीख़ नहीं है, इसलिए हम पक्का नहीं कर पाए कि आज भी यही खाना है।';

  @override
  String get rationTsHot =>
      'आंगनवाड़ी केंद्र में गरम पका हुआ भोजन, महीने में 25 दिन: चावल 150 ग्राम, दाल 30 ग्राम, तेल 16 ग्राम, सब्ज़ी 50 ग्राम, मसालों के साथ';

  @override
  String get rationTsEgg =>
      'हर दिन 1 अंडा: महीने में 30 अंडे, जिनमें से 25 केंद्र पर दिए जाते हैं';

  @override
  String get rationTsMilk =>
      'हर दिन 200 मि.ली. दूध: 25 दिन दूध, और बाकी 5 दिन दही के रूप में';

  @override
  String get rationTsAtCentre =>
      'पेज के अनुसार भोजन आंगनवाड़ी केंद्र पर ही खाया जाता है, घर नहीं ले जाया जाता।';

  @override
  String get rationTsCoverage =>
      'पेज के अनुसार 2015 के बाद यह कार्यक्रम राज्य की सभी 149 बाल विकास परियोजनाओं तक पहुँच गया। आपके केंद्र पर भोजन मिलता है या नहीं, यह अपनी आंगनवाड़ी कार्यकर्ता से पूछें।';

  @override
  String get rationTsEnrol =>
      'पेज के अनुसार आंगनवाड़ी केंद्र में दर्ज गर्भवती और स्तनपान कराने वाली महिलाओं को भोजन मिलता है। नाम कैसे दर्ज कराएँ, यह अपनी आंगनवाड़ी कार्यकर्ता या आशा से पूछें।';

  @override
  String get finderDistrict => 'ज़िला';

  @override
  String get finderProject => 'आईसीडीएस परियोजना';

  @override
  String get finderSector => 'सेक्टर';

  @override
  String get finderChoose => 'चुनें';

  @override
  String get finderPickDistrict => 'पहले ज़िला चुनें।';

  @override
  String get finderPickProject => 'अब परियोजना चुनें।';

  @override
  String get finderPickSector => 'अब सेक्टर चुनें।';

  @override
  String finderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count केंद्र सूची में हैं',
      one: '1 केंद्र सूची में है',
    );
    return '$_temp0';
  }

  @override
  String finderCentre(String name, String id) {
    return '$name (कोड $id)';
  }

  @override
  String finderSource(String month) {
    return 'केंद्रों के नाम: तेलंगाना महिला विकास एवं बाल कल्याण विभाग, ओपन डेटा तेलंगाना के ज़रिए (गवर्नमेंट ओपन डेटा लाइसेंस - इंडिया), $month की रिपोर्ट। यह सूची पुरानी या अधूरी हो सकती है, और इसमें दूरी नहीं बताई गई है।';
  }

  @override
  String get finderLoadFailed => 'इस फ़ोन पर केंद्रों की सूची लोड नहीं हो सकी।';

  @override
  String get rationTsFindBody =>
      'अपना ज़िला, परियोजना और सेक्टर चुनें, तो वहाँ सूची में दिए आंगनवाड़ी केंद्र दिखेंगे। आपके सबसे नज़दीक कौन-सा है, यह आपकी आंगनवाड़ी कार्यकर्ता या आशा पक्का कर सकती हैं।';
}
