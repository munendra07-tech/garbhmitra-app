import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_te.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('te'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'GarbhMitra'**
  String get appTitle;

  /// No description provided for @homeMotto.
  ///
  /// In en, this message translates to:
  /// **'Use what you have. Do what you can. Stay safe.'**
  String get homeMotto;

  /// No description provided for @homeDemoNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo version. Content here is placeholder only and is not medical advice. Always follow your doctor\'s instructions.'**
  String get homeDemoNotice;

  /// No description provided for @homeTileTimeline.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy Timeline'**
  String get homeTileTimeline;

  /// No description provided for @homeTileAppointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get homeTileAppointments;

  /// No description provided for @homeTileFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get homeTileFood;

  /// No description provided for @homeTileMedication.
  ///
  /// In en, this message translates to:
  /// **'Medication List'**
  String get homeTileMedication;

  /// No description provided for @homeTileLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get homeTileLearn;

  /// No description provided for @homeTileWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warning Signs'**
  String get homeTileWarnings;

  /// No description provided for @homeTileMyData.
  ///
  /// In en, this message translates to:
  /// **'My data'**
  String get homeTileMyData;

  /// No description provided for @homeTileAbout.
  ///
  /// In en, this message translates to:
  /// **'About and privacy'**
  String get homeTileAbout;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeHeroImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A pregnant woman resting on a garden bench'**
  String get homeHeroImageLabel;

  /// No description provided for @homeWellbeingHeading.
  ///
  /// In en, this message translates to:
  /// **'Daily wellbeing'**
  String get homeWellbeingHeading;

  /// No description provided for @wellWaterTitle.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get wellWaterTitle;

  /// No description provided for @wellWaterBody.
  ///
  /// In en, this message translates to:
  /// **'Set a gentle reminder to have some water.'**
  String get wellWaterBody;

  /// No description provided for @wellWaterImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A pregnant woman drinking a glass of water'**
  String get wellWaterImageLabel;

  /// No description provided for @wellRestTitle.
  ///
  /// In en, this message translates to:
  /// **'Rest and breaks'**
  String get wellRestTitle;

  /// No description provided for @wellRestBody.
  ///
  /// In en, this message translates to:
  /// **'Set a reminder to take a short break.'**
  String get wellRestBody;

  /// No description provided for @wellRestImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A pregnant woman resting on a sofa'**
  String get wellRestImageLabel;

  /// No description provided for @wellWalkTitle.
  ///
  /// In en, this message translates to:
  /// **'Gentle movement'**
  String get wellWalkTitle;

  /// No description provided for @wellWalkBody.
  ///
  /// In en, this message translates to:
  /// **'Read about staying active. Draft, not yet reviewed by a doctor.'**
  String get wellWalkBody;

  /// No description provided for @wellWalkImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A pregnant woman walking slowly in a garden'**
  String get wellWalkImageLabel;

  /// No description provided for @homeJourneyHeading.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get homeJourneyHeading;

  /// No description provided for @journeyBody.
  ///
  /// In en, this message translates to:
  /// **'A growing plant marks how far along you are. It is only a friendly picture, not a measure of your baby.'**
  String get journeyBody;

  /// No description provided for @journeySeedImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A seed sprouting in soil'**
  String get journeySeedImageLabel;

  /// No description provided for @journeySproutImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A young green plant growing'**
  String get journeySproutImageLabel;

  /// No description provided for @journeyBloomImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A plant with a pink flower in bloom'**
  String get journeyBloomImageLabel;

  /// No description provided for @careAppointmentsImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A desk calendar with a heart'**
  String get careAppointmentsImageLabel;

  /// No description provided for @careQuestionsImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Speech bubbles with a question mark above a book'**
  String get careQuestionsImageLabel;

  /// No description provided for @homeKitchenHeading.
  ///
  /// In en, this message translates to:
  /// **'Indian kitchen'**
  String get homeKitchenHeading;

  /// No description provided for @homeKitchenHint.
  ///
  /// In en, this message translates to:
  /// **'Tap a dish to tick the foods you have at home and see simple meal ideas.'**
  String get homeKitchenHint;

  /// No description provided for @kitchenDalChawal.
  ///
  /// In en, this message translates to:
  /// **'Dal and rice'**
  String get kitchenDalChawal;

  /// No description provided for @kitchenDalChawalImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A plate of rice with a bowl of dal'**
  String get kitchenDalChawalImageLabel;

  /// No description provided for @kitchenRotiSabzi.
  ///
  /// In en, this message translates to:
  /// **'Roti and sabzi'**
  String get kitchenRotiSabzi;

  /// No description provided for @kitchenRotiSabziImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Rotis with a bowl of vegetable sabzi'**
  String get kitchenRotiSabziImageLabel;

  /// No description provided for @kitchenMillets.
  ///
  /// In en, this message translates to:
  /// **'Millets'**
  String get kitchenMillets;

  /// No description provided for @kitchenMilletsImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A bowl of cooked millets with vegetables'**
  String get kitchenMilletsImageLabel;

  /// No description provided for @kitchenFruitCurd.
  ///
  /// In en, this message translates to:
  /// **'Fruit and curd'**
  String get kitchenFruitCurd;

  /// No description provided for @kitchenFruitCurdImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A bowl of curd with an apple and bananas'**
  String get kitchenFruitCurdImageLabel;

  /// No description provided for @moreLearnImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A pregnant woman reading on a garden swing'**
  String get moreLearnImageLabel;

  /// No description provided for @moreMyDataImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A pregnant woman looking at her phone'**
  String get moreMyDataImageLabel;

  /// No description provided for @moreAboutImageLabel.
  ///
  /// In en, this message translates to:
  /// **'A pregnant woman sharing tea with her family'**
  String get moreAboutImageLabel;

  /// No description provided for @homeAddDateTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your pregnancy date'**
  String get homeAddDateTitle;

  /// No description provided for @homeAddDateBody.
  ///
  /// In en, this message translates to:
  /// **'See your week and estimated due date.'**
  String get homeAddDateBody;

  /// No description provided for @homeDateCheck.
  ///
  /// In en, this message translates to:
  /// **'Please check your saved pregnancy date.'**
  String get homeDateCheck;

  /// No description provided for @homeWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Week {week}'**
  String homeWeekTitle(int week);

  /// No description provided for @homeWeekDetail.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{1 week} other{{weeks} weeks}} and {days, plural, =1{1 day} other{{days} days}}'**
  String homeWeekDetail(int weeks, int days);

  /// No description provided for @homeDueAround.
  ///
  /// In en, this message translates to:
  /// **'Due around {date}'**
  String homeDueAround(String date);

  /// No description provided for @homeEstimateOnly.
  ///
  /// In en, this message translates to:
  /// **'Estimate only. Follow your doctor\'s date.'**
  String get homeEstimateOnly;

  /// No description provided for @homeTodayHeading.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get homeTodayHeading;

  /// No description provided for @homeNextCheckup.
  ///
  /// In en, this message translates to:
  /// **'Next check-up'**
  String get homeNextCheckup;

  /// No description provided for @homeNoCheckup.
  ///
  /// In en, this message translates to:
  /// **'None added yet'**
  String get homeNoCheckup;

  /// No description provided for @homeNextReminder.
  ///
  /// In en, this message translates to:
  /// **'Next reminder'**
  String get homeNextReminder;

  /// No description provided for @homeNoReminder.
  ///
  /// In en, this message translates to:
  /// **'None switched on'**
  String get homeNoReminder;

  /// No description provided for @homeWhenToday.
  ///
  /// In en, this message translates to:
  /// **'Today, {time}'**
  String homeWhenToday(String time);

  /// No description provided for @homeWhenTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, {time}'**
  String homeWhenTomorrow(String time);

  /// No description provided for @homeCareHeading.
  ///
  /// In en, this message translates to:
  /// **'Your care'**
  String get homeCareHeading;

  /// No description provided for @homeMoreHeading.
  ///
  /// In en, this message translates to:
  /// **'Learn and more'**
  String get homeMoreHeading;

  /// No description provided for @homeWarningsHint.
  ///
  /// In en, this message translates to:
  /// **'Know when to get help. Emergency: {number}'**
  String homeWarningsHint(String number);

  /// No description provided for @homeTilePersonal.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get homeTilePersonal;

  /// No description provided for @homeTileQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions for my doctor'**
  String get homeTileQuestions;

  /// No description provided for @questionsNotice.
  ///
  /// In en, this message translates to:
  /// **'Write down questions as you think of them, and take this list to your next check-up. This app does not answer medical questions.'**
  String get questionsNotice;

  /// No description provided for @questionsNone.
  ///
  /// In en, this message translates to:
  /// **'No questions yet. Tap \"Add question\" to write one.'**
  String get questionsNone;

  /// No description provided for @questionsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add question'**
  String get questionsAdd;

  /// No description provided for @questionsAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get questionsAddTitle;

  /// No description provided for @questionsHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Is this back pain normal?'**
  String get questionsHint;

  /// No description provided for @questionsToAsk.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing left to ask} =1{1 question to ask} other{{count} questions to ask}}'**
  String questionsToAsk(int count);

  /// No description provided for @questionsAsked.
  ///
  /// In en, this message translates to:
  /// **'Already asked'**
  String get questionsAsked;

  /// No description provided for @questionsClearAsked.
  ///
  /// In en, this message translates to:
  /// **'Remove asked'**
  String get questionsClearAsked;

  /// No description provided for @questionsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your questions were not changed.'**
  String get questionsSaveFailed;

  /// No description provided for @questionsUnreadableLocked.
  ///
  /// In en, this message translates to:
  /// **'Some saved questions could not be read. To keep them safe, changes are turned off.'**
  String get questionsUnreadableLocked;

  /// No description provided for @questionsClearUnreadableBody.
  ///
  /// In en, this message translates to:
  /// **'Some saved questions could not be read. Clearing removes all saved questions from this phone. This cannot be undone.'**
  String get questionsClearUnreadableBody;

  /// No description provided for @myDataQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No questions} =1{1 question} other{{count} questions}}'**
  String myDataQuestionCount(int count);

  /// No description provided for @personalNotice.
  ///
  /// In en, this message translates to:
  /// **'Reminders you set for yourself, for example to drink water or take a short break. If your doctor has told you to limit fluids or activity, follow your doctor\'s advice. Reminders can be delayed or missed, so do not rely on them alone.'**
  String get personalNotice;

  /// No description provided for @personalNone.
  ///
  /// In en, this message translates to:
  /// **'No daily reminders yet. Tap \"Add reminder\" to add one.'**
  String get personalNone;

  /// No description provided for @personalAdd.
  ///
  /// In en, this message translates to:
  /// **'Add reminder'**
  String get personalAdd;

  /// No description provided for @personalChooseKind.
  ///
  /// In en, this message translates to:
  /// **'What should it remind you about?'**
  String get personalChooseKind;

  /// No description provided for @personalKindWater.
  ///
  /// In en, this message translates to:
  /// **'Drink water'**
  String get personalKindWater;

  /// No description provided for @personalKindBreak.
  ///
  /// In en, this message translates to:
  /// **'Take a short break'**
  String get personalKindBreak;

  /// No description provided for @personalKindWalk.
  ///
  /// In en, this message translates to:
  /// **'A short walk'**
  String get personalKindWalk;

  /// No description provided for @personalKindCustom.
  ///
  /// In en, this message translates to:
  /// **'Something else (your own words)'**
  String get personalKindCustom;

  /// No description provided for @personalCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Your reminder'**
  String get personalCustomTitle;

  /// No description provided for @personalCustomHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Stretch my legs'**
  String get personalCustomHint;

  /// No description provided for @personalNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'GarbhMitra reminder'**
  String get personalNotificationTitle;

  /// No description provided for @personalBodyWater.
  ///
  /// In en, this message translates to:
  /// **'A reminder you set: have some water.'**
  String get personalBodyWater;

  /// No description provided for @personalBodyBreak.
  ///
  /// In en, this message translates to:
  /// **'A reminder you set: take a short break.'**
  String get personalBodyBreak;

  /// No description provided for @personalBodyWalk.
  ///
  /// In en, this message translates to:
  /// **'A reminder you set: a short walk.'**
  String get personalBodyWalk;

  /// No description provided for @personalBodyCustom.
  ///
  /// In en, this message translates to:
  /// **'A reminder you set: {label}'**
  String personalBodyCustom(String label);

  /// No description provided for @personalSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your reminders were not changed.'**
  String get personalSaveFailed;

  /// No description provided for @personalSetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not set this reminder. Nothing was saved.'**
  String get personalSetFailed;

  /// No description provided for @personalUnreadableLocked.
  ///
  /// In en, this message translates to:
  /// **'Some saved reminders could not be read. To keep them safe, changes are turned off.'**
  String get personalUnreadableLocked;

  /// No description provided for @personalClearUnreadableBody.
  ///
  /// In en, this message translates to:
  /// **'Some saved daily reminders could not be read. Clearing removes all daily reminders from this phone. This cannot be undone.'**
  String get personalClearUnreadableBody;

  /// No description provided for @myDataPersonalReminders.
  ///
  /// In en, this message translates to:
  /// **'Daily reminders'**
  String get myDataPersonalReminders;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About and privacy'**
  String get aboutTitle;

  /// No description provided for @aboutWhatHeading.
  ///
  /// In en, this message translates to:
  /// **'What GarbhMitra is'**
  String get aboutWhatHeading;

  /// No description provided for @aboutWhatBody.
  ///
  /// In en, this message translates to:
  /// **'GarbhMitra helps you keep track of your pregnancy dates, appointments, medicines your doctor gave you, and foods you have at home. It also shows general information.'**
  String get aboutWhatBody;

  /// No description provided for @aboutNotHeading.
  ///
  /// In en, this message translates to:
  /// **'What it is not'**
  String get aboutNotHeading;

  /// No description provided for @aboutNotBody.
  ///
  /// In en, this message translates to:
  /// **'It is not a doctor and does not replace your check-ups. It does not diagnose, prescribe or change any treatment. Always follow your doctor, nurse or ASHA worker.'**
  String get aboutNotBody;

  /// No description provided for @aboutSavedHeading.
  ///
  /// In en, this message translates to:
  /// **'What is saved, and where'**
  String get aboutSavedHeading;

  /// No description provided for @aboutSavedBody.
  ///
  /// In en, this message translates to:
  /// **'Only what you type or tick: your pregnancy date, food ticks, medicines, reminders, appointments and questions. It is saved only on this phone. GarbhMitra has no account and does not send your information anywhere. If you use Save a copy (in My data), the file goes only where you choose to save it. Anyone who can open this phone may be able to see your information.'**
  String get aboutSavedBody;

  /// No description provided for @aboutDeleteHeading.
  ///
  /// In en, this message translates to:
  /// **'How to delete it'**
  String get aboutDeleteHeading;

  /// No description provided for @aboutDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'Open My data to see everything that is saved and delete all of it. Uninstalling the app also removes it.'**
  String get aboutDeleteBody;

  /// No description provided for @aboutOpenMyData.
  ///
  /// In en, this message translates to:
  /// **'Open My data'**
  String get aboutOpenMyData;

  /// No description provided for @aboutEmergency.
  ///
  /// In en, this message translates to:
  /// **'In an emergency, do not wait for this app. Call {number} or go to the nearest hospital.'**
  String aboutEmergency(String number);

  /// No description provided for @aboutDraftStatus.
  ///
  /// In en, this message translates to:
  /// **'Demo version. Most information in this app is draft and has not yet been reviewed by a doctor.'**
  String get aboutDraftStatus;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get commonAdd;

  /// No description provided for @commonClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// No description provided for @commonChooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get commonChooseDate;

  /// No description provided for @commonChooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose time'**
  String get commonChooseTime;

  /// No description provided for @commonClearUnreadableTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear unreadable data?'**
  String get commonClearUnreadableTitle;

  /// No description provided for @commonClearUnreadableButton.
  ///
  /// In en, this message translates to:
  /// **'Clear unreadable data'**
  String get commonClearUnreadableButton;

  /// No description provided for @commonClearFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not clear the data.'**
  String get commonClearFailed;

  /// No description provided for @commonEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get commonEdit;

  /// No description provided for @commonDraftNotReviewed.
  ///
  /// In en, this message translates to:
  /// **'DRAFT: not yet reviewed by a doctor'**
  String get commonDraftNotReviewed;

  /// No description provided for @commonSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String commonSource(String source);

  /// No description provided for @commonReviewedBy.
  ///
  /// In en, this message translates to:
  /// **'Reviewed by {name} on {date}'**
  String commonReviewedBy(String name, String date);

  /// No description provided for @timelineDateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which date do you have?'**
  String get timelineDateQuestion;

  /// No description provided for @timelineKindLmp.
  ///
  /// In en, this message translates to:
  /// **'Last period date'**
  String get timelineKindLmp;

  /// No description provided for @timelineKindDue.
  ///
  /// In en, this message translates to:
  /// **'Due date (scan)'**
  String get timelineKindDue;

  /// No description provided for @timelineUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Your saved date could not be read. Please choose it again.'**
  String get timelineUnreadable;

  /// No description provided for @timelineDateChosen.
  ///
  /// In en, this message translates to:
  /// **'Date chosen: {date}'**
  String timelineDateChosen(String date);

  /// No description provided for @timelineSavedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Your date is saved only on this phone.'**
  String get timelineSavedOnPhone;

  /// No description provided for @timelineRemoveButton.
  ///
  /// In en, this message translates to:
  /// **'Remove saved date'**
  String get timelineRemoveButton;

  /// No description provided for @timelineRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove saved date?'**
  String get timelineRemoveTitle;

  /// No description provided for @timelineRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your pregnancy date from this phone. You can enter it again at any time.'**
  String get timelineRemoveBody;

  /// No description provided for @timelineRemoveAction.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get timelineRemoveAction;

  /// No description provided for @timelineRemoveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the date.'**
  String get timelineRemoveFailed;

  /// No description provided for @timelineSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the date on this phone.'**
  String get timelineSaveFailed;

  /// No description provided for @timelineEstimateNotice.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate only. If your doctor has given you a different date, for example from a scan, follow your doctor\'s date. Demo version, not medical advice.'**
  String get timelineEstimateNotice;

  /// No description provided for @timelineFutureDate.
  ///
  /// In en, this message translates to:
  /// **'This date is in the future. Please check the date, or ask your doctor to confirm it.'**
  String get timelineFutureDate;

  /// No description provided for @timelineTooLongAgo.
  ///
  /// In en, this message translates to:
  /// **'This date looks too long ago to calculate reliably. Please check it with your doctor.'**
  String get timelineTooLongAgo;

  /// No description provided for @timelineProgress.
  ///
  /// In en, this message translates to:
  /// **'You are about {weeks} weeks and {days} days pregnant.\nEstimated due date: {dueDate}'**
  String timelineProgress(int weeks, int days, String dueDate);

  /// No description provided for @timelineWeekNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Information for this week is not available yet.'**
  String get timelineWeekNotAvailable;

  /// No description provided for @learnDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'DRAFT: these topics have not yet been reviewed by a doctor. Some are still placeholders.'**
  String get learnDraftNotice;

  /// No description provided for @learnGeneralInfo.
  ///
  /// In en, this message translates to:
  /// **'This is general information only. Always follow your doctor\'s advice.'**
  String get learnGeneralInfo;

  /// No description provided for @learnPointSources.
  ///
  /// In en, this message translates to:
  /// **'Sources: {numbers}'**
  String learnPointSources(String numbers);

  /// No description provided for @learnSourcesHeading.
  ///
  /// In en, this message translates to:
  /// **'Where this comes from'**
  String get learnSourcesHeading;

  /// No description provided for @learnSourceLine.
  ///
  /// In en, this message translates to:
  /// **'{number}. {name} (checked {date})'**
  String learnSourceLine(int number, String name, String date);

  /// No description provided for @learnReworded.
  ///
  /// In en, this message translates to:
  /// **'Written in GarbhMitra\'s own words from the sources above. Not endorsed by them.'**
  String get learnReworded;

  /// No description provided for @readAloudStart.
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get readAloudStart;

  /// No description provided for @readAloudStop.
  ///
  /// In en, this message translates to:
  /// **'Stop reading'**
  String get readAloudStop;

  /// No description provided for @readAloudUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Read aloud is not available on this phone. You can add a voice in the phone\'s Settings, under text-to-speech.'**
  String get readAloudUnavailable;

  /// No description provided for @learnOglAttribution.
  ///
  /// In en, this message translates to:
  /// **'Contains public sector information licensed under the Open Government Licence v3.0.'**
  String get learnOglAttribution;

  /// No description provided for @warnGetHelp.
  ///
  /// In en, this message translates to:
  /// **'Get help now'**
  String get warnGetHelp;

  /// No description provided for @warnEmergencyNumber.
  ///
  /// In en, this message translates to:
  /// **'Emergency number: {number} (please also save your local hospital and ambulance numbers)'**
  String warnEmergencyNumber(String number);

  /// No description provided for @warnCannotDetect.
  ///
  /// In en, this message translates to:
  /// **'This app cannot detect emergencies. Do not wait for the app. Trust your own judgement and get help.'**
  String get warnCannotDetect;

  /// No description provided for @medReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Medicine reminder'**
  String get medReminderTitle;

  /// No description provided for @medReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Time to check your medicine list: {name}. Follow your prescription.'**
  String medReminderBody(String name);

  /// No description provided for @medReminderBodyNoName.
  ///
  /// In en, this message translates to:
  /// **'Time to check your medicine list. Follow your prescription.'**
  String get medReminderBodyNoName;

  /// No description provided for @medSafetyNotice.
  ///
  /// In en, this message translates to:
  /// **'This list only records what you entered. It does not check safety. Do not start, stop or change any medicine without asking your doctor.'**
  String get medSafetyNotice;

  /// No description provided for @medRemindersNotice.
  ///
  /// In en, this message translates to:
  /// **'Reminders only repeat the times you choose, and they say nothing about doses. They can be delayed or missed, for example by your phone\'s battery settings. Do not rely on them alone.'**
  String get medRemindersNotice;

  /// No description provided for @medUnreadableLocked.
  ///
  /// In en, this message translates to:
  /// **'Some saved information could not be read. Changes are switched off so nothing is lost by mistake. Please check your prescription for the real instructions.'**
  String get medUnreadableLocked;

  /// No description provided for @medClearUnreadableBody.
  ///
  /// In en, this message translates to:
  /// **'Some saved information could not be read. Clearing removes all saved medicines and reminders from this phone. This cannot be undone.'**
  String get medClearUnreadableBody;

  /// No description provided for @medNone.
  ///
  /// In en, this message translates to:
  /// **'No medicines recorded yet.'**
  String get medNone;

  /// No description provided for @medAddMedicine.
  ///
  /// In en, this message translates to:
  /// **'Add medicine'**
  String get medAddMedicine;

  /// No description provided for @medEditMedicine.
  ///
  /// In en, this message translates to:
  /// **'Edit medicine'**
  String get medEditMedicine;

  /// No description provided for @medSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your list was not changed.'**
  String get medSaveFailed;

  /// No description provided for @medReminderSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the reminder. Nothing was changed.'**
  String get medReminderSaveFailed;

  /// No description provided for @medDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this medicine?'**
  String get medDeleteTitle;

  /// No description provided for @medDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes \"{name}\" and its reminders from this phone. It does not change your treatment. Ask your doctor before stopping any medicine.'**
  String medDeleteBody(String name);

  /// No description provided for @medReminderDuplicate.
  ///
  /// In en, this message translates to:
  /// **'You already have a reminder at that time.'**
  String get medReminderDuplicate;

  /// No description provided for @medNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for this app. Please allow them in your phone settings to use reminders.'**
  String get medNotificationsOff;

  /// No description provided for @medReminderSetFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not set this reminder. Nothing was saved.'**
  String get medReminderSetFailed;

  /// No description provided for @medReminderTurnOnFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not turn this reminder on.'**
  String get medReminderTurnOnFailed;

  /// No description provided for @medRemindersHeading.
  ///
  /// In en, this message translates to:
  /// **'Reminders you set'**
  String get medRemindersHeading;

  /// No description provided for @medNoReminders.
  ///
  /// In en, this message translates to:
  /// **'No reminders yet.'**
  String get medNoReminders;

  /// No description provided for @medDeleteReminder.
  ///
  /// In en, this message translates to:
  /// **'Delete reminder'**
  String get medDeleteReminder;

  /// No description provided for @medAddReminder.
  ///
  /// In en, this message translates to:
  /// **'Add reminder time'**
  String get medAddReminder;

  /// No description provided for @medAsWritten.
  ///
  /// In en, this message translates to:
  /// **'As written:'**
  String get medAsWritten;

  /// No description provided for @medReasonLine.
  ///
  /// In en, this message translates to:
  /// **'Reason (told by doctor): {reason}'**
  String medReasonLine(String reason);

  /// No description provided for @medPrescribedByLine.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by: {name}'**
  String medPrescribedByLine(String name);

  /// No description provided for @medNotChecked.
  ///
  /// In en, this message translates to:
  /// **'Not yet marked as checked with doctor'**
  String get medNotChecked;

  /// No description provided for @medLastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked with doctor: {date}'**
  String medLastChecked(String date);

  /// No description provided for @medSourceShortPrescription.
  ///
  /// In en, this message translates to:
  /// **'Copied from prescription'**
  String get medSourceShortPrescription;

  /// No description provided for @medSourceShortDoctor.
  ///
  /// In en, this message translates to:
  /// **'Told by doctor'**
  String get medSourceShortDoctor;

  /// No description provided for @medSourcePrescription.
  ///
  /// In en, this message translates to:
  /// **'Copied from my prescription'**
  String get medSourcePrescription;

  /// No description provided for @medSourceDoctor.
  ///
  /// In en, this message translates to:
  /// **'Told to me by my doctor'**
  String get medSourceDoctor;

  /// No description provided for @medSourceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get medSourceOther;

  /// No description provided for @medFormNotice.
  ///
  /// In en, this message translates to:
  /// **'Type exactly what is written on your prescription. This app only records it. It does not check or change anything.'**
  String get medFormNotice;

  /// No description provided for @medFieldName.
  ///
  /// In en, this message translates to:
  /// **'Medicine name'**
  String get medFieldName;

  /// No description provided for @medFieldNameHelp.
  ///
  /// In en, this message translates to:
  /// **'Name only. Put the dose in the instructions box.'**
  String get medFieldNameHelp;

  /// No description provided for @medFieldInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions exactly as written on prescription'**
  String get medFieldInstructions;

  /// No description provided for @medFieldReason.
  ///
  /// In en, this message translates to:
  /// **'Why prescribed (only if your doctor told you)'**
  String get medFieldReason;

  /// No description provided for @medFieldPrescribedBy.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by (optional)'**
  String get medFieldPrescribedBy;

  /// No description provided for @medFieldSource.
  ///
  /// In en, this message translates to:
  /// **'Where did this information come from?'**
  String get medFieldSource;

  /// No description provided for @medFieldChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked with my doctor (optional)'**
  String get medFieldChecked;

  /// No description provided for @medClearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get medClearDate;

  /// No description provided for @medErrorName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the medicine name.'**
  String get medErrorName;

  /// No description provided for @medErrorInstructions.
  ///
  /// In en, this message translates to:
  /// **'Please enter the instructions exactly as written on your prescription.'**
  String get medErrorInstructions;

  /// No description provided for @apptReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Appointment reminder'**
  String get apptReminderTitle;

  /// No description provided for @apptReminderBody.
  ///
  /// In en, this message translates to:
  /// **'You have an appointment: {title}, {when}.'**
  String apptReminderBody(String title, String when);

  /// No description provided for @apptReminderBodyNoTitle.
  ///
  /// In en, this message translates to:
  /// **'You have an appointment on {when}.'**
  String apptReminderBodyNoTitle(String when);

  /// No description provided for @apptIntro.
  ///
  /// In en, this message translates to:
  /// **'Write down the appointments your doctor, nurse or ASHA worker gives you. This app does not decide when you need check-ups.'**
  String get apptIntro;

  /// No description provided for @apptUnreadableLocked.
  ///
  /// In en, this message translates to:
  /// **'Some saved appointments could not be read. To keep them safe, changes are turned off.'**
  String get apptUnreadableLocked;

  /// No description provided for @apptClearUnreadableBody.
  ///
  /// In en, this message translates to:
  /// **'Some saved appointments could not be read. Clearing removes all saved appointments and their reminders from this phone. This cannot be undone.'**
  String get apptClearUnreadableBody;

  /// No description provided for @apptUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get apptUpcoming;

  /// No description provided for @apptNoneUpcoming.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments. Tap \"Add\" to add one.'**
  String get apptNoneUpcoming;

  /// No description provided for @apptPast.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get apptPast;

  /// No description provided for @apptNoReminder.
  ///
  /// In en, this message translates to:
  /// **'No reminder'**
  String get apptNoReminder;

  /// No description provided for @apptListReminderDayBefore.
  ///
  /// In en, this message translates to:
  /// **'Reminder 1 day before'**
  String get apptListReminderDayBefore;

  /// No description provided for @apptListReminderHourBefore.
  ///
  /// In en, this message translates to:
  /// **'Reminder 1 hour before'**
  String get apptListReminderHourBefore;

  /// No description provided for @apptReminderDayBefore.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get apptReminderDayBefore;

  /// No description provided for @apptReminderHourBefore.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get apptReminderHourBefore;

  /// No description provided for @apptSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your appointments were not changed.'**
  String get apptSaveFailed;

  /// No description provided for @apptSavedNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Appointment saved. Notifications are off for this app, so no reminder was set.'**
  String get apptSavedNotificationsOff;

  /// No description provided for @apptSavedReminderFailed.
  ///
  /// In en, this message translates to:
  /// **'Appointment saved, but the reminder could not be set.'**
  String get apptSavedReminderFailed;

  /// No description provided for @apptDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this appointment?'**
  String get apptDeleteTitle;

  /// No description provided for @apptDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'This removes \"{title}\" and its reminder from this phone.'**
  String apptDeleteBody(String title);

  /// No description provided for @apptAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add appointment'**
  String get apptAddTitle;

  /// No description provided for @apptEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit appointment'**
  String get apptEditTitle;

  /// No description provided for @apptFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'What is it for?'**
  String get apptFieldTitle;

  /// No description provided for @apptFieldTitleHelp.
  ///
  /// In en, this message translates to:
  /// **'For example: Check-up at PHC, Ultrasound, Blood test'**
  String get apptFieldTitleHelp;

  /// No description provided for @apptFieldPlace.
  ///
  /// In en, this message translates to:
  /// **'Place (optional)'**
  String get apptFieldPlace;

  /// No description provided for @apptFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes or questions to ask (optional)'**
  String get apptFieldNotes;

  /// No description provided for @apptFieldNotesHelp.
  ///
  /// In en, this message translates to:
  /// **'Only shown here. Never shown in a notification.'**
  String get apptFieldNotesHelp;

  /// No description provided for @apptReminderHeading.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get apptReminderHeading;

  /// No description provided for @apptReminderPassed.
  ///
  /// In en, this message translates to:
  /// **'This reminder time has already passed, so no reminder will be set.'**
  String get apptReminderPassed;

  /// No description provided for @apptErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Please enter what the appointment is for.'**
  String get apptErrorTitle;

  /// No description provided for @apptErrorWhen.
  ///
  /// In en, this message translates to:
  /// **'Please choose the date and time.'**
  String get apptErrorWhen;

  /// No description provided for @foodTitle.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get foodTitle;

  /// No description provided for @foodDietQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which describes your diet?'**
  String get foodDietQuestion;

  /// No description provided for @foodDietVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get foodDietVegetarian;

  /// No description provided for @foodDietEggs.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian + egg'**
  String get foodDietEggs;

  /// No description provided for @foodDietNonVeg.
  ///
  /// In en, this message translates to:
  /// **'Non-vegetarian'**
  String get foodDietNonVeg;

  /// No description provided for @foodDietVegan.
  ///
  /// In en, this message translates to:
  /// **'Vegan (no milk)'**
  String get foodDietVegan;

  /// No description provided for @foodGroupGreens.
  ///
  /// In en, this message translates to:
  /// **'Green leafy vegetables'**
  String get foodGroupGreens;

  /// No description provided for @foodGroupNuts.
  ///
  /// In en, this message translates to:
  /// **'Nuts and seeds'**
  String get foodGroupNuts;

  /// No description provided for @foodGroupChicken.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get foodGroupChicken;

  /// No description provided for @foodGroupFish.
  ///
  /// In en, this message translates to:
  /// **'Fish and seafood'**
  String get foodGroupFish;

  /// No description provided for @foodGroupMeat.
  ///
  /// In en, this message translates to:
  /// **'Mutton and other meat'**
  String get foodGroupMeat;

  /// No description provided for @foodGroupAtHome.
  ///
  /// In en, this message translates to:
  /// **'{count} at home'**
  String foodGroupAtHome(int count);

  /// No description provided for @foodNoteSource.
  ///
  /// In en, this message translates to:
  /// **'Source: {source}'**
  String foodNoteSource(String source);

  /// No description provided for @foodListSource.
  ///
  /// In en, this message translates to:
  /// **'Food names from the ICMR-National Institute of Nutrition Indian Food Composition Tables (2017).'**
  String get foodListSource;

  /// No description provided for @foodDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'DRAFT: List of common foods only. Not a recommendation. Not yet reviewed by a dietitian.'**
  String get foodDraftNotice;

  /// No description provided for @foodTickHelp.
  ///
  /// In en, this message translates to:
  /// **'Tick the foods you have at home. Follow your doctor\'s or dietitian\'s advice, especially if you have diabetes, allergies or any other condition.'**
  String get foodTickHelp;

  /// No description provided for @foodAtHomeCount.
  ///
  /// In en, this message translates to:
  /// **'Foods at home: {count}'**
  String foodAtHomeCount(int count);

  /// No description provided for @foodClearTicks.
  ///
  /// In en, this message translates to:
  /// **'Clear ticks'**
  String get foodClearTicks;

  /// No description provided for @foodSavedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Your ticks are saved only on this phone.'**
  String get foodSavedOnPhone;

  /// No description provided for @foodShowMealIdeas.
  ///
  /// In en, this message translates to:
  /// **'Show meal ideas'**
  String get foodShowMealIdeas;

  /// No description provided for @foodGroupGrains.
  ///
  /// In en, this message translates to:
  /// **'Grains and millets'**
  String get foodGroupGrains;

  /// No description provided for @foodGroupPulses.
  ///
  /// In en, this message translates to:
  /// **'Pulses and dals'**
  String get foodGroupPulses;

  /// No description provided for @foodGroupVegetables.
  ///
  /// In en, this message translates to:
  /// **'Other vegetables'**
  String get foodGroupVegetables;

  /// No description provided for @foodGroupFruits.
  ///
  /// In en, this message translates to:
  /// **'Fruits'**
  String get foodGroupFruits;

  /// No description provided for @foodGroupDairy.
  ///
  /// In en, this message translates to:
  /// **'Milk and milk foods'**
  String get foodGroupDairy;

  /// No description provided for @foodGroupEggs.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get foodGroupEggs;

  /// No description provided for @mealTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal ideas'**
  String get mealTitle;

  /// No description provided for @mealDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'DRAFT: Everyday meal ideas only. Not a diet plan and not yet reviewed by a dietitian. If your doctor or dietitian has given you food advice, follow that.'**
  String get mealDraftNotice;

  /// No description provided for @mealReadyHeading.
  ///
  /// In en, this message translates to:
  /// **'You can make these'**
  String get mealReadyHeading;

  /// No description provided for @mealNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No full match yet. Tick more foods you have at home on the previous screen.'**
  String get mealNoMatch;

  /// No description provided for @mealUses.
  ///
  /// In en, this message translates to:
  /// **'Uses: {foods}'**
  String mealUses(String foods);

  /// No description provided for @mealAlmostHeading.
  ///
  /// In en, this message translates to:
  /// **'Needs one more thing'**
  String get mealAlmostHeading;

  /// No description provided for @mealMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing: {food}'**
  String mealMissing(String food);

  /// No description provided for @myDataTitle.
  ///
  /// In en, this message translates to:
  /// **'My data'**
  String get myDataTitle;

  /// No description provided for @myDataIntro.
  ///
  /// In en, this message translates to:
  /// **'Everything below is saved only on this phone. GarbhMitra does not send it anywhere.'**
  String get myDataIntro;

  /// No description provided for @myDataPregnancyDate.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy date'**
  String get myDataPregnancyDate;

  /// No description provided for @myDataMedicines.
  ///
  /// In en, this message translates to:
  /// **'Medicines'**
  String get myDataMedicines;

  /// No description provided for @myDataMedicineReminders.
  ///
  /// In en, this message translates to:
  /// **'Medicine reminders'**
  String get myDataMedicineReminders;

  /// No description provided for @myDataNoneSaved.
  ///
  /// In en, this message translates to:
  /// **'None saved'**
  String get myDataNoneSaved;

  /// No description provided for @myDataLmpOn.
  ///
  /// In en, this message translates to:
  /// **'Last period date: {date}'**
  String myDataLmpOn(String date);

  /// No description provided for @myDataDueOn.
  ///
  /// In en, this message translates to:
  /// **'Due date: {date}'**
  String myDataDueOn(String date);

  /// No description provided for @myDataFoodTicks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No foods ticked} =1{1 food ticked} other{{count} foods ticked}}'**
  String myDataFoodTicks(int count);

  /// No description provided for @myDataMedicineCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No medicines} =1{1 medicine} other{{count} medicines}}'**
  String myDataMedicineCount(int count);

  /// No description provided for @myDataReminderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reminders} =1{1 reminder} other{{count} reminders}}'**
  String myDataReminderCount(int count);

  /// No description provided for @myDataAppointmentCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No appointments} =1{1 appointment} other{{count} appointments}}'**
  String myDataAppointmentCount(int count);

  /// No description provided for @myDataUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Some saved data could not be read: {sections}. Deleting all data also removes it.'**
  String myDataUnreadable(String sections);

  /// No description provided for @myDataChangeHint.
  ///
  /// In en, this message translates to:
  /// **'To change one item, open that section from the home screen.'**
  String get myDataChangeHint;

  /// No description provided for @myDataDeleteButton.
  ///
  /// In en, this message translates to:
  /// **'Delete all my data'**
  String get myDataDeleteButton;

  /// No description provided for @myDataNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved on this phone.'**
  String get myDataNothingSaved;

  /// No description provided for @myDataConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all my data?'**
  String get myDataConfirmTitle;

  /// No description provided for @myDataConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This removes your pregnancy date, food ticks, medicine list, reminders, appointments, questions, birth plan, saved numbers, hospital bag and MCP card photos from this phone, and turns off all reminders. This cannot be undone.\n\nIt does not change your treatment. Keep your paper prescriptions and appointment cards.'**
  String get myDataConfirmBody;

  /// No description provided for @myDataConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Delete everything'**
  String get myDataConfirmAction;

  /// No description provided for @myDataDeleted.
  ///
  /// In en, this message translates to:
  /// **'All your data was deleted.'**
  String get myDataDeleted;

  /// No description provided for @myDataDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete. Please try again.'**
  String get myDataDeleteFailed;

  /// No description provided for @backupHeading.
  ///
  /// In en, this message translates to:
  /// **'Keep a copy of your data'**
  String get backupHeading;

  /// No description provided for @backupIntro.
  ///
  /// In en, this message translates to:
  /// **'Your data is saved only on this phone. If the phone is lost or the app is removed, it is gone. You can save a copy as a file and keep it somewhere safe, for example your own Google Drive or another phone. You can protect the file with a password; without one, keep it private. MCP card photos are not included.'**
  String get backupIntro;

  /// No description provided for @backupSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save a copy'**
  String get backupSaveButton;

  /// No description provided for @backupRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore from a copy'**
  String get backupRestoreButton;

  /// No description provided for @backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Copy saved. Keep the file somewhere safe and private.'**
  String get backupSaved;

  /// No description provided for @backupSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the copy. Please try again.'**
  String get backupSaveFailed;

  /// No description provided for @backupNotBackup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a GarbhMitra copy. Nothing was changed.'**
  String get backupNotBackup;

  /// No description provided for @backupNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This copy was made by a newer version of GarbhMitra. Please update the app first. Nothing was changed.'**
  String get backupNewerVersion;

  /// No description provided for @backupDamaged.
  ///
  /// In en, this message translates to:
  /// **'This copy is damaged and cannot be used. Nothing was changed.'**
  String get backupDamaged;

  /// No description provided for @backupUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'an unknown date'**
  String get backupUnknownDate;

  /// No description provided for @backupConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the data on this phone?'**
  String get backupConfirmTitle;

  /// No description provided for @backupConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Everything saved in GarbhMitra on this phone will be replaced by the copy from {date}.\n\nAll reminders will be switched off. Afterwards, open Medication List, Appointments and Daily reminders and switch on the ones you need.'**
  String backupConfirmBody(String date);

  /// No description provided for @backupConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupConfirmAction;

  /// No description provided for @backupRestored.
  ///
  /// In en, this message translates to:
  /// **'Your copy was restored. Reminders are off: switch on the ones you need.'**
  String get backupRestored;

  /// No description provided for @backupRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not restore the copy. Please try again.'**
  String get backupRestoreFailed;

  /// No description provided for @homeReadyHeading.
  ///
  /// In en, this message translates to:
  /// **'Be ready'**
  String get homeReadyHeading;

  /// No description provided for @homeReadyPlan.
  ///
  /// In en, this message translates to:
  /// **'Birth and emergency plan'**
  String get homeReadyPlan;

  /// No description provided for @homeReadyBag.
  ///
  /// In en, this message translates to:
  /// **'Hospital bag'**
  String get homeReadyBag;

  /// No description provided for @homeReadyMcp.
  ///
  /// In en, this message translates to:
  /// **'MCP card photos'**
  String get homeReadyMcp;

  /// No description provided for @homeReadyFamily.
  ///
  /// In en, this message translates to:
  /// **'Share with family'**
  String get homeReadyFamily;

  /// No description provided for @roleHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital'**
  String get roleHospital;

  /// No description provided for @roleAsha.
  ///
  /// In en, this message translates to:
  /// **'ASHA worker'**
  String get roleAsha;

  /// No description provided for @roleAnm.
  ///
  /// In en, this message translates to:
  /// **'ANM or nurse'**
  String get roleAnm;

  /// No description provided for @roleDoctor.
  ///
  /// In en, this message translates to:
  /// **'Doctor'**
  String get roleDoctor;

  /// No description provided for @roleFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get roleFamily;

  /// No description provided for @roleTransport.
  ///
  /// In en, this message translates to:
  /// **'Vehicle or driver'**
  String get roleTransport;

  /// No description provided for @roleOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get roleOther;

  /// No description provided for @planTitle.
  ///
  /// In en, this message translates to:
  /// **'Birth and emergency plan'**
  String get planTitle;

  /// No description provided for @planIntro.
  ///
  /// In en, this message translates to:
  /// **'Write down your plan now, so you and your family know what to do when labour starts or if there is an emergency. You decide what to write. It is saved only on this phone.'**
  String get planIntro;

  /// No description provided for @planContactsHeading.
  ///
  /// In en, this message translates to:
  /// **'Important numbers'**
  String get planContactsHeading;

  /// No description provided for @planContactsHint.
  ///
  /// In en, this message translates to:
  /// **'Save the numbers of your ASHA worker, ANM, doctor, hospital and family. Tap the phone button to call.'**
  String get planContactsHint;

  /// No description provided for @planNoContacts.
  ///
  /// In en, this message translates to:
  /// **'No numbers saved yet.'**
  String get planNoContacts;

  /// No description provided for @planAddContact.
  ///
  /// In en, this message translates to:
  /// **'Add a number'**
  String get planAddContact;

  /// No description provided for @planEditContact.
  ///
  /// In en, this message translates to:
  /// **'Change number'**
  String get planEditContact;

  /// No description provided for @planContactRole.
  ///
  /// In en, this message translates to:
  /// **'Who is it?'**
  String get planContactRole;

  /// No description provided for @planContactName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get planContactName;

  /// No description provided for @planContactPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get planContactPhone;

  /// No description provided for @planNameMissing.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name.'**
  String get planNameMissing;

  /// No description provided for @planPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Please enter a phone number using digits.'**
  String get planPhoneInvalid;

  /// No description provided for @planCall.
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String planCall(String name);

  /// No description provided for @planCallFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the phone\'s dialler.'**
  String get planCallFailed;

  /// No description provided for @planDeleteContact.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get planDeleteContact;

  /// No description provided for @planDeleteContactConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your numbers?'**
  String planDeleteContactConfirm(String name);

  /// No description provided for @planPlanHeading.
  ///
  /// In en, this message translates to:
  /// **'Your plan'**
  String get planPlanHeading;

  /// No description provided for @planHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital or health centre where you plan to give birth'**
  String get planHospital;

  /// No description provided for @planHospitalAddress.
  ///
  /// In en, this message translates to:
  /// **'Its address, or how to get there'**
  String get planHospitalAddress;

  /// No description provided for @planTransport.
  ///
  /// In en, this message translates to:
  /// **'How you will get there (vehicle, driver, ambulance)'**
  String get planTransport;

  /// No description provided for @planCompanion.
  ///
  /// In en, this message translates to:
  /// **'Who will go with you'**
  String get planCompanion;

  /// No description provided for @planHomeCare.
  ///
  /// In en, this message translates to:
  /// **'Who will look after your home and children'**
  String get planHomeCare;

  /// No description provided for @planOtherNotes.
  ///
  /// In en, this message translates to:
  /// **'Anything else to remember'**
  String get planOtherNotes;

  /// No description provided for @planSave.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get planSave;

  /// No description provided for @planSaved.
  ///
  /// In en, this message translates to:
  /// **'Plan saved.'**
  String get planSaved;

  /// No description provided for @planSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get planSaveFailed;

  /// No description provided for @planSavedOnPhone.
  ///
  /// In en, this message translates to:
  /// **'Saved only on this phone. Keep a paper copy too.'**
  String get planSavedOnPhone;

  /// No description provided for @planUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Some saved plan details could not be read. To keep them safe, changes are turned off.'**
  String get planUnreadable;

  /// No description provided for @warnQuickCall.
  ///
  /// In en, this message translates to:
  /// **'Your saved numbers'**
  String get warnQuickCall;

  /// No description provided for @warnQuickCallNone.
  ///
  /// In en, this message translates to:
  /// **'Save your hospital, ASHA worker or doctor in Birth and emergency plan to call them from here.'**
  String get warnQuickCallNone;

  /// No description provided for @warnOpenPlan.
  ///
  /// In en, this message translates to:
  /// **'Open Birth and emergency plan'**
  String get warnOpenPlan;

  /// No description provided for @bagTitle.
  ///
  /// In en, this message translates to:
  /// **'Hospital bag'**
  String get bagTitle;

  /// No description provided for @bagDraftNotice.
  ///
  /// In en, this message translates to:
  /// **'DRAFT: suggested items, not yet checked by a doctor. Follow what your hospital asks you to bring.'**
  String get bagDraftNotice;

  /// No description provided for @bagIntro.
  ///
  /// In en, this message translates to:
  /// **'Tick things as you pack them. Keep the bag ready near the door in the last weeks.'**
  String get bagIntro;

  /// No description provided for @bagProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} ready'**
  String bagProgress(int done, int total);

  /// No description provided for @bagForYou.
  ///
  /// In en, this message translates to:
  /// **'For you'**
  String get bagForYou;

  /// No description provided for @bagForBaby.
  ///
  /// In en, this message translates to:
  /// **'For the baby'**
  String get bagForBaby;

  /// No description provided for @bagYourItems.
  ///
  /// In en, this message translates to:
  /// **'Your own items'**
  String get bagYourItems;

  /// No description provided for @bagNoCustom.
  ///
  /// In en, this message translates to:
  /// **'Add anything else you want to remember.'**
  String get bagNoCustom;

  /// No description provided for @bagAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get bagAdd;

  /// No description provided for @bagAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an item'**
  String get bagAddTitle;

  /// No description provided for @bagAddHint.
  ///
  /// In en, this message translates to:
  /// **'For example: Shawl'**
  String get bagAddHint;

  /// No description provided for @bagRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get bagRemove;

  /// No description provided for @bagSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Please try again.'**
  String get bagSaveFailed;

  /// No description provided for @bagUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Some saved items could not be read and were left out.'**
  String get bagUnreadable;

  /// No description provided for @mcpTitle.
  ///
  /// In en, this message translates to:
  /// **'MCP card photos'**
  String get mcpTitle;

  /// No description provided for @mcpIntro.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of each filled page of your Mother and Child Protection (MCP) card, so the information is not lost if the card is lost. Keep the paper card too: health workers write in it.'**
  String get mcpIntro;

  /// No description provided for @mcpPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Photos stay only in GarbhMitra on this phone. They are not in Save a copy, and Delete all my data removes them.'**
  String get mcpPrivacy;

  /// No description provided for @mcpTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get mcpTakePhoto;

  /// No description provided for @mcpFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get mcpFromGallery;

  /// No description provided for @mcpNone.
  ///
  /// In en, this message translates to:
  /// **'No photos yet.'**
  String get mcpNone;

  /// No description provided for @mcpAdded.
  ///
  /// In en, this message translates to:
  /// **'Photo saved.'**
  String get mcpAdded;

  /// No description provided for @mcpAddFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the photo. Please try again.'**
  String get mcpAddFailed;

  /// No description provided for @mcpPhotoNumber.
  ///
  /// In en, this message translates to:
  /// **'MCP card photo {number}'**
  String mcpPhotoNumber(int number);

  /// No description provided for @mcpDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete photo'**
  String get mcpDelete;

  /// No description provided for @mcpDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this photo from the phone? This cannot be undone.'**
  String get mcpDeleteConfirm;

  /// No description provided for @mcpDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not delete the photo.'**
  String get mcpDeleteFailed;

  /// No description provided for @familyTitle.
  ///
  /// In en, this message translates to:
  /// **'Share with family'**
  String get familyTitle;

  /// No description provided for @familyIntro.
  ///
  /// In en, this message translates to:
  /// **'Send a short summary to your husband, mother or anyone who supports you. Check it before you send. Medicines and private notes are never included.'**
  String get familyIntro;

  /// No description provided for @familyIncludeDates.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy week and due date'**
  String get familyIncludeDates;

  /// No description provided for @familyIncludeAppointment.
  ///
  /// In en, this message translates to:
  /// **'Next check-up'**
  String get familyIncludeAppointment;

  /// No description provided for @familyIncludePlan.
  ///
  /// In en, this message translates to:
  /// **'Birth plan'**
  String get familyIncludePlan;

  /// No description provided for @familyIncludeContacts.
  ///
  /// In en, this message translates to:
  /// **'Important numbers'**
  String get familyIncludeContacts;

  /// No description provided for @familyPreview.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get familyPreview;

  /// No description provided for @familyShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get familyShareButton;

  /// No description provided for @familyShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open sharing on this phone.'**
  String get familyShareFailed;

  /// No description provided for @familyMessageHeader.
  ///
  /// In en, this message translates to:
  /// **'My pregnancy plan (from GarbhMitra):'**
  String get familyMessageHeader;

  /// No description provided for @familyLineWeek.
  ///
  /// In en, this message translates to:
  /// **'About {weeks} weeks pregnant. Due around {date} (an estimate; the doctor\'s date comes first).'**
  String familyLineWeek(int weeks, String date);

  /// No description provided for @familyLineAppointment.
  ///
  /// In en, this message translates to:
  /// **'Next check-up: {title}, {when}'**
  String familyLineAppointment(String title, String when);

  /// No description provided for @familyLineAppointmentPlace.
  ///
  /// In en, this message translates to:
  /// **'Next check-up: {title}, {when}, at {place}'**
  String familyLineAppointmentPlace(String title, String when, String place);

  /// No description provided for @familyLineHospital.
  ///
  /// In en, this message translates to:
  /// **'Hospital: {text}'**
  String familyLineHospital(String text);

  /// No description provided for @familyLineAddress.
  ///
  /// In en, this message translates to:
  /// **'Address: {text}'**
  String familyLineAddress(String text);

  /// No description provided for @familyLineTransport.
  ///
  /// In en, this message translates to:
  /// **'Getting there: {text}'**
  String familyLineTransport(String text);

  /// No description provided for @familyLineCompanion.
  ///
  /// In en, this message translates to:
  /// **'Going with me: {text}'**
  String familyLineCompanion(String text);

  /// No description provided for @familyLineHomeCare.
  ///
  /// In en, this message translates to:
  /// **'Looking after home: {text}'**
  String familyLineHomeCare(String text);

  /// No description provided for @familyLineOther.
  ///
  /// In en, this message translates to:
  /// **'Also: {text}'**
  String familyLineOther(String text);

  /// No description provided for @familyContactsHeader.
  ///
  /// In en, this message translates to:
  /// **'Important numbers:'**
  String get familyContactsHeader;

  /// No description provided for @familyLineContact.
  ///
  /// In en, this message translates to:
  /// **'{role}: {name}, {phone}'**
  String familyLineContact(String role, String name, String phone);

  /// No description provided for @familyLineEmergency.
  ///
  /// In en, this message translates to:
  /// **'In an emergency, call {number} or go to the nearest hospital.'**
  String familyLineEmergency(String number);

  /// No description provided for @shareAppButton.
  ///
  /// In en, this message translates to:
  /// **'Tell a friend about GarbhMitra'**
  String get shareAppButton;

  /// No description provided for @shareAppText.
  ///
  /// In en, this message translates to:
  /// **'I use GarbhMitra, a free pregnancy companion app made for Indian women. It keeps your information only on your phone.'**
  String get shareAppText;

  /// No description provided for @myDataPlan.
  ///
  /// In en, this message translates to:
  /// **'Birth plan and numbers'**
  String get myDataPlan;

  /// No description provided for @myDataContactCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No numbers} =1{1 number} other{{count} numbers}}'**
  String myDataContactCount(int count);

  /// No description provided for @myDataBag.
  ///
  /// In en, this message translates to:
  /// **'Hospital bag'**
  String get myDataBag;

  /// No description provided for @myDataBagCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing ticked} =1{1 item ticked} other{{count} items ticked}}'**
  String myDataBagCount(int count);

  /// No description provided for @myDataMcp.
  ///
  /// In en, this message translates to:
  /// **'MCP card photos'**
  String get myDataMcp;

  /// No description provided for @myDataPhotoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No photos} =1{1 photo} other{{count} photos}}'**
  String myDataPhotoCount(int count);

  /// No description provided for @homeTileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language · భాష · भाषा'**
  String get homeTileLanguage;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languagePhone.
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get languagePhone;

  /// No description provided for @languageNote.
  ///
  /// In en, this message translates to:
  /// **'All buttons, menus and forms are in English, Telugu and Hindi. Health information in Telugu and Hindi is still waiting to be checked by a qualified health worker. If anything is unclear, switch to English.'**
  String get languageNote;

  /// No description provided for @authPreviewEntry.
  ///
  /// In en, this message translates to:
  /// **'Sign-in screens (preview)'**
  String get authPreviewEntry;

  /// No description provided for @authPreviewNotice.
  ///
  /// In en, this message translates to:
  /// **'Preview only: sign-in is not switched on yet. No code is sent and nothing is saved.'**
  String get authPreviewNotice;

  /// No description provided for @authChangeLanguage.
  ///
  /// In en, this message translates to:
  /// **'Change language'**
  String get authChangeLanguage;

  /// No description provided for @authWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authWelcomeTitle;

  /// No description provided for @authWelcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue your pregnancy journey'**
  String get authWelcomeSubtitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authRegisterTitle;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your mobile number to get started'**
  String get authRegisterSubtitle;

  /// No description provided for @authMobileLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get authMobileLabel;

  /// No description provided for @authMobileHint.
  ///
  /// In en, this message translates to:
  /// **'10-digit number'**
  String get authMobileHint;

  /// No description provided for @authMobileInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit mobile number that starts with 6, 7, 8 or 9.'**
  String get authMobileInvalid;

  /// No description provided for @authContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get authContinue;

  /// No description provided for @authSendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get authSendCode;

  /// No description provided for @authOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get authOr;

  /// No description provided for @authNewUser.
  ///
  /// In en, this message translates to:
  /// **'New here? Create an account'**
  String get authNewUser;

  /// No description provided for @authHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get authHaveAccount;

  /// No description provided for @authNumberUse.
  ///
  /// In en, this message translates to:
  /// **'We will use your number only to sign you in.'**
  String get authNumberUse;

  /// No description provided for @authSendFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the code. Check your internet and try again.'**
  String get authSendFailed;

  /// No description provided for @authCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your number'**
  String get authCodeTitle;

  /// No description provided for @authCodeSentTo.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code sent to {number}'**
  String authCodeSentTo(String number);

  /// No description provided for @authCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit code'**
  String get authCodeLabel;

  /// No description provided for @authCodeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter all 6 digits.'**
  String get authCodeInvalid;

  /// No description provided for @authCodeWrong.
  ///
  /// In en, this message translates to:
  /// **'That code did not match. Please check it and try again.'**
  String get authCodeWrong;

  /// No description provided for @authVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get authVerify;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend code in {time}'**
  String authResendIn(String time);

  /// No description provided for @authResend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get authResend;

  /// No description provided for @authResent.
  ///
  /// In en, this message translates to:
  /// **'A new code has been sent.'**
  String get authResent;

  /// No description provided for @authChangeNumber.
  ///
  /// In en, this message translates to:
  /// **'Change mobile number'**
  String get authChangeNumber;

  /// No description provided for @authProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'A little about you'**
  String get authProfileTitle;

  /// No description provided for @authProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Both are optional. You can change them later.'**
  String get authProfileSubtitle;

  /// No description provided for @authNameLabel.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get authNameLabel;

  /// No description provided for @authDueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Expected due date'**
  String get authDueDateLabel;

  /// No description provided for @authDueDateChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose date'**
  String get authDueDateChoose;

  /// No description provided for @authDueDateNotChosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get authDueDateNotChosen;

  /// No description provided for @authDueDateClear.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get authDueDateClear;

  /// No description provided for @authDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to GarbhMitra!'**
  String get authDoneTitle;

  /// No description provided for @authDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready.'**
  String get authDoneBody;

  /// No description provided for @authDonePreview.
  ///
  /// In en, this message translates to:
  /// **'This was a preview. No account was created and nothing was saved.'**
  String get authDonePreview;

  /// No description provided for @authGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to home'**
  String get authGoHome;

  /// No description provided for @authImagePhone.
  ///
  /// In en, this message translates to:
  /// **'A phone with a green shield, surrounded by leaves'**
  String get authImagePhone;

  /// No description provided for @authImageRegister.
  ///
  /// In en, this message translates to:
  /// **'A smiling pregnant woman holding a phone'**
  String get authImageRegister;

  /// No description provided for @authImageCode.
  ///
  /// In en, this message translates to:
  /// **'An envelope with a green tick'**
  String get authImageCode;

  /// No description provided for @authImageProfile.
  ///
  /// In en, this message translates to:
  /// **'A pregnant woman sitting with her phone'**
  String get authImageProfile;

  /// No description provided for @authImageDone.
  ///
  /// In en, this message translates to:
  /// **'A green tick surrounded by leaves'**
  String get authImageDone;

  /// No description provided for @backupChooseTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect your copy with a password?'**
  String get backupChooseTitle;

  /// No description provided for @backupChooseBody.
  ///
  /// In en, this message translates to:
  /// **'With a password, only someone who knows it can open the file. If you forget the password, no one can open the copy, not even GarbhMitra.'**
  String get backupChooseBody;

  /// No description provided for @backupWithPassword.
  ///
  /// In en, this message translates to:
  /// **'Use a password'**
  String get backupWithPassword;

  /// No description provided for @backupWithoutPassword.
  ///
  /// In en, this message translates to:
  /// **'No password'**
  String get backupWithoutPassword;

  /// No description provided for @backupPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a password'**
  String get backupPasswordTitle;

  /// No description provided for @backupPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupPasswordLabel;

  /// No description provided for @backupPasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Type the password again'**
  String get backupPasswordConfirmLabel;

  /// No description provided for @backupPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 letters or numbers.'**
  String get backupPasswordTooShort;

  /// No description provided for @backupPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'The two passwords are not the same.'**
  String get backupPasswordMismatch;

  /// No description provided for @backupPasswordWarning.
  ///
  /// In en, this message translates to:
  /// **'Write the password down and keep it safe, away from the file. If you forget it, this copy cannot be opened.'**
  String get backupPasswordWarning;

  /// No description provided for @backupPasswordShow.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get backupPasswordShow;

  /// No description provided for @backupPasswordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get backupPasswordHide;

  /// No description provided for @backupPasswordContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get backupPasswordContinue;

  /// No description provided for @backupLocking.
  ///
  /// In en, this message translates to:
  /// **'Locking your copy…'**
  String get backupLocking;

  /// No description provided for @backupSavedProtected.
  ///
  /// In en, this message translates to:
  /// **'Copy saved with a password. Keep the file and the password safe, but not together.'**
  String get backupSavedProtected;

  /// No description provided for @backupUnlockTitle.
  ///
  /// In en, this message translates to:
  /// **'This copy has a password'**
  String get backupUnlockTitle;

  /// No description provided for @backupUnlockBody.
  ///
  /// In en, this message translates to:
  /// **'Type the password you chose when you saved this copy.'**
  String get backupUnlockBody;

  /// No description provided for @backupUnlockAction.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get backupUnlockAction;

  /// No description provided for @backupUnlocking.
  ///
  /// In en, this message translates to:
  /// **'Opening your copy…'**
  String get backupUnlocking;

  /// No description provided for @backupWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password does not open this copy. Please try again.'**
  String get backupWrongPassword;

  /// No description provided for @lockReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock GarbhMitra'**
  String get lockReason;

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'GarbhMitra is locked'**
  String get lockTitle;

  /// No description provided for @lockBody.
  ///
  /// In en, this message translates to:
  /// **'Use your phone\'s PIN, pattern, password or fingerprint to open it.'**
  String get lockBody;

  /// No description provided for @lockUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get lockUnlock;

  /// No description provided for @lockNoScreenLockNow.
  ///
  /// In en, this message translates to:
  /// **'Your phone no longer has a screen lock, so the app lock was switched off.'**
  String get lockNoScreenLockNow;

  /// No description provided for @lockCallEmergency.
  ///
  /// In en, this message translates to:
  /// **'Call {number}'**
  String lockCallEmergency(String number);

  /// No description provided for @lockHeading.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get lockHeading;

  /// No description provided for @lockSwitch.
  ///
  /// In en, this message translates to:
  /// **'Lock GarbhMitra'**
  String get lockSwitch;

  /// No description provided for @lockSwitchHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask for your phone\'s PIN, pattern or fingerprint when GarbhMitra opens and after 5 minutes away. Useful if others use this phone. The emergency number always stays available.'**
  String get lockSwitchHelp;

  /// No description provided for @lockReasonOn.
  ///
  /// In en, this message translates to:
  /// **'Confirm it is you to switch on the app lock'**
  String get lockReasonOn;

  /// No description provided for @lockReasonOff.
  ///
  /// In en, this message translates to:
  /// **'Confirm it is you to switch off the app lock'**
  String get lockReasonOff;

  /// No description provided for @lockOn.
  ///
  /// In en, this message translates to:
  /// **'App lock is on.'**
  String get lockOn;

  /// No description provided for @lockOff.
  ///
  /// In en, this message translates to:
  /// **'App lock is off.'**
  String get lockOff;

  /// No description provided for @lockNeedsScreenLock.
  ///
  /// In en, this message translates to:
  /// **'Set a screen lock (PIN, pattern or password) in your phone\'s settings first.'**
  String get lockNeedsScreenLock;

  /// No description provided for @languageWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get languageWelcomeTitle;

  /// No description provided for @languageWelcomeNote.
  ///
  /// In en, this message translates to:
  /// **'You can change it any time in My data.'**
  String get languageWelcomeNote;

  /// No description provided for @languageWelcomeContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get languageWelcomeContinue;

  /// No description provided for @languageChangeHint.
  ///
  /// In en, this message translates to:
  /// **'Change the language of the app'**
  String get languageChangeHint;

  /// No description provided for @medicalReviewPendingNotice.
  ///
  /// In en, this message translates to:
  /// **'The health information on this screen has not yet been checked in this language by a qualified health worker. If anything is unclear, ask your doctor, nurse or ASHA worker, or switch to English in My data.'**
  String get medicalReviewPendingNotice;

  /// No description provided for @homeTileReadings.
  ///
  /// In en, this message translates to:
  /// **'My readings'**
  String get homeTileReadings;

  /// No description provided for @readingsTitle.
  ///
  /// In en, this message translates to:
  /// **'My readings'**
  String get readingsTitle;

  /// No description provided for @readingsNotice.
  ///
  /// In en, this message translates to:
  /// **'Only for readings your doctor or nurse asked you to take. GarbhMitra saves them as you type them and does not say whether a reading is normal. If a reading worries you, contact your doctor. In an emergency, call {number}.'**
  String readingsNotice(String number);

  /// No description provided for @readingsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a reading'**
  String get readingsAdd;

  /// No description provided for @readingsNone.
  ///
  /// In en, this message translates to:
  /// **'No readings yet.'**
  String get readingsNone;

  /// No description provided for @readingsKindBp.
  ///
  /// In en, this message translates to:
  /// **'Blood pressure'**
  String get readingsKindBp;

  /// No description provided for @readingsKindSugar.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar'**
  String get readingsKindSugar;

  /// No description provided for @readingsKindWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get readingsKindWeight;

  /// No description provided for @readingsKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get readingsKindOther;

  /// No description provided for @readingsSystolic.
  ///
  /// In en, this message translates to:
  /// **'Upper number (systolic)'**
  String get readingsSystolic;

  /// No description provided for @readingsDiastolic.
  ///
  /// In en, this message translates to:
  /// **'Lower number (diastolic)'**
  String get readingsDiastolic;

  /// No description provided for @readingsSugarValue.
  ///
  /// In en, this message translates to:
  /// **'Blood sugar (mg/dL)'**
  String get readingsSugarValue;

  /// No description provided for @readingsSugarTiming.
  ///
  /// In en, this message translates to:
  /// **'When was it taken?'**
  String get readingsSugarTiming;

  /// No description provided for @readingsTimingFasting.
  ///
  /// In en, this message translates to:
  /// **'Fasting'**
  String get readingsTimingFasting;

  /// No description provided for @readingsTimingAfterMeal.
  ///
  /// In en, this message translates to:
  /// **'After a meal'**
  String get readingsTimingAfterMeal;

  /// No description provided for @readingsTimingOther.
  ///
  /// In en, this message translates to:
  /// **'Other time'**
  String get readingsTimingOther;

  /// No description provided for @readingsWeightValue.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get readingsWeightValue;

  /// No description provided for @readingsOtherLabel.
  ///
  /// In en, this message translates to:
  /// **'What did you measure?'**
  String get readingsOtherLabel;

  /// No description provided for @readingsOtherValue.
  ///
  /// In en, this message translates to:
  /// **'Value, as shown'**
  String get readingsOtherValue;

  /// No description provided for @readingsNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get readingsNote;

  /// No description provided for @readingsWhen.
  ///
  /// In en, this message translates to:
  /// **'Date and time'**
  String get readingsWhen;

  /// No description provided for @readingsErrorMissing.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the reading.'**
  String get readingsErrorMissing;

  /// No description provided for @readingsErrorCheck.
  ///
  /// In en, this message translates to:
  /// **'Please check the number you typed.'**
  String get readingsErrorCheck;

  /// No description provided for @readingsErrorTooLong.
  ///
  /// In en, this message translates to:
  /// **'This is too long.'**
  String get readingsErrorTooLong;

  /// No description provided for @readingsDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this reading?'**
  String get readingsDeleteTitle;

  /// No description provided for @readingsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Your readings were not changed.'**
  String get readingsSaveFailed;

  /// No description provided for @readingsUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Some saved readings could not be read. To keep them safe, changes are turned off.'**
  String get readingsUnreadable;

  /// No description provided for @readingsClearUnreadableBody.
  ///
  /// In en, this message translates to:
  /// **'Clearing removes all saved readings from this phone.'**
  String get readingsClearUnreadableBody;

  /// No description provided for @readingsValueBp.
  ///
  /// In en, this message translates to:
  /// **'{systolic}/{diastolic} mmHg'**
  String readingsValueBp(String systolic, String diastolic);

  /// No description provided for @readingsValueSugar.
  ///
  /// In en, this message translates to:
  /// **'{value} mg/dL, {timing}'**
  String readingsValueSugar(String value, String timing);

  /// No description provided for @readingsValueWeight.
  ///
  /// In en, this message translates to:
  /// **'{value} kg'**
  String readingsValueWeight(String value);

  /// No description provided for @readingsValueOther.
  ///
  /// In en, this message translates to:
  /// **'{label}: {value}'**
  String readingsValueOther(String label, String value);

  /// No description provided for @homeReadyContractions.
  ///
  /// In en, this message translates to:
  /// **'Contraction timer'**
  String get homeReadyContractions;

  /// No description provided for @contractionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Contraction timer'**
  String get contractionsTitle;

  /// No description provided for @contractionsNotice.
  ///
  /// In en, this message translates to:
  /// **'This only records times, to show your doctor, nurse or ASHA worker. It does not tell you when to go to hospital: follow what they told you. If you are worried, do not wait: go to hospital or call {number}.'**
  String contractionsNotice(String number);

  /// No description provided for @contractionsStart.
  ///
  /// In en, this message translates to:
  /// **'Tap when it starts'**
  String get contractionsStart;

  /// No description provided for @contractionsStop.
  ///
  /// In en, this message translates to:
  /// **'Tap when it ends'**
  String get contractionsStop;

  /// No description provided for @contractionsRunning.
  ///
  /// In en, this message translates to:
  /// **'Timing: {time}'**
  String contractionsRunning(String time);

  /// No description provided for @contractionsNone.
  ///
  /// In en, this message translates to:
  /// **'No contractions recorded yet. Tap the button when one starts, and again when it ends.'**
  String get contractionsNone;

  /// No description provided for @contractionsItem.
  ///
  /// In en, this message translates to:
  /// **'{time}: lasted {length}'**
  String contractionsItem(String time, String length);

  /// No description provided for @contractionsGap.
  ///
  /// In en, this message translates to:
  /// **'{gap} after the one before'**
  String contractionsGap(String gap);

  /// No description provided for @contractionsMinSec.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min {seconds} s'**
  String contractionsMinSec(String minutes, String seconds);

  /// No description provided for @contractionsShare.
  ///
  /// In en, this message translates to:
  /// **'Share the times'**
  String get contractionsShare;

  /// No description provided for @contractionsClear.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get contractionsClear;

  /// No description provided for @contractionsClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear all recorded times?'**
  String get contractionsClearTitle;

  /// No description provided for @contractionsShareHeader.
  ///
  /// In en, this message translates to:
  /// **'Contraction times (from GarbhMitra):'**
  String get contractionsShareHeader;

  /// No description provided for @contractionsShareLineFirst.
  ///
  /// In en, this message translates to:
  /// **'{time}: lasted {length}'**
  String contractionsShareLineFirst(String time, String length);

  /// No description provided for @contractionsShareLine.
  ///
  /// In en, this message translates to:
  /// **'{time}: lasted {length}, {gap} after the one before'**
  String contractionsShareLine(String time, String length, String gap);

  /// No description provided for @contractionsSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the time.'**
  String get contractionsSaveFailed;

  /// No description provided for @contractionsUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Some saved times could not be read. To keep them safe, the timer is turned off until you clear them.'**
  String get contractionsUnreadable;

  /// No description provided for @homeTileDoctorSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary for my doctor'**
  String get homeTileDoctorSummary;

  /// No description provided for @doctorTitle.
  ///
  /// In en, this message translates to:
  /// **'Summary for my doctor'**
  String get doctorTitle;

  /// No description provided for @doctorIntro.
  ///
  /// In en, this message translates to:
  /// **'Show this to your doctor, nurse or ASHA worker, or share it. Choose what to include. It has only what you typed into GarbhMitra.'**
  String get doctorIntro;

  /// No description provided for @doctorPrivacy.
  ///
  /// In en, this message translates to:
  /// **'It includes health details. Share it only with people you trust.'**
  String get doctorPrivacy;

  /// No description provided for @doctorIncludeDates.
  ///
  /// In en, this message translates to:
  /// **'Pregnancy date'**
  String get doctorIncludeDates;

  /// No description provided for @doctorIncludeAppointments.
  ///
  /// In en, this message translates to:
  /// **'Upcoming appointments'**
  String get doctorIncludeAppointments;

  /// No description provided for @doctorIncludeMedicines.
  ///
  /// In en, this message translates to:
  /// **'My medicines, as I wrote them'**
  String get doctorIncludeMedicines;

  /// No description provided for @doctorIncludeQuestions.
  ///
  /// In en, this message translates to:
  /// **'My questions'**
  String get doctorIncludeQuestions;

  /// No description provided for @doctorIncludeReadings.
  ///
  /// In en, this message translates to:
  /// **'My readings (latest 20)'**
  String get doctorIncludeReadings;

  /// No description provided for @doctorShowFull.
  ///
  /// In en, this message translates to:
  /// **'Show on full screen'**
  String get doctorShowFull;

  /// No description provided for @doctorShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get doctorShare;

  /// No description provided for @doctorHeader.
  ///
  /// In en, this message translates to:
  /// **'My notes for the doctor (typed by me in GarbhMitra, not a medical record):'**
  String get doctorHeader;

  /// No description provided for @doctorLineWeek.
  ///
  /// In en, this message translates to:
  /// **'About {weeks} weeks pregnant (estimate from the app)'**
  String doctorLineWeek(int weeks);

  /// No description provided for @doctorAppointmentsHeader.
  ///
  /// In en, this message translates to:
  /// **'Upcoming appointments:'**
  String get doctorAppointmentsHeader;

  /// No description provided for @doctorLineAppointment.
  ///
  /// In en, this message translates to:
  /// **'- {title}, {when}'**
  String doctorLineAppointment(String title, String when);

  /// No description provided for @doctorMedicinesHeader.
  ///
  /// In en, this message translates to:
  /// **'Medicines I wrote down:'**
  String get doctorMedicinesHeader;

  /// No description provided for @doctorLineMedicine.
  ///
  /// In en, this message translates to:
  /// **'- {name}: {instructions}'**
  String doctorLineMedicine(String name, String instructions);

  /// No description provided for @doctorLineMedicineReason.
  ///
  /// In en, this message translates to:
  /// **'  Reason I was told: {reason}'**
  String doctorLineMedicineReason(String reason);

  /// No description provided for @doctorLineMedicinePrescriber.
  ///
  /// In en, this message translates to:
  /// **'  Prescribed by: {name}'**
  String doctorLineMedicinePrescriber(String name);

  /// No description provided for @doctorLineMedicineTimes.
  ///
  /// In en, this message translates to:
  /// **'  My reminder times: {times}'**
  String doctorLineMedicineTimes(String times);

  /// No description provided for @doctorQuestionsHeader.
  ///
  /// In en, this message translates to:
  /// **'Questions I want to ask:'**
  String get doctorQuestionsHeader;

  /// No description provided for @doctorLineQuestion.
  ///
  /// In en, this message translates to:
  /// **'- {text}'**
  String doctorLineQuestion(String text);

  /// No description provided for @doctorReadingsHeader.
  ///
  /// In en, this message translates to:
  /// **'My readings:'**
  String get doctorReadingsHeader;

  /// No description provided for @doctorLineReading.
  ///
  /// In en, this message translates to:
  /// **'- {when}: {kind} {value}'**
  String doctorLineReading(String when, String kind, String value);

  /// No description provided for @doctorNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing chosen to include.'**
  String get doctorNothing;

  /// No description provided for @reportButton.
  ///
  /// In en, this message translates to:
  /// **'Report a problem with this page'**
  String get reportButton;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get reportTitle;

  /// No description provided for @reportEmergency.
  ///
  /// In en, this message translates to:
  /// **'If you feel unwell, do not wait for a reply: call {number} or go to the nearest hospital.'**
  String reportEmergency(String number);

  /// No description provided for @reportKindWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong or unsafe information'**
  String get reportKindWrong;

  /// No description provided for @reportKindUnclear.
  ///
  /// In en, this message translates to:
  /// **'Hard to understand'**
  String get reportKindUnclear;

  /// No description provided for @reportKindTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation problem'**
  String get reportKindTranslation;

  /// No description provided for @reportKindOther.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportKindOther;

  /// No description provided for @reportDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'What is wrong? (optional)'**
  String get reportDetailsLabel;

  /// No description provided for @reportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Please do not write your own health details.'**
  String get reportDetailsHint;

  /// No description provided for @reportSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get reportSend;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open sharing on this phone.'**
  String get reportFailed;

  /// No description provided for @reportMessageHeader.
  ///
  /// In en, this message translates to:
  /// **'GarbhMitra: problem report'**
  String get reportMessageHeader;

  /// No description provided for @reportMessageTo.
  ///
  /// In en, this message translates to:
  /// **'Please send to: {email}'**
  String reportMessageTo(String email);

  /// No description provided for @reportMessagePage.
  ///
  /// In en, this message translates to:
  /// **'Page: {page}'**
  String reportMessagePage(String page);

  /// No description provided for @reportMessageLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language: {language}'**
  String reportMessageLanguage(String language);

  /// No description provided for @reportMessageVersion.
  ///
  /// In en, this message translates to:
  /// **'App version: {version}'**
  String reportMessageVersion(String version);

  /// No description provided for @reportMessageProblem.
  ///
  /// In en, this message translates to:
  /// **'Problem: {problem}'**
  String reportMessageProblem(String problem);

  /// No description provided for @reportMessageDetails.
  ///
  /// In en, this message translates to:
  /// **'Details: {details}'**
  String reportMessageDetails(String details);

  /// No description provided for @myDataReadings.
  ///
  /// In en, this message translates to:
  /// **'My readings'**
  String get myDataReadings;

  /// No description provided for @myDataContractions.
  ///
  /// In en, this message translates to:
  /// **'Contraction times'**
  String get myDataContractions;

  /// No description provided for @myDataCountItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing saved} =1{1 saved} other{{count} saved}}'**
  String myDataCountItems(int count);

  /// No description provided for @showcaseBanner.
  ///
  /// In en, this message translates to:
  /// **'Showcase version, for demonstration only. It may show sample data. GarbhMitra is not yet ready for real use.'**
  String get showcaseBanner;

  /// No description provided for @showcaseFill.
  ///
  /// In en, this message translates to:
  /// **'Fill with sample data'**
  String get showcaseFill;

  /// No description provided for @showcaseFillTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the data on this phone with sample data?'**
  String get showcaseFillTitle;

  /// No description provided for @showcaseFillBody.
  ///
  /// In en, this message translates to:
  /// **'Everything saved in GarbhMitra on this phone will be replaced by clearly marked example entries, so every screen can be shown. No reminders will be switched on.'**
  String get showcaseFillBody;

  /// No description provided for @showcaseFilled.
  ///
  /// In en, this message translates to:
  /// **'Sample data added.'**
  String get showcaseFilled;

  /// No description provided for @roleAmbulance.
  ///
  /// In en, this message translates to:
  /// **'Ambulance'**
  String get roleAmbulance;

  /// No description provided for @roleBloodDonor.
  ///
  /// In en, this message translates to:
  /// **'Blood donor'**
  String get roleBloodDonor;

  /// No description provided for @homeReadyEmergency.
  ///
  /// In en, this message translates to:
  /// **'Emergency card'**
  String get homeReadyEmergency;

  /// No description provided for @emergencyCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Emergency card'**
  String get emergencyCardTitle;

  /// No description provided for @emergencyCardNotice.
  ///
  /// In en, this message translates to:
  /// **'This card shows only what you typed yourself. In an emergency, call 112 first. Keep your details up to date.'**
  String get emergencyCardNotice;

  /// No description provided for @emergencyCardEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing is saved yet. Add your hospital, transport and phone numbers so they are ready in one place.'**
  String get emergencyCardEmpty;

  /// No description provided for @emergencyCardAdd.
  ///
  /// In en, this message translates to:
  /// **'Add my details'**
  String get emergencyCardAdd;

  /// No description provided for @emergencyCardEdit.
  ///
  /// In en, this message translates to:
  /// **'Change my details'**
  String get emergencyCardEdit;

  /// No description provided for @emergencyCardShare.
  ///
  /// In en, this message translates to:
  /// **'Share this card'**
  String get emergencyCardShare;

  /// No description provided for @emergencyCardNumbers.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers'**
  String get emergencyCardNumbers;

  /// No description provided for @emergencyCardShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the share screen.'**
  String get emergencyCardShareFailed;

  /// No description provided for @homeWorkMode.
  ///
  /// In en, this message translates to:
  /// **'Working days'**
  String get homeWorkMode;

  /// No description provided for @workTitle.
  ///
  /// In en, this message translates to:
  /// **'Working days'**
  String get workTitle;

  /// No description provided for @workNotice.
  ///
  /// In en, this message translates to:
  /// **'These reminders repeat only on the days and times you choose. The app does not decide how often you should drink, rest or walk. If your doctor has told you to limit drinks or activity, follow that. Ask your employer or HR about workplace rules.'**
  String get workNotice;

  /// No description provided for @workWeekHeading.
  ///
  /// In en, this message translates to:
  /// **'My pregnancy week'**
  String get workWeekHeading;

  /// No description provided for @workNoDate.
  ///
  /// In en, this message translates to:
  /// **'Add your pregnancy date in the Timeline to see your week here.'**
  String get workNoDate;

  /// No description provided for @workDaysHeading.
  ///
  /// In en, this message translates to:
  /// **'My working days'**
  String get workDaysHeading;

  /// No description provided for @workDaysHint.
  ///
  /// In en, this message translates to:
  /// **'The reminders below ring only on these days.'**
  String get workDaysHint;

  /// No description provided for @workRemindersHeading.
  ///
  /// In en, this message translates to:
  /// **'Reminders for my working days'**
  String get workRemindersHeading;

  /// No description provided for @workAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a reminder'**
  String get workAdd;

  /// No description provided for @workNone.
  ///
  /// In en, this message translates to:
  /// **'No reminders for working days yet.'**
  String get workNone;

  /// No description provided for @workNoDays.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one working day first.'**
  String get workNoDays;

  /// No description provided for @workAppointmentsHeading.
  ///
  /// In en, this message translates to:
  /// **'My appointments'**
  String get workAppointmentsHeading;

  /// No description provided for @workNoAppointments.
  ///
  /// In en, this message translates to:
  /// **'No upcoming appointments.'**
  String get workNoAppointments;

  /// No description provided for @workOpenAppointments.
  ///
  /// In en, this message translates to:
  /// **'Open appointments'**
  String get workOpenAppointments;

  /// No description provided for @workSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Nothing was changed.'**
  String get workSaveFailed;

  /// No description provided for @workUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Your saved working days could not be read. To keep them safe, changes are turned off.'**
  String get workUnreadable;

  /// No description provided for @workClearUnreadableBody.
  ///
  /// In en, this message translates to:
  /// **'Your saved working days could not be read. Clearing removes the working days and their reminders from this phone. This cannot be undone.'**
  String get workClearUnreadableBody;

  /// No description provided for @roleAnganwadi.
  ///
  /// In en, this message translates to:
  /// **'Anganwadi worker'**
  String get roleAnganwadi;

  /// No description provided for @homeTileAnganwadi.
  ///
  /// In en, this message translates to:
  /// **'My Anganwadi ration'**
  String get homeTileAnganwadi;

  /// No description provided for @rationTitle.
  ///
  /// In en, this message translates to:
  /// **'My Anganwadi ration'**
  String get rationTitle;

  /// No description provided for @rationNotice.
  ///
  /// In en, this message translates to:
  /// **'This page shows what one Andhra Pradesh government order says. Food and rules can change, and can be different in your area. Ask your Anganwadi worker what you will get. This is not medical or nutrition advice.'**
  String get rationNotice;

  /// No description provided for @rationOnlyAp.
  ///
  /// In en, this message translates to:
  /// **'Only Andhra Pradesh and Telangana are covered so far. In another state, ask your Anganwadi worker.'**
  String get rationOnlyAp;

  /// No description provided for @rationSourceHeading.
  ///
  /// In en, this message translates to:
  /// **'Where this comes from'**
  String get rationSourceHeading;

  /// No description provided for @rationSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Andhra Pradesh Government order G.O.Ms.No.16, dated 26 Nov 2019 (Y.S.R. Sampurna Poshana), Annexure II. It lists food for pregnant women and breastfeeding mothers for 25 days each month. It was written for 77 listed tribal mandals. We could not confirm whether it still applies today or has been extended to other areas.'**
  String get rationSourceBody;

  /// No description provided for @rationChartHeading.
  ///
  /// In en, this message translates to:
  /// **'What the order lists, every month'**
  String get rationChartHeading;

  /// No description provided for @rationHot.
  ///
  /// In en, this message translates to:
  /// **'A hot cooked meal at the Anganwadi centre, every day for 25 days: rice 125 g, dal 30 g, oil 16 g, vegetables 50 g, with condiments'**
  String get rationHot;

  /// No description provided for @rationEgg.
  ///
  /// In en, this message translates to:
  /// **'1 egg every day for 25 days'**
  String get rationEgg;

  /// No description provided for @rationMilk.
  ///
  /// In en, this message translates to:
  /// **'200 ml milk every day for 25 days'**
  String get rationMilk;

  /// No description provided for @rationThrHeading.
  ///
  /// In en, this message translates to:
  /// **'Take-home ration, one item each week'**
  String get rationThrHeading;

  /// No description provided for @rationWeek1.
  ///
  /// In en, this message translates to:
  /// **'Week 1: multigrain atta or wheat flour, 2 kg'**
  String get rationWeek1;

  /// No description provided for @rationWeek2.
  ///
  /// In en, this message translates to:
  /// **'Week 2: groundnut chikki, 500 g'**
  String get rationWeek2;

  /// No description provided for @rationWeek3.
  ///
  /// In en, this message translates to:
  /// **'Week 3: ragi flour or wheat flour 500 g, and jaggery 500 g'**
  String get rationWeek3;

  /// No description provided for @rationWeek4.
  ///
  /// In en, this message translates to:
  /// **'Week 4: til laddu, 500 g'**
  String get rationWeek4;

  /// No description provided for @rationSameEveryMonth.
  ///
  /// In en, this message translates to:
  /// **'The source lists the same food for every month. It does not give a different list for each month of pregnancy.'**
  String get rationSameEveryMonth;

  /// No description provided for @rationAskWorker.
  ///
  /// In en, this message translates to:
  /// **'Ask your Anganwadi worker: What will I get this month? On which days? Which papers do I need?'**
  String get rationAskWorker;

  /// No description provided for @rationMandalHeading.
  ///
  /// In en, this message translates to:
  /// **'Is my mandal on the order\'s list?'**
  String get rationMandalHeading;

  /// No description provided for @rationMandalHint.
  ///
  /// In en, this message translates to:
  /// **'The order names 77 mandals. District names are as written in 2019; districts have changed since. Tap a district to see its mandals.'**
  String get rationMandalHint;

  /// No description provided for @rationMandalCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 mandal} other{{count} mandals}}'**
  String rationMandalCount(int count);

  /// No description provided for @rationMandalNote.
  ///
  /// In en, this message translates to:
  /// **'If your mandal is not listed, you may still get food from your Anganwadi centre. Ask your Anganwadi worker.'**
  String get rationMandalNote;

  /// No description provided for @rationMyHeading.
  ///
  /// In en, this message translates to:
  /// **'My record'**
  String get rationMyHeading;

  /// No description provided for @rationMyHint.
  ///
  /// In en, this message translates to:
  /// **'Tick the months of pregnancy when you received your ration. This is only your own note.'**
  String get rationMyHint;

  /// No description provided for @rationMonth.
  ///
  /// In en, this message translates to:
  /// **'Month {n}'**
  String rationMonth(int n);

  /// No description provided for @rationClearTicks.
  ///
  /// In en, this message translates to:
  /// **'Clear ticks'**
  String get rationClearTicks;

  /// No description provided for @rationSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save. Nothing was changed.'**
  String get rationSaveFailed;

  /// No description provided for @rationUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Your saved ticks could not be read. To keep them safe, changes are turned off.'**
  String get rationUnreadable;

  /// No description provided for @rationContactHeading.
  ///
  /// In en, this message translates to:
  /// **'My Anganwadi worker'**
  String get rationContactHeading;

  /// No description provided for @rationContactNone.
  ///
  /// In en, this message translates to:
  /// **'No Anganwadi worker number saved yet.'**
  String get rationContactNone;

  /// No description provided for @rationContactAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Anganwadi worker number'**
  String get rationContactAdd;

  /// No description provided for @rationFindHeading.
  ///
  /// In en, this message translates to:
  /// **'Find an Anganwadi centre'**
  String get rationFindHeading;

  /// No description provided for @rationFindBody.
  ///
  /// In en, this message translates to:
  /// **'We do not have a list of centres that we are allowed to show. Your Anganwadi worker or ASHA can tell you your nearest centre. Andhra Pradesh also has an online search by district, project and sector.'**
  String get rationFindBody;

  /// No description provided for @rationFindLink.
  ///
  /// In en, this message translates to:
  /// **'Open the official search'**
  String get rationFindLink;

  /// No description provided for @rationLinkFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open the link.'**
  String get rationLinkFailed;

  /// No description provided for @rationApSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Andhra Pradesh Women Development and Child Welfare Department, Saksham Anganwadi and Poshan 2.0 page, read on 14 Nov 2026. The page is not dated. It lists the monthly take-home ration for pregnant women and breastfeeding mothers.'**
  String get rationApSourceBody;

  /// No description provided for @rationApMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month: rice 3 kg, dal 1 kg, oil 500 ml, 25 eggs'**
  String get rationApMonthly;

  /// No description provided for @rationApMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk: 5 litres a month'**
  String get rationApMilk;

  /// No description provided for @rationApKitNon.
  ///
  /// In en, this message translates to:
  /// **'Nutrition kit in non-tribal areas: rice flakes 1 kg, ragi flour 2 kg, jaggery 250 g, groundnut chikki 250 g, dry dates 250 g'**
  String get rationApKitNon;

  /// No description provided for @rationApKitTribal.
  ///
  /// In en, this message translates to:
  /// **'Nutrition kit in tribal areas: multigrain atta 2 kg, ragi flour 1 kg, jaggery 500 g, groundnut chikki 500 g, dry dates 500 g'**
  String get rationApKitTribal;

  /// No description provided for @rationApWhen.
  ///
  /// In en, this message translates to:
  /// **'The page says the ration is handed out twice a month, preferably on the first and third Friday, and that supplementary nutrition is given on about 25 days a month.'**
  String get rationApWhen;

  /// No description provided for @rationOlderHeading.
  ///
  /// In en, this message translates to:
  /// **'An older order (2019, some tribal mandals)'**
  String get rationOlderHeading;

  /// No description provided for @rationOlderNote.
  ///
  /// In en, this message translates to:
  /// **'This 2019 order was written for 77 named tribal mandals. We could not confirm that it is still in force, and the current page above does not repeat it.'**
  String get rationOlderNote;

  /// No description provided for @rationStateHeading.
  ///
  /// In en, this message translates to:
  /// **'Which state?'**
  String get rationStateHeading;

  /// No description provided for @rationStateAp.
  ///
  /// In en, this message translates to:
  /// **'Andhra Pradesh'**
  String get rationStateAp;

  /// No description provided for @rationStateTs.
  ///
  /// In en, this message translates to:
  /// **'Telangana'**
  String get rationStateTs;

  /// No description provided for @rationChooseState.
  ///
  /// In en, this message translates to:
  /// **'Choose your state to see what its official source says.'**
  String get rationChooseState;

  /// No description provided for @rationTsSourceBody.
  ///
  /// In en, this message translates to:
  /// **'Government of Telangana, Women Development and Child Welfare Department, ArogyaLaxmi programme page (One Full Meal for pregnant and breastfeeding women), read on 13 Nov 2026. The page is not dated, so we could not confirm the food is the same today.'**
  String get rationTsSourceBody;

  /// No description provided for @rationTsHot.
  ///
  /// In en, this message translates to:
  /// **'A hot cooked meal at the Anganwadi centre, 25 days a month: rice 150 g, dal 30 g, oil 16 g, vegetables 50 g, with condiments'**
  String get rationTsHot;

  /// No description provided for @rationTsEgg.
  ///
  /// In en, this message translates to:
  /// **'1 egg a day: 30 eggs a month, of which 25 are served at the centre'**
  String get rationTsEgg;

  /// No description provided for @rationTsMilk.
  ///
  /// In en, this message translates to:
  /// **'200 ml milk a day: served on 25 days, and as curd on 5 other days'**
  String get rationTsMilk;

  /// No description provided for @rationTsAtCentre.
  ///
  /// In en, this message translates to:
  /// **'The page says the meal is eaten at the Anganwadi centre and is not taken home.'**
  String get rationTsAtCentre;

  /// No description provided for @rationTsCoverage.
  ///
  /// In en, this message translates to:
  /// **'The page says the programme reached all 149 child development projects in the State after 2015. Ask your Anganwadi worker whether your centre serves the meal.'**
  String get rationTsCoverage;

  /// No description provided for @rationTsEnrol.
  ///
  /// In en, this message translates to:
  /// **'The page says pregnant and breastfeeding women enrolled at an Anganwadi centre get the meal. Ask your Anganwadi worker or ASHA how to enrol.'**
  String get rationTsEnrol;

  /// No description provided for @finderDistrict.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get finderDistrict;

  /// No description provided for @finderProject.
  ///
  /// In en, this message translates to:
  /// **'ICDS project'**
  String get finderProject;

  /// No description provided for @finderSector.
  ///
  /// In en, this message translates to:
  /// **'Sector'**
  String get finderSector;

  /// No description provided for @finderChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose'**
  String get finderChoose;

  /// No description provided for @finderPickDistrict.
  ///
  /// In en, this message translates to:
  /// **'Choose a district first.'**
  String get finderPickDistrict;

  /// No description provided for @finderPickProject.
  ///
  /// In en, this message translates to:
  /// **'Now choose the project.'**
  String get finderPickProject;

  /// No description provided for @finderPickSector.
  ///
  /// In en, this message translates to:
  /// **'Now choose the sector.'**
  String get finderPickSector;

  /// No description provided for @finderCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 centre listed} other{{count} centres listed}}'**
  String finderCount(int count);

  /// No description provided for @finderCentre.
  ///
  /// In en, this message translates to:
  /// **'{name} (code {id})'**
  String finderCentre(String name, String id);

  /// No description provided for @finderSource.
  ///
  /// In en, this message translates to:
  /// **'Centre names: Telangana Women Development and Child Welfare Department, through Open Data Telangana (Government Open Data License - India), report of {month}. The list may be out of date or incomplete, and it gives no distances.'**
  String finderSource(String month);

  /// No description provided for @finderLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the centre list on this phone.'**
  String get finderLoadFailed;

  /// No description provided for @rationTsFindBody.
  ///
  /// In en, this message translates to:
  /// **'Choose your district, project and sector to see the Anganwadi centres listed there. Your Anganwadi worker or ASHA can confirm which one is nearest to you.'**
  String get rationTsFindBody;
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
      <String>['en', 'hi', 'te'].contains(locale.languageCode);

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
    case 'te':
      return AppLocalizationsTe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
