// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'GarbhMitra';

  @override
  String get homeMotto => 'Use what you have. Do what you can. Stay safe.';

  @override
  String get homeDemoNotice =>
      'Demo version. Content here is placeholder only and is not medical advice. Always follow your doctor\'s instructions.';

  @override
  String get homeTileTimeline => 'Pregnancy Timeline';

  @override
  String get homeTileAppointments => 'Appointments';

  @override
  String get homeTileFood => 'Food';

  @override
  String get homeTileMedication => 'Medication List';

  @override
  String get homeTileLearn => 'Learn';

  @override
  String get homeTileWarnings => 'Warning Signs';

  @override
  String get homeTileMyData => 'My data';

  @override
  String get homeTileAbout => 'About and privacy';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeHeroImageLabel => 'A pregnant woman resting on a garden bench';

  @override
  String get homeWellbeingHeading => 'Daily wellbeing';

  @override
  String get wellWaterTitle => 'Water';

  @override
  String get wellWaterBody => 'Set a gentle reminder to have some water.';

  @override
  String get wellWaterImageLabel =>
      'A pregnant woman drinking a glass of water';

  @override
  String get wellRestTitle => 'Rest and breaks';

  @override
  String get wellRestBody => 'Set a reminder to take a short break.';

  @override
  String get wellRestImageLabel => 'A pregnant woman resting on a sofa';

  @override
  String get wellWalkTitle => 'Gentle movement';

  @override
  String get wellWalkBody =>
      'Read about staying active. Draft, not yet reviewed by a doctor.';

  @override
  String get wellWalkImageLabel =>
      'A pregnant woman walking slowly in a garden';

  @override
  String get homeJourneyHeading => 'Your journey';

  @override
  String get journeyBody =>
      'A growing plant marks how far along you are. It is only a friendly picture, not a measure of your baby.';

  @override
  String get journeySeedImageLabel => 'A seed sprouting in soil';

  @override
  String get journeySproutImageLabel => 'A young green plant growing';

  @override
  String get journeyBloomImageLabel => 'A plant with a pink flower in bloom';

  @override
  String get careAppointmentsImageLabel => 'A desk calendar with a heart';

  @override
  String get careQuestionsImageLabel =>
      'Speech bubbles with a question mark above a book';

  @override
  String get homeKitchenHeading => 'Indian kitchen';

  @override
  String get homeKitchenHint =>
      'Tap a dish to tick the foods you have at home and see simple meal ideas.';

  @override
  String get kitchenDalChawal => 'Dal and rice';

  @override
  String get kitchenDalChawalImageLabel => 'A plate of rice with a bowl of dal';

  @override
  String get kitchenRotiSabzi => 'Roti and sabzi';

  @override
  String get kitchenRotiSabziImageLabel =>
      'Rotis with a bowl of vegetable sabzi';

  @override
  String get kitchenMillets => 'Millets';

  @override
  String get kitchenMilletsImageLabel =>
      'A bowl of cooked millets with vegetables';

  @override
  String get kitchenFruitCurd => 'Fruit and curd';

  @override
  String get kitchenFruitCurdImageLabel =>
      'A bowl of curd with an apple and bananas';

  @override
  String get moreLearnImageLabel =>
      'A pregnant woman reading on a garden swing';

  @override
  String get moreMyDataImageLabel => 'A pregnant woman looking at her phone';

  @override
  String get moreAboutImageLabel =>
      'A pregnant woman sharing tea with her family';

  @override
  String get homeAddDateTitle => 'Add your pregnancy date';

  @override
  String get homeAddDateBody => 'See your week and estimated due date.';

  @override
  String get homeDateCheck => 'Please check your saved pregnancy date.';

  @override
  String homeWeekTitle(int week) {
    return 'Week $week';
  }

  @override
  String homeWeekDetail(int weeks, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$_temp0 and $_temp1';
  }

  @override
  String homeDueAround(String date) {
    return 'Due around $date';
  }

  @override
  String get homeEstimateOnly => 'Estimate only. Follow your doctor\'s date.';

  @override
  String get homeTodayHeading => 'Coming up';

  @override
  String get homeNextCheckup => 'Next check-up';

  @override
  String get homeNoCheckup => 'None added yet';

  @override
  String get homeNextReminder => 'Next reminder';

  @override
  String get homeNoReminder => 'None switched on';

  @override
  String homeWhenToday(String time) {
    return 'Today, $time';
  }

  @override
  String homeWhenTomorrow(String time) {
    return 'Tomorrow, $time';
  }

  @override
  String get homeCareHeading => 'Your care';

  @override
  String get homeMoreHeading => 'Learn and more';

  @override
  String homeWarningsHint(String number) {
    return 'Know when to get help. Emergency: $number';
  }

  @override
  String get homeTilePersonal => 'Daily reminders';

  @override
  String get homeTileQuestions => 'Questions for my doctor';

  @override
  String get questionsNotice =>
      'Write down questions as you think of them, and take this list to your next check-up. This app does not answer medical questions.';

  @override
  String get questionsNone =>
      'No questions yet. Tap \"Add question\" to write one.';

  @override
  String get questionsAdd => 'Add question';

  @override
  String get questionsAddTitle => 'Your question';

  @override
  String get questionsHint => 'For example: Is this back pain normal?';

  @override
  String questionsToAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions to ask',
      one: '1 question to ask',
      zero: 'Nothing left to ask',
    );
    return '$_temp0';
  }

  @override
  String get questionsAsked => 'Already asked';

  @override
  String get questionsClearAsked => 'Remove asked';

  @override
  String get questionsSaveFailed =>
      'Could not save. Your questions were not changed.';

  @override
  String get questionsUnreadableLocked =>
      'Some saved questions could not be read. To keep them safe, changes are turned off.';

  @override
  String get questionsClearUnreadableBody =>
      'Some saved questions could not be read. Clearing removes all saved questions from this phone. This cannot be undone.';

  @override
  String myDataQuestionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
      zero: 'No questions',
    );
    return '$_temp0';
  }

  @override
  String get personalNotice =>
      'Reminders you set for yourself, for example to drink water or take a short break. If your doctor has told you to limit fluids or activity, follow your doctor\'s advice. Reminders can be delayed or missed, so do not rely on them alone.';

  @override
  String get personalNone =>
      'No daily reminders yet. Tap \"Add reminder\" to add one.';

  @override
  String get personalAdd => 'Add reminder';

  @override
  String get personalChooseKind => 'What should it remind you about?';

  @override
  String get personalKindWater => 'Drink water';

  @override
  String get personalKindBreak => 'Take a short break';

  @override
  String get personalKindWalk => 'A short walk';

  @override
  String get personalKindCustom => 'Something else (your own words)';

  @override
  String get personalCustomTitle => 'Your reminder';

  @override
  String get personalCustomHint => 'For example: Stretch my legs';

  @override
  String get personalNotificationTitle => 'GarbhMitra reminder';

  @override
  String get personalBodyWater => 'A reminder you set: have some water.';

  @override
  String get personalBodyBreak => 'A reminder you set: take a short break.';

  @override
  String get personalBodyWalk => 'A reminder you set: a short walk.';

  @override
  String personalBodyCustom(String label) {
    return 'A reminder you set: $label';
  }

  @override
  String get personalSaveFailed =>
      'Could not save. Your reminders were not changed.';

  @override
  String get personalSetFailed =>
      'Could not set this reminder. Nothing was saved.';

  @override
  String get personalUnreadableLocked =>
      'Some saved reminders could not be read. To keep them safe, changes are turned off.';

  @override
  String get personalClearUnreadableBody =>
      'Some saved daily reminders could not be read. Clearing removes all daily reminders from this phone. This cannot be undone.';

  @override
  String get myDataPersonalReminders => 'Daily reminders';

  @override
  String get aboutTitle => 'About and privacy';

  @override
  String get aboutWhatHeading => 'What GarbhMitra is';

  @override
  String get aboutWhatBody =>
      'GarbhMitra helps you keep track of your pregnancy dates, appointments, medicines your doctor gave you, and foods you have at home. It also shows general information.';

  @override
  String get aboutNotHeading => 'What it is not';

  @override
  String get aboutNotBody =>
      'It is not a doctor and does not replace your check-ups. It does not diagnose, prescribe or change any treatment. Always follow your doctor, nurse or ASHA worker.';

  @override
  String get aboutSavedHeading => 'What is saved, and where';

  @override
  String get aboutSavedBody =>
      'Only what you type or tick: your pregnancy date, food ticks, medicines, reminders, appointments and questions. It is saved only on this phone. GarbhMitra has no account and does not send your information anywhere. If you use Save a copy (in My data), the file goes only where you choose to save it. Anyone who can open this phone may be able to see your information.';

  @override
  String get aboutDeleteHeading => 'How to delete it';

  @override
  String get aboutDeleteBody =>
      'Open My data to see everything that is saved and delete all of it. Uninstalling the app also removes it.';

  @override
  String get aboutOpenMyData => 'Open My data';

  @override
  String aboutEmergency(String number) {
    return 'In an emergency, do not wait for this app. Call $number or go to the nearest hospital.';
  }

  @override
  String get aboutDraftStatus =>
      'Demo version. Most information in this app is draft and has not yet been reviewed by a doctor.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonAdd => 'Add';

  @override
  String get commonClear => 'Clear';

  @override
  String get commonChooseDate => 'Choose date';

  @override
  String get commonChooseTime => 'Choose time';

  @override
  String get commonClearUnreadableTitle => 'Clear unreadable data?';

  @override
  String get commonClearUnreadableButton => 'Clear unreadable data';

  @override
  String get commonClearFailed => 'Could not clear the data.';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDraftNotReviewed => 'DRAFT: not yet reviewed by a doctor';

  @override
  String commonSource(String source) {
    return 'Source: $source';
  }

  @override
  String commonReviewedBy(String name, String date) {
    return 'Reviewed by $name on $date';
  }

  @override
  String get timelineDateQuestion => 'Which date do you have?';

  @override
  String get timelineKindLmp => 'Last period date';

  @override
  String get timelineKindDue => 'Due date (scan)';

  @override
  String get timelineUnreadable =>
      'Your saved date could not be read. Please choose it again.';

  @override
  String timelineDateChosen(String date) {
    return 'Date chosen: $date';
  }

  @override
  String get timelineSavedOnPhone => 'Your date is saved only on this phone.';

  @override
  String get timelineRemoveButton => 'Remove saved date';

  @override
  String get timelineRemoveTitle => 'Remove saved date?';

  @override
  String get timelineRemoveBody =>
      'This removes your pregnancy date from this phone. You can enter it again at any time.';

  @override
  String get timelineRemoveAction => 'Remove';

  @override
  String get timelineRemoveFailed => 'Could not remove the date.';

  @override
  String get timelineSaveFailed => 'Could not save the date on this phone.';

  @override
  String get timelineEstimateNotice =>
      'This is an estimate only. If your doctor has given you a different date, for example from a scan, follow your doctor\'s date. Demo version, not medical advice.';

  @override
  String get timelineFutureDate =>
      'This date is in the future. Please check the date, or ask your doctor to confirm it.';

  @override
  String get timelineTooLongAgo =>
      'This date looks too long ago to calculate reliably. Please check it with your doctor.';

  @override
  String timelineProgress(int weeks, int days, String dueDate) {
    return 'You are about $weeks weeks and $days days pregnant.\nEstimated due date: $dueDate';
  }

  @override
  String get timelineWeekNotAvailable =>
      'Information for this week is not available yet.';

  @override
  String get learnDraftNotice =>
      'DRAFT: these topics have not yet been reviewed by a doctor. Some are still placeholders.';

  @override
  String get learnGeneralInfo =>
      'This is general information only. Always follow your doctor\'s advice.';

  @override
  String learnPointSources(String numbers) {
    return 'Sources: $numbers';
  }

  @override
  String get learnSourcesHeading => 'Where this comes from';

  @override
  String learnSourceLine(int number, String name, String date) {
    return '$number. $name (checked $date)';
  }

  @override
  String get learnReworded =>
      'Written in GarbhMitra\'s own words from the sources above. Not endorsed by them.';

  @override
  String get readAloudStart => 'Read aloud';

  @override
  String get readAloudStop => 'Stop reading';

  @override
  String get readAloudUnavailable =>
      'Read aloud is not available on this phone. You can add a voice in the phone\'s Settings, under text-to-speech.';

  @override
  String get learnOglAttribution =>
      'Contains public sector information licensed under the Open Government Licence v3.0.';

  @override
  String get warnGetHelp => 'Get help now';

  @override
  String warnEmergencyNumber(String number) {
    return 'Emergency number: $number (please also save your local hospital and ambulance numbers)';
  }

  @override
  String get warnCannotDetect =>
      'This app cannot detect emergencies. Do not wait for the app. Trust your own judgement and get help.';

  @override
  String get medReminderTitle => 'Medicine reminder';

  @override
  String medReminderBody(String name) {
    return 'Time to check your medicine list: $name. Follow your prescription.';
  }

  @override
  String get medReminderBodyNoName =>
      'Time to check your medicine list. Follow your prescription.';

  @override
  String get medSafetyNotice =>
      'This list only records what you entered. It does not check safety. Do not start, stop or change any medicine without asking your doctor.';

  @override
  String get medRemindersNotice =>
      'Reminders only repeat the times you choose, and they say nothing about doses. They can be delayed or missed, for example by your phone\'s battery settings. Do not rely on them alone.';

  @override
  String get medUnreadableLocked =>
      'Some saved information could not be read. Changes are switched off so nothing is lost by mistake. Please check your prescription for the real instructions.';

  @override
  String get medClearUnreadableBody =>
      'Some saved information could not be read. Clearing removes all saved medicines and reminders from this phone. This cannot be undone.';

  @override
  String get medNone => 'No medicines recorded yet.';

  @override
  String get medAddMedicine => 'Add medicine';

  @override
  String get medEditMedicine => 'Edit medicine';

  @override
  String get medSaveFailed => 'Could not save. Your list was not changed.';

  @override
  String get medReminderSaveFailed =>
      'Could not save the reminder. Nothing was changed.';

  @override
  String get medDeleteTitle => 'Delete this medicine?';

  @override
  String medDeleteBody(String name) {
    return 'This removes \"$name\" and its reminders from this phone. It does not change your treatment. Ask your doctor before stopping any medicine.';
  }

  @override
  String get medReminderDuplicate =>
      'You already have a reminder at that time.';

  @override
  String get medNotificationsOff =>
      'Notifications are off for this app. Please allow them in your phone settings to use reminders.';

  @override
  String get medReminderSetFailed =>
      'Could not set this reminder. Nothing was saved.';

  @override
  String get medReminderTurnOnFailed => 'Could not turn this reminder on.';

  @override
  String get medRemindersHeading => 'Reminders you set';

  @override
  String get medNoReminders => 'No reminders yet.';

  @override
  String get medDeleteReminder => 'Delete reminder';

  @override
  String get medAddReminder => 'Add reminder time';

  @override
  String get medAsWritten => 'As written:';

  @override
  String medReasonLine(String reason) {
    return 'Reason (told by doctor): $reason';
  }

  @override
  String medPrescribedByLine(String name) {
    return 'Prescribed by: $name';
  }

  @override
  String get medNotChecked => 'Not yet marked as checked with doctor';

  @override
  String medLastChecked(String date) {
    return 'Last checked with doctor: $date';
  }

  @override
  String get medSourceShortPrescription => 'Copied from prescription';

  @override
  String get medSourceShortDoctor => 'Told by doctor';

  @override
  String get medSourcePrescription => 'Copied from my prescription';

  @override
  String get medSourceDoctor => 'Told to me by my doctor';

  @override
  String get medSourceOther => 'Other';

  @override
  String get medFormNotice =>
      'Type exactly what is written on your prescription. This app only records it. It does not check or change anything.';

  @override
  String get medFieldName => 'Medicine name';

  @override
  String get medFieldNameHelp =>
      'Name only. Put the dose in the instructions box.';

  @override
  String get medFieldInstructions =>
      'Instructions exactly as written on prescription';

  @override
  String get medFieldReason => 'Why prescribed (only if your doctor told you)';

  @override
  String get medFieldPrescribedBy => 'Prescribed by (optional)';

  @override
  String get medFieldSource => 'Where did this information come from?';

  @override
  String get medFieldChecked => 'Last checked with my doctor (optional)';

  @override
  String get medClearDate => 'Clear date';

  @override
  String get medErrorName => 'Please enter the medicine name.';

  @override
  String get medErrorInstructions =>
      'Please enter the instructions exactly as written on your prescription.';

  @override
  String get apptReminderTitle => 'Appointment reminder';

  @override
  String apptReminderBody(String title, String when) {
    return 'You have an appointment: $title, $when.';
  }

  @override
  String apptReminderBodyNoTitle(String when) {
    return 'You have an appointment on $when.';
  }

  @override
  String get apptIntro =>
      'Write down the appointments your doctor, nurse or ASHA worker gives you. This app does not decide when you need check-ups.';

  @override
  String get apptUnreadableLocked =>
      'Some saved appointments could not be read. To keep them safe, changes are turned off.';

  @override
  String get apptClearUnreadableBody =>
      'Some saved appointments could not be read. Clearing removes all saved appointments and their reminders from this phone. This cannot be undone.';

  @override
  String get apptUpcoming => 'Upcoming';

  @override
  String get apptNoneUpcoming =>
      'No upcoming appointments. Tap \"Add\" to add one.';

  @override
  String get apptPast => 'Past';

  @override
  String get apptNoReminder => 'No reminder';

  @override
  String get apptListReminderDayBefore => 'Reminder 1 day before';

  @override
  String get apptListReminderHourBefore => 'Reminder 1 hour before';

  @override
  String get apptReminderDayBefore => '1 day before';

  @override
  String get apptReminderHourBefore => '1 hour before';

  @override
  String get apptSaveFailed =>
      'Could not save. Your appointments were not changed.';

  @override
  String get apptSavedNotificationsOff =>
      'Appointment saved. Notifications are off for this app, so no reminder was set.';

  @override
  String get apptSavedReminderFailed =>
      'Appointment saved, but the reminder could not be set.';

  @override
  String get apptDeleteTitle => 'Delete this appointment?';

  @override
  String apptDeleteBody(String title) {
    return 'This removes \"$title\" and its reminder from this phone.';
  }

  @override
  String get apptAddTitle => 'Add appointment';

  @override
  String get apptEditTitle => 'Edit appointment';

  @override
  String get apptFieldTitle => 'What is it for?';

  @override
  String get apptFieldTitleHelp =>
      'For example: Check-up at PHC, Ultrasound, Blood test';

  @override
  String get apptFieldPlace => 'Place (optional)';

  @override
  String get apptFieldNotes => 'Notes or questions to ask (optional)';

  @override
  String get apptFieldNotesHelp =>
      'Only shown here. Never shown in a notification.';

  @override
  String get apptReminderHeading => 'Reminder';

  @override
  String get apptReminderPassed =>
      'This reminder time has already passed, so no reminder will be set.';

  @override
  String get apptErrorTitle => 'Please enter what the appointment is for.';

  @override
  String get apptErrorWhen => 'Please choose the date and time.';

  @override
  String get foodTitle => 'Food';

  @override
  String get foodDietQuestion => 'Which describes your diet?';

  @override
  String get foodDietVegetarian => 'Vegetarian';

  @override
  String get foodDietEggs => 'Vegetarian + egg';

  @override
  String get foodDietNonVeg => 'Non-vegetarian';

  @override
  String get foodDietVegan => 'Vegan (no milk)';

  @override
  String get foodGroupGreens => 'Green leafy vegetables';

  @override
  String get foodGroupNuts => 'Nuts and seeds';

  @override
  String get foodGroupChicken => 'Chicken';

  @override
  String get foodGroupFish => 'Fish and seafood';

  @override
  String get foodGroupMeat => 'Mutton and other meat';

  @override
  String foodGroupAtHome(int count) {
    return '$count at home';
  }

  @override
  String foodNoteSource(String source) {
    return 'Source: $source';
  }

  @override
  String get foodListSource =>
      'Food names from the ICMR-National Institute of Nutrition Indian Food Composition Tables (2017).';

  @override
  String get foodDraftNotice =>
      'DRAFT: List of common foods only. Not a recommendation. Not yet reviewed by a dietitian.';

  @override
  String get foodTickHelp =>
      'Tick the foods you have at home. Follow your doctor\'s or dietitian\'s advice, especially if you have diabetes, allergies or any other condition.';

  @override
  String foodAtHomeCount(int count) {
    return 'Foods at home: $count';
  }

  @override
  String get foodClearTicks => 'Clear ticks';

  @override
  String get foodSavedOnPhone => 'Your ticks are saved only on this phone.';

  @override
  String get foodShowMealIdeas => 'Show meal ideas';

  @override
  String get foodGroupGrains => 'Grains and millets';

  @override
  String get foodGroupPulses => 'Pulses and dals';

  @override
  String get foodGroupVegetables => 'Other vegetables';

  @override
  String get foodGroupFruits => 'Fruits';

  @override
  String get foodGroupDairy => 'Milk and milk foods';

  @override
  String get foodGroupEggs => 'Eggs';

  @override
  String get mealTitle => 'Meal ideas';

  @override
  String get mealDraftNotice =>
      'DRAFT: Everyday meal ideas only. Not a diet plan and not yet reviewed by a dietitian. If your doctor or dietitian has given you food advice, follow that.';

  @override
  String get mealReadyHeading => 'You can make these';

  @override
  String get mealNoMatch =>
      'No full match yet. Tick more foods you have at home on the previous screen.';

  @override
  String mealUses(String foods) {
    return 'Uses: $foods';
  }

  @override
  String get mealAlmostHeading => 'Needs one more thing';

  @override
  String mealMissing(String food) {
    return 'Missing: $food';
  }

  @override
  String get myDataTitle => 'My data';

  @override
  String get myDataIntro =>
      'Everything below is saved only on this phone. GarbhMitra does not send it anywhere.';

  @override
  String get myDataPregnancyDate => 'Pregnancy date';

  @override
  String get myDataMedicines => 'Medicines';

  @override
  String get myDataMedicineReminders => 'Medicine reminders';

  @override
  String get myDataNoneSaved => 'None saved';

  @override
  String myDataLmpOn(String date) {
    return 'Last period date: $date';
  }

  @override
  String myDataDueOn(String date) {
    return 'Due date: $date';
  }

  @override
  String myDataFoodTicks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foods ticked',
      one: '1 food ticked',
      zero: 'No foods ticked',
    );
    return '$_temp0';
  }

  @override
  String myDataMedicineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count medicines',
      one: '1 medicine',
      zero: 'No medicines',
    );
    return '$_temp0';
  }

  @override
  String myDataReminderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders',
      one: '1 reminder',
      zero: 'No reminders',
    );
    return '$_temp0';
  }

  @override
  String myDataAppointmentCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count appointments',
      one: '1 appointment',
      zero: 'No appointments',
    );
    return '$_temp0';
  }

  @override
  String myDataUnreadable(String sections) {
    return 'Some saved data could not be read: $sections. Deleting all data also removes it.';
  }

  @override
  String get myDataChangeHint =>
      'To change one item, open that section from the home screen.';

  @override
  String get myDataDeleteButton => 'Delete all my data';

  @override
  String get myDataNothingSaved => 'Nothing is saved on this phone.';

  @override
  String get myDataConfirmTitle => 'Delete all my data?';

  @override
  String get myDataConfirmBody =>
      'This removes your pregnancy date, food ticks, medicine list, reminders, appointments, questions, birth plan, saved numbers, hospital bag and MCP card photos from this phone, and turns off all reminders. This cannot be undone.\n\nIt does not change your treatment. Keep your paper prescriptions and appointment cards.';

  @override
  String get myDataConfirmAction => 'Delete everything';

  @override
  String get myDataDeleted => 'All your data was deleted.';

  @override
  String get myDataDeleteFailed => 'Could not delete. Please try again.';

  @override
  String get backupHeading => 'Keep a copy of your data';

  @override
  String get backupIntro =>
      'Your data is saved only on this phone. If the phone is lost or the app is removed, it is gone. You can save a copy as a file and keep it somewhere safe, for example your own Google Drive or another phone. You can protect the file with a password; without one, keep it private. MCP card photos are not included.';

  @override
  String get backupSaveButton => 'Save a copy';

  @override
  String get backupRestoreButton => 'Restore from a copy';

  @override
  String get backupSaved =>
      'Copy saved. Keep the file somewhere safe and private.';

  @override
  String get backupSaveFailed => 'Could not save the copy. Please try again.';

  @override
  String get backupNotBackup =>
      'This file is not a GarbhMitra copy. Nothing was changed.';

  @override
  String get backupNewerVersion =>
      'This copy was made by a newer version of GarbhMitra. Please update the app first. Nothing was changed.';

  @override
  String get backupDamaged =>
      'This copy is damaged and cannot be used. Nothing was changed.';

  @override
  String get backupUnknownDate => 'an unknown date';

  @override
  String get backupConfirmTitle => 'Replace the data on this phone?';

  @override
  String backupConfirmBody(String date) {
    return 'Everything saved in GarbhMitra on this phone will be replaced by the copy from $date.\n\nAll reminders will be switched off. Afterwards, open Medication List, Appointments and Daily reminders and switch on the ones you need.';
  }

  @override
  String get backupConfirmAction => 'Replace';

  @override
  String get backupRestored =>
      'Your copy was restored. Reminders are off: switch on the ones you need.';

  @override
  String get backupRestoreFailed =>
      'Could not restore the copy. Please try again.';

  @override
  String get homeReadyHeading => 'Be ready';

  @override
  String get homeReadyPlan => 'Birth and emergency plan';

  @override
  String get homeReadyBag => 'Hospital bag';

  @override
  String get homeReadyMcp => 'MCP card photos';

  @override
  String get homeReadyFamily => 'Share with family';

  @override
  String get roleHospital => 'Hospital';

  @override
  String get roleAsha => 'ASHA worker';

  @override
  String get roleAnm => 'ANM or nurse';

  @override
  String get roleDoctor => 'Doctor';

  @override
  String get roleFamily => 'Family';

  @override
  String get roleTransport => 'Vehicle or driver';

  @override
  String get roleOther => 'Other';

  @override
  String get planTitle => 'Birth and emergency plan';

  @override
  String get planIntro =>
      'Write down your plan now, so you and your family know what to do when labour starts or if there is an emergency. You decide what to write. It is saved only on this phone.';

  @override
  String get planContactsHeading => 'Important numbers';

  @override
  String get planContactsHint =>
      'Save the numbers of your ASHA worker, ANM, doctor, hospital and family. Tap the phone button to call.';

  @override
  String get planNoContacts => 'No numbers saved yet.';

  @override
  String get planAddContact => 'Add a number';

  @override
  String get planEditContact => 'Change number';

  @override
  String get planContactRole => 'Who is it?';

  @override
  String get planContactName => 'Name';

  @override
  String get planContactPhone => 'Phone number';

  @override
  String get planNameMissing => 'Please enter a name.';

  @override
  String get planPhoneInvalid => 'Please enter a phone number using digits.';

  @override
  String planCall(String name) {
    return 'Call $name';
  }

  @override
  String get planCallFailed => 'Could not open the phone\'s dialler.';

  @override
  String get planDeleteContact => 'Remove';

  @override
  String planDeleteContactConfirm(String name) {
    return 'Remove $name from your numbers?';
  }

  @override
  String get planPlanHeading => 'Your plan';

  @override
  String get planHospital =>
      'Hospital or health centre where you plan to give birth';

  @override
  String get planHospitalAddress => 'Its address, or how to get there';

  @override
  String get planTransport =>
      'How you will get there (vehicle, driver, ambulance)';

  @override
  String get planCompanion => 'Who will go with you';

  @override
  String get planHomeCare => 'Who will look after your home and children';

  @override
  String get planOtherNotes => 'Anything else to remember';

  @override
  String get planSave => 'Save plan';

  @override
  String get planSaved => 'Plan saved.';

  @override
  String get planSaveFailed => 'Could not save. Please try again.';

  @override
  String get planSavedOnPhone =>
      'Saved only on this phone. Keep a paper copy too.';

  @override
  String get planUnreadable =>
      'Some saved plan details could not be read. To keep them safe, changes are turned off.';

  @override
  String get warnQuickCall => 'Your saved numbers';

  @override
  String get warnQuickCallNone =>
      'Save your hospital, ASHA worker or doctor in Birth and emergency plan to call them from here.';

  @override
  String get warnOpenPlan => 'Open Birth and emergency plan';

  @override
  String get bagTitle => 'Hospital bag';

  @override
  String get bagDraftNotice =>
      'DRAFT: suggested items, not yet checked by a doctor. Follow what your hospital asks you to bring.';

  @override
  String get bagIntro =>
      'Tick things as you pack them. Keep the bag ready near the door in the last weeks.';

  @override
  String bagProgress(int done, int total) {
    return '$done of $total ready';
  }

  @override
  String get bagForYou => 'For you';

  @override
  String get bagForBaby => 'For the baby';

  @override
  String get bagYourItems => 'Your own items';

  @override
  String get bagNoCustom => 'Add anything else you want to remember.';

  @override
  String get bagAdd => 'Add an item';

  @override
  String get bagAddTitle => 'Add an item';

  @override
  String get bagAddHint => 'For example: Shawl';

  @override
  String get bagRemove => 'Remove';

  @override
  String get bagSaveFailed => 'Could not save. Please try again.';

  @override
  String get bagUnreadable =>
      'Some saved items could not be read and were left out.';

  @override
  String get mcpTitle => 'MCP card photos';

  @override
  String get mcpIntro =>
      'Take a photo of each filled page of your Mother and Child Protection (MCP) card, so the information is not lost if the card is lost. Keep the paper card too: health workers write in it.';

  @override
  String get mcpPrivacy =>
      'Photos stay only in GarbhMitra on this phone. They are not in Save a copy, and Delete all my data removes them.';

  @override
  String get mcpTakePhoto => 'Take a photo';

  @override
  String get mcpFromGallery => 'Choose a photo';

  @override
  String get mcpNone => 'No photos yet.';

  @override
  String get mcpAdded => 'Photo saved.';

  @override
  String get mcpAddFailed => 'Could not save the photo. Please try again.';

  @override
  String mcpPhotoNumber(int number) {
    return 'MCP card photo $number';
  }

  @override
  String get mcpDelete => 'Delete photo';

  @override
  String get mcpDeleteConfirm =>
      'Delete this photo from the phone? This cannot be undone.';

  @override
  String get mcpDeleteFailed => 'Could not delete the photo.';

  @override
  String get familyTitle => 'Share with family';

  @override
  String get familyIntro =>
      'Send a short summary to your husband, mother or anyone who supports you. Check it before you send. Medicines and private notes are never included.';

  @override
  String get familyIncludeDates => 'Pregnancy week and due date';

  @override
  String get familyIncludeAppointment => 'Next check-up';

  @override
  String get familyIncludePlan => 'Birth plan';

  @override
  String get familyIncludeContacts => 'Important numbers';

  @override
  String get familyPreview => 'Message';

  @override
  String get familyShareButton => 'Share';

  @override
  String get familyShareFailed => 'Could not open sharing on this phone.';

  @override
  String get familyMessageHeader => 'My pregnancy plan (from GarbhMitra):';

  @override
  String familyLineWeek(int weeks, String date) {
    return 'About $weeks weeks pregnant. Due around $date (an estimate; the doctor\'s date comes first).';
  }

  @override
  String familyLineAppointment(String title, String when) {
    return 'Next check-up: $title, $when';
  }

  @override
  String familyLineAppointmentPlace(String title, String when, String place) {
    return 'Next check-up: $title, $when, at $place';
  }

  @override
  String familyLineHospital(String text) {
    return 'Hospital: $text';
  }

  @override
  String familyLineAddress(String text) {
    return 'Address: $text';
  }

  @override
  String familyLineTransport(String text) {
    return 'Getting there: $text';
  }

  @override
  String familyLineCompanion(String text) {
    return 'Going with me: $text';
  }

  @override
  String familyLineHomeCare(String text) {
    return 'Looking after home: $text';
  }

  @override
  String familyLineOther(String text) {
    return 'Also: $text';
  }

  @override
  String get familyContactsHeader => 'Important numbers:';

  @override
  String familyLineContact(String role, String name, String phone) {
    return '$role: $name, $phone';
  }

  @override
  String familyLineEmergency(String number) {
    return 'In an emergency, call $number or go to the nearest hospital.';
  }

  @override
  String get shareAppButton => 'Tell a friend about GarbhMitra';

  @override
  String get shareAppText =>
      'I use GarbhMitra, a free pregnancy companion app made for Indian women. It keeps your information only on your phone.';

  @override
  String get myDataPlan => 'Birth plan and numbers';

  @override
  String myDataContactCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count numbers',
      one: '1 number',
      zero: 'No numbers',
    );
    return '$_temp0';
  }

  @override
  String get myDataBag => 'Hospital bag';

  @override
  String myDataBagCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items ticked',
      one: '1 item ticked',
      zero: 'Nothing ticked',
    );
    return '$_temp0';
  }

  @override
  String get myDataMcp => 'MCP card photos';

  @override
  String myDataPhotoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'No photos',
    );
    return '$_temp0';
  }

  @override
  String get homeTileLanguage => 'Language · భాష · भाषा';

  @override
  String get languageTitle => 'Language';

  @override
  String get languagePhone => 'Same as the phone';

  @override
  String get languageNote =>
      'All buttons, menus and forms are in English, Telugu and Hindi. Health information in Telugu and Hindi is still waiting to be checked by a qualified health worker. If anything is unclear, switch to English.';

  @override
  String get authPreviewEntry => 'Sign-in screens (preview)';

  @override
  String get authPreviewNotice =>
      'Preview only: sign-in is not switched on yet. No code is sent and nothing is saved.';

  @override
  String get authChangeLanguage => 'Change language';

  @override
  String get authWelcomeTitle => 'Welcome back';

  @override
  String get authWelcomeSubtitle =>
      'Sign in to continue your pregnancy journey';

  @override
  String get authRegisterTitle => 'Create your account';

  @override
  String get authRegisterSubtitle => 'Enter your mobile number to get started';

  @override
  String get authMobileLabel => 'Mobile number';

  @override
  String get authMobileHint => '10-digit number';

  @override
  String get authMobileInvalid =>
      'Enter a 10-digit mobile number that starts with 6, 7, 8 or 9.';

  @override
  String get authContinue => 'Continue';

  @override
  String get authSendCode => 'Send code';

  @override
  String get authOr => 'or';

  @override
  String get authNewUser => 'New here? Create an account';

  @override
  String get authHaveAccount => 'Already have an account? Sign in';

  @override
  String get authNumberUse => 'We will use your number only to sign you in.';

  @override
  String get authSendFailed =>
      'Could not send the code. Check your internet and try again.';

  @override
  String get authCodeTitle => 'Verify your number';

  @override
  String authCodeSentTo(String number) {
    return 'Enter the 6-digit code sent to $number';
  }

  @override
  String get authCodeLabel => '6-digit code';

  @override
  String get authCodeInvalid => 'Enter all 6 digits.';

  @override
  String get authCodeWrong =>
      'That code did not match. Please check it and try again.';

  @override
  String get authVerify => 'Verify';

  @override
  String authResendIn(String time) {
    return 'Resend code in $time';
  }

  @override
  String get authResend => 'Resend code';

  @override
  String get authResent => 'A new code has been sent.';

  @override
  String get authChangeNumber => 'Change mobile number';

  @override
  String get authProfileTitle => 'A little about you';

  @override
  String get authProfileSubtitle =>
      'Both are optional. You can change them later.';

  @override
  String get authNameLabel => 'What should we call you?';

  @override
  String get authDueDateLabel => 'Expected due date';

  @override
  String get authDueDateChoose => 'Choose date';

  @override
  String get authDueDateNotChosen => 'Not chosen';

  @override
  String get authDueDateClear => 'Clear date';

  @override
  String get authDoneTitle => 'Welcome to GarbhMitra!';

  @override
  String get authDoneBody => 'Your account is ready.';

  @override
  String get authDonePreview =>
      'This was a preview. No account was created and nothing was saved.';

  @override
  String get authGoHome => 'Go to home';

  @override
  String get authImagePhone =>
      'A phone with a green shield, surrounded by leaves';

  @override
  String get authImageRegister => 'A smiling pregnant woman holding a phone';

  @override
  String get authImageCode => 'An envelope with a green tick';

  @override
  String get authImageProfile => 'A pregnant woman sitting with her phone';

  @override
  String get authImageDone => 'A green tick surrounded by leaves';

  @override
  String get backupChooseTitle => 'Protect your copy with a password?';

  @override
  String get backupChooseBody =>
      'With a password, only someone who knows it can open the file. If you forget the password, no one can open the copy, not even GarbhMitra.';

  @override
  String get backupWithPassword => 'Use a password';

  @override
  String get backupWithoutPassword => 'No password';

  @override
  String get backupPasswordTitle => 'Choose a password';

  @override
  String get backupPasswordLabel => 'Password';

  @override
  String get backupPasswordConfirmLabel => 'Type the password again';

  @override
  String get backupPasswordTooShort => 'Use at least 8 letters or numbers.';

  @override
  String get backupPasswordMismatch => 'The two passwords are not the same.';

  @override
  String get backupPasswordWarning =>
      'Write the password down and keep it safe, away from the file. If you forget it, this copy cannot be opened.';

  @override
  String get backupPasswordShow => 'Show password';

  @override
  String get backupPasswordHide => 'Hide password';

  @override
  String get backupPasswordContinue => 'Continue';

  @override
  String get backupLocking => 'Locking your copy…';

  @override
  String get backupSavedProtected =>
      'Copy saved with a password. Keep the file and the password safe, but not together.';

  @override
  String get backupUnlockTitle => 'This copy has a password';

  @override
  String get backupUnlockBody =>
      'Type the password you chose when you saved this copy.';

  @override
  String get backupUnlockAction => 'Open';

  @override
  String get backupUnlocking => 'Opening your copy…';

  @override
  String get backupWrongPassword =>
      'That password does not open this copy. Please try again.';

  @override
  String get lockReason => 'Unlock GarbhMitra';

  @override
  String get lockTitle => 'GarbhMitra is locked';

  @override
  String get lockBody =>
      'Use your phone\'s PIN, pattern, password or fingerprint to open it.';

  @override
  String get lockUnlock => 'Unlock';

  @override
  String get lockNoScreenLockNow =>
      'Your phone no longer has a screen lock, so the app lock was switched off.';

  @override
  String lockCallEmergency(String number) {
    return 'Call $number';
  }

  @override
  String get lockHeading => 'App lock';

  @override
  String get lockSwitch => 'Lock GarbhMitra';

  @override
  String get lockSwitchHelp =>
      'Ask for your phone\'s PIN, pattern or fingerprint when GarbhMitra opens and after 5 minutes away. Useful if others use this phone. The emergency number always stays available.';

  @override
  String get lockReasonOn => 'Confirm it is you to switch on the app lock';

  @override
  String get lockReasonOff => 'Confirm it is you to switch off the app lock';

  @override
  String get lockOn => 'App lock is on.';

  @override
  String get lockOff => 'App lock is off.';

  @override
  String get lockNeedsScreenLock =>
      'Set a screen lock (PIN, pattern or password) in your phone\'s settings first.';

  @override
  String get languageWelcomeTitle => 'Choose your language';

  @override
  String get languageWelcomeNote => 'You can change it any time in My data.';

  @override
  String get languageWelcomeContinue => 'Continue';

  @override
  String get languageChangeHint => 'Change the language of the app';

  @override
  String get medicalReviewPendingNotice =>
      'The health information on this screen has not yet been checked in this language by a qualified health worker. If anything is unclear, ask your doctor, nurse or ASHA worker, or switch to English in My data.';

  @override
  String get homeTileReadings => 'My readings';

  @override
  String get readingsTitle => 'My readings';

  @override
  String readingsNotice(String number) {
    return 'Only for readings your doctor or nurse asked you to take. GarbhMitra saves them as you type them and does not say whether a reading is normal. If a reading worries you, contact your doctor. In an emergency, call $number.';
  }

  @override
  String get readingsAdd => 'Add a reading';

  @override
  String get readingsNone => 'No readings yet.';

  @override
  String get readingsKindBp => 'Blood pressure';

  @override
  String get readingsKindSugar => 'Blood sugar';

  @override
  String get readingsKindWeight => 'Weight';

  @override
  String get readingsKindOther => 'Other';

  @override
  String get readingsSystolic => 'Upper number (systolic)';

  @override
  String get readingsDiastolic => 'Lower number (diastolic)';

  @override
  String get readingsSugarValue => 'Blood sugar (mg/dL)';

  @override
  String get readingsSugarTiming => 'When was it taken?';

  @override
  String get readingsTimingFasting => 'Fasting';

  @override
  String get readingsTimingAfterMeal => 'After a meal';

  @override
  String get readingsTimingOther => 'Other time';

  @override
  String get readingsWeightValue => 'Weight (kg)';

  @override
  String get readingsOtherLabel => 'What did you measure?';

  @override
  String get readingsOtherValue => 'Value, as shown';

  @override
  String get readingsNote => 'Note (optional)';

  @override
  String get readingsWhen => 'Date and time';

  @override
  String get readingsErrorMissing => 'Please fill in the reading.';

  @override
  String get readingsErrorCheck => 'Please check the number you typed.';

  @override
  String get readingsErrorTooLong => 'This is too long.';

  @override
  String get readingsDeleteTitle => 'Delete this reading?';

  @override
  String get readingsSaveFailed =>
      'Could not save. Your readings were not changed.';

  @override
  String get readingsUnreadable =>
      'Some saved readings could not be read. To keep them safe, changes are turned off.';

  @override
  String get readingsClearUnreadableBody =>
      'Clearing removes all saved readings from this phone.';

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
    return '$value kg';
  }

  @override
  String readingsValueOther(String label, String value) {
    return '$label: $value';
  }

  @override
  String get homeReadyContractions => 'Contraction timer';

  @override
  String get contractionsTitle => 'Contraction timer';

  @override
  String contractionsNotice(String number) {
    return 'This only records times, to show your doctor, nurse or ASHA worker. It does not tell you when to go to hospital: follow what they told you. If you are worried, do not wait: go to hospital or call $number.';
  }

  @override
  String get contractionsStart => 'Tap when it starts';

  @override
  String get contractionsStop => 'Tap when it ends';

  @override
  String contractionsRunning(String time) {
    return 'Timing: $time';
  }

  @override
  String get contractionsNone =>
      'No contractions recorded yet. Tap the button when one starts, and again when it ends.';

  @override
  String contractionsItem(String time, String length) {
    return '$time: lasted $length';
  }

  @override
  String contractionsGap(String gap) {
    return '$gap after the one before';
  }

  @override
  String contractionsMinSec(String minutes, String seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get contractionsShare => 'Share the times';

  @override
  String get contractionsClear => 'Clear all';

  @override
  String get contractionsClearTitle => 'Clear all recorded times?';

  @override
  String get contractionsShareHeader => 'Contraction times (from GarbhMitra):';

  @override
  String contractionsShareLineFirst(String time, String length) {
    return '$time: lasted $length';
  }

  @override
  String contractionsShareLine(String time, String length, String gap) {
    return '$time: lasted $length, $gap after the one before';
  }

  @override
  String get contractionsSaveFailed => 'Could not save the time.';

  @override
  String get contractionsUnreadable =>
      'Some saved times could not be read. To keep them safe, the timer is turned off until you clear them.';

  @override
  String get homeTileDoctorSummary => 'Summary for my doctor';

  @override
  String get doctorTitle => 'Summary for my doctor';

  @override
  String get doctorIntro =>
      'Show this to your doctor, nurse or ASHA worker, or share it. Choose what to include. It has only what you typed into GarbhMitra.';

  @override
  String get doctorPrivacy =>
      'It includes health details. Share it only with people you trust.';

  @override
  String get doctorIncludeDates => 'Pregnancy date';

  @override
  String get doctorIncludeAppointments => 'Upcoming appointments';

  @override
  String get doctorIncludeMedicines => 'My medicines, as I wrote them';

  @override
  String get doctorIncludeQuestions => 'My questions';

  @override
  String get doctorIncludeReadings => 'My readings (latest 20)';

  @override
  String get doctorShowFull => 'Show on full screen';

  @override
  String get doctorShare => 'Share';

  @override
  String get doctorHeader =>
      'My notes for the doctor (typed by me in GarbhMitra, not a medical record):';

  @override
  String doctorLineWeek(int weeks) {
    return 'About $weeks weeks pregnant (estimate from the app)';
  }

  @override
  String get doctorAppointmentsHeader => 'Upcoming appointments:';

  @override
  String doctorLineAppointment(String title, String when) {
    return '- $title, $when';
  }

  @override
  String get doctorMedicinesHeader => 'Medicines I wrote down:';

  @override
  String doctorLineMedicine(String name, String instructions) {
    return '- $name: $instructions';
  }

  @override
  String doctorLineMedicineReason(String reason) {
    return '  Reason I was told: $reason';
  }

  @override
  String doctorLineMedicinePrescriber(String name) {
    return '  Prescribed by: $name';
  }

  @override
  String doctorLineMedicineTimes(String times) {
    return '  My reminder times: $times';
  }

  @override
  String get doctorQuestionsHeader => 'Questions I want to ask:';

  @override
  String doctorLineQuestion(String text) {
    return '- $text';
  }

  @override
  String get doctorReadingsHeader => 'My readings:';

  @override
  String doctorLineReading(String when, String kind, String value) {
    return '- $when: $kind $value';
  }

  @override
  String get doctorNothing => 'Nothing chosen to include.';

  @override
  String get reportButton => 'Report a problem with this page';

  @override
  String get reportTitle => 'Report a problem';

  @override
  String reportEmergency(String number) {
    return 'If you feel unwell, do not wait for a reply: call $number or go to the nearest hospital.';
  }

  @override
  String get reportKindWrong => 'Wrong or unsafe information';

  @override
  String get reportKindUnclear => 'Hard to understand';

  @override
  String get reportKindTranslation => 'Translation problem';

  @override
  String get reportKindOther => 'Something else';

  @override
  String get reportDetailsLabel => 'What is wrong? (optional)';

  @override
  String get reportDetailsHint =>
      'Please do not write your own health details.';

  @override
  String get reportSend => 'Send';

  @override
  String get reportFailed => 'Could not open sharing on this phone.';

  @override
  String get reportMessageHeader => 'GarbhMitra: problem report';

  @override
  String reportMessageTo(String email) {
    return 'Please send to: $email';
  }

  @override
  String reportMessagePage(String page) {
    return 'Page: $page';
  }

  @override
  String reportMessageLanguage(String language) {
    return 'Language: $language';
  }

  @override
  String reportMessageVersion(String version) {
    return 'App version: $version';
  }

  @override
  String reportMessageProblem(String problem) {
    return 'Problem: $problem';
  }

  @override
  String reportMessageDetails(String details) {
    return 'Details: $details';
  }

  @override
  String get myDataReadings => 'My readings';

  @override
  String get myDataContractions => 'Contraction times';

  @override
  String myDataCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved',
      one: '1 saved',
      zero: 'Nothing saved',
    );
    return '$_temp0';
  }

  @override
  String get showcaseBanner =>
      'Showcase version, for demonstration only. It may show sample data. GarbhMitra is not yet ready for real use.';

  @override
  String get showcaseFill => 'Fill with sample data';

  @override
  String get showcaseFillTitle =>
      'Replace the data on this phone with sample data?';

  @override
  String get showcaseFillBody =>
      'Everything saved in GarbhMitra on this phone will be replaced by clearly marked example entries, so every screen can be shown. No reminders will be switched on.';

  @override
  String get showcaseFilled => 'Sample data added.';

  @override
  String get roleAmbulance => 'Ambulance';

  @override
  String get roleBloodDonor => 'Blood donor';

  @override
  String get homeReadyEmergency => 'Emergency card';

  @override
  String get emergencyCardTitle => 'Emergency card';

  @override
  String get emergencyCardNotice =>
      'This card shows only what you typed yourself. In an emergency, call 112 first. Keep your details up to date.';

  @override
  String get emergencyCardEmpty =>
      'Nothing is saved yet. Add your hospital, transport and phone numbers so they are ready in one place.';

  @override
  String get emergencyCardAdd => 'Add my details';

  @override
  String get emergencyCardEdit => 'Change my details';

  @override
  String get emergencyCardShare => 'Share this card';

  @override
  String get emergencyCardNumbers => 'Phone numbers';

  @override
  String get emergencyCardShareFailed => 'Could not open the share screen.';

  @override
  String get homeWorkMode => 'Working days';

  @override
  String get workTitle => 'Working days';

  @override
  String get workNotice =>
      'These reminders repeat only on the days and times you choose. The app does not decide how often you should drink, rest or walk. If your doctor has told you to limit drinks or activity, follow that. Ask your employer or HR about workplace rules.';

  @override
  String get workWeekHeading => 'My pregnancy week';

  @override
  String get workNoDate =>
      'Add your pregnancy date in the Timeline to see your week here.';

  @override
  String get workDaysHeading => 'My working days';

  @override
  String get workDaysHint => 'The reminders below ring only on these days.';

  @override
  String get workRemindersHeading => 'Reminders for my working days';

  @override
  String get workAdd => 'Add a reminder';

  @override
  String get workNone => 'No reminders for working days yet.';

  @override
  String get workNoDays => 'Choose at least one working day first.';

  @override
  String get workAppointmentsHeading => 'My appointments';

  @override
  String get workNoAppointments => 'No upcoming appointments.';

  @override
  String get workOpenAppointments => 'Open appointments';

  @override
  String get workSaveFailed => 'Could not save. Nothing was changed.';

  @override
  String get workUnreadable =>
      'Your saved working days could not be read. To keep them safe, changes are turned off.';

  @override
  String get workClearUnreadableBody =>
      'Your saved working days could not be read. Clearing removes the working days and their reminders from this phone. This cannot be undone.';

  @override
  String get roleAnganwadi => 'Anganwadi worker';

  @override
  String get homeTileAnganwadi => 'My Anganwadi ration';

  @override
  String get rationTitle => 'My Anganwadi ration';

  @override
  String get rationNotice =>
      'This page shows what one Andhra Pradesh government order says. Food and rules can change, and can be different in your area. Ask your Anganwadi worker what you will get. This is not medical or nutrition advice.';

  @override
  String get rationOnlyAp =>
      'Only Andhra Pradesh and Telangana are covered so far. In another state, ask your Anganwadi worker.';

  @override
  String get rationSourceHeading => 'Where this comes from';

  @override
  String get rationSourceBody =>
      'Andhra Pradesh Government order G.O.Ms.No.16, dated 26 Nov 2019 (Y.S.R. Sampurna Poshana), Annexure II. It lists food for pregnant women and breastfeeding mothers for 25 days each month. It was written for 77 listed tribal mandals. We could not confirm whether it still applies today or has been extended to other areas.';

  @override
  String get rationChartHeading => 'What the order lists, every month';

  @override
  String get rationHot =>
      'A hot cooked meal at the Anganwadi centre, every day for 25 days: rice 125 g, dal 30 g, oil 16 g, vegetables 50 g, with condiments';

  @override
  String get rationEgg => '1 egg every day for 25 days';

  @override
  String get rationMilk => '200 ml milk every day for 25 days';

  @override
  String get rationThrHeading => 'Take-home ration, one item each week';

  @override
  String get rationWeek1 => 'Week 1: multigrain atta or wheat flour, 2 kg';

  @override
  String get rationWeek2 => 'Week 2: groundnut chikki, 500 g';

  @override
  String get rationWeek3 =>
      'Week 3: ragi flour or wheat flour 500 g, and jaggery 500 g';

  @override
  String get rationWeek4 => 'Week 4: til laddu, 500 g';

  @override
  String get rationSameEveryMonth =>
      'The source lists the same food for every month. It does not give a different list for each month of pregnancy.';

  @override
  String get rationAskWorker =>
      'Ask your Anganwadi worker: What will I get this month? On which days? Which papers do I need?';

  @override
  String get rationMandalHeading => 'Is my mandal on the order\'s list?';

  @override
  String get rationMandalHint =>
      'The order names 77 mandals. District names are as written in 2019; districts have changed since. Tap a district to see its mandals.';

  @override
  String rationMandalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mandals',
      one: '1 mandal',
    );
    return '$_temp0';
  }

  @override
  String get rationMandalNote =>
      'If your mandal is not listed, you may still get food from your Anganwadi centre. Ask your Anganwadi worker.';

  @override
  String get rationMyHeading => 'My record';

  @override
  String get rationMyHint =>
      'Tick the months of pregnancy when you received your ration. This is only your own note.';

  @override
  String rationMonth(int n) {
    return 'Month $n';
  }

  @override
  String get rationClearTicks => 'Clear ticks';

  @override
  String get rationSaveFailed => 'Could not save. Nothing was changed.';

  @override
  String get rationUnreadable =>
      'Your saved ticks could not be read. To keep them safe, changes are turned off.';

  @override
  String get rationContactHeading => 'My Anganwadi worker';

  @override
  String get rationContactNone => 'No Anganwadi worker number saved yet.';

  @override
  String get rationContactAdd => 'Add Anganwadi worker number';

  @override
  String get rationFindHeading => 'Find an Anganwadi centre';

  @override
  String get rationFindBody =>
      'We do not have a list of centres that we are allowed to show. Your Anganwadi worker or ASHA can tell you your nearest centre. Andhra Pradesh also has an online search by district, project and sector.';

  @override
  String get rationFindLink => 'Open the official search';

  @override
  String get rationLinkFailed => 'Could not open the link.';

  @override
  String get rationApSourceBody =>
      'Andhra Pradesh Women Development and Child Welfare Department, Saksham Anganwadi and Poshan 2.0 page, read on 14 Nov 2026. The page is not dated. It lists the monthly take-home ration for pregnant women and breastfeeding mothers.';

  @override
  String get rationApMonthly =>
      'Every month: rice 3 kg, dal 1 kg, oil 500 ml, 25 eggs';

  @override
  String get rationApMilk => 'Milk: 5 litres a month';

  @override
  String get rationApKitNon =>
      'Nutrition kit in non-tribal areas: rice flakes 1 kg, ragi flour 2 kg, jaggery 250 g, groundnut chikki 250 g, dry dates 250 g';

  @override
  String get rationApKitTribal =>
      'Nutrition kit in tribal areas: multigrain atta 2 kg, ragi flour 1 kg, jaggery 500 g, groundnut chikki 500 g, dry dates 500 g';

  @override
  String get rationApWhen =>
      'The page says the ration is handed out twice a month, preferably on the first and third Friday, and that supplementary nutrition is given on about 25 days a month.';

  @override
  String get rationOlderHeading => 'An older order (2019, some tribal mandals)';

  @override
  String get rationOlderNote =>
      'This 2019 order was written for 77 named tribal mandals. We could not confirm that it is still in force, and the current page above does not repeat it.';

  @override
  String get rationStateHeading => 'Which state?';

  @override
  String get rationStateAp => 'Andhra Pradesh';

  @override
  String get rationStateTs => 'Telangana';

  @override
  String get rationChooseState =>
      'Choose your state to see what its official source says.';

  @override
  String get rationTsSourceBody =>
      'Government of Telangana, Women Development and Child Welfare Department, ArogyaLaxmi programme page (One Full Meal for pregnant and breastfeeding women), read on 13 Nov 2026. The page is not dated, so we could not confirm the food is the same today.';

  @override
  String get rationTsHot =>
      'A hot cooked meal at the Anganwadi centre, 25 days a month: rice 150 g, dal 30 g, oil 16 g, vegetables 50 g, with condiments';

  @override
  String get rationTsEgg =>
      '1 egg a day: 30 eggs a month, of which 25 are served at the centre';

  @override
  String get rationTsMilk =>
      '200 ml milk a day: served on 25 days, and as curd on 5 other days';

  @override
  String get rationTsAtCentre =>
      'The page says the meal is eaten at the Anganwadi centre and is not taken home.';

  @override
  String get rationTsCoverage =>
      'The page says the programme reached all 149 child development projects in the State after 2015. Ask your Anganwadi worker whether your centre serves the meal.';

  @override
  String get rationTsEnrol =>
      'The page says pregnant and breastfeeding women enrolled at an Anganwadi centre get the meal. Ask your Anganwadi worker or ASHA how to enrol.';

  @override
  String get finderDistrict => 'District';

  @override
  String get finderProject => 'ICDS project';

  @override
  String get finderSector => 'Sector';

  @override
  String get finderChoose => 'Choose';

  @override
  String get finderPickDistrict => 'Choose a district first.';

  @override
  String get finderPickProject => 'Now choose the project.';

  @override
  String get finderPickSector => 'Now choose the sector.';

  @override
  String finderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count centres listed',
      one: '1 centre listed',
    );
    return '$_temp0';
  }

  @override
  String finderCentre(String name, String id) {
    return '$name (code $id)';
  }

  @override
  String finderSource(String month) {
    return 'Centre names: Telangana Women Development and Child Welfare Department, through Open Data Telangana (Government Open Data License - India), report of $month. The list may be out of date or incomplete, and it gives no distances.';
  }

  @override
  String get finderLoadFailed =>
      'Could not load the centre list on this phone.';

  @override
  String get rationTsFindBody =>
      'Choose your district, project and sector to see the Anganwadi centres listed there. Your Anganwadi worker or ASHA can confirm which one is nearest to you.';
}
