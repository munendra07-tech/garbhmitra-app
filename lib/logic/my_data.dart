// Gathers what GarbhMitra has saved on this phone, and deletes all of it.
// Used by the "My data" screen (instructions sections 4H and 10).

import 'package:shared_preferences/shared_preferences.dart';

import '../data/app_language.dart';
import '../data/contraction.dart';
import '../data/reading.dart';
import 'app_lock.dart';
import '../data/anganwadi_ration_store.dart';
import '../data/appointment_store.dart';
import '../data/birth_plan.dart';
import '../data/doctor_question.dart';
import '../data/food_choices_store.dart';
import '../data/food_content.dart';
import '../data/hospital_bag.dart';
import '../data/mcp_photos.dart';
import '../data/medication_store.dart';
import '../data/personal_reminder.dart';
import '../data/pregnancy_date_store.dart';
import '../data/reminder_store.dart';
import '../data/work_mode.dart';
import 'notification_service.dart';

/// Sections of saved data (shown translated on the screen).
enum MyDataSection {
  pregnancyDate,
  medicines,
  medicineReminders,
  appointments,
  personalReminders,
  questions,
  birthPlan,
  hospitalBag,
  workMode,
  anganwadiRation,
  readings,
  contractions,
}

class MyDataSummary {
  final PregnancyDateRecord? pregnancyDate;
  final DietType diet;
  final int foodTicks;
  final int medicines;
  final int medicineReminders;
  final int appointments;
  final int personalReminders;
  final int questions;
  final bool hasPlan;
  final int contacts;
  final int bagTicked;
  final int mcpPhotos;
  final int readings;
  final int contractions;
  final int workReminders;
  final int rationMonths;

  /// Sections whose saved data could not be fully read.
  final List<MyDataSection> unreadable;

  const MyDataSummary({
    required this.pregnancyDate,
    required this.diet,
    required this.foodTicks,
    required this.medicines,
    required this.medicineReminders,
    required this.appointments,
    required this.personalReminders,
    required this.questions,
    this.hasPlan = false,
    this.contacts = 0,
    this.bagTicked = 0,
    this.mcpPhotos = 0,
    this.readings = 0,
    this.contractions = 0,
    this.workReminders = 0,
    this.rationMonths = 0,
    required this.unreadable,
  });

  bool get isEmpty =>
      pregnancyDate == null &&
      foodTicks == 0 &&
      medicines == 0 &&
      medicineReminders == 0 &&
      appointments == 0 &&
      personalReminders == 0 &&
      questions == 0 &&
      !hasPlan &&
      contacts == 0 &&
      bagTicked == 0 &&
      mcpPhotos == 0 &&
      readings == 0 &&
      contractions == 0 &&
      workReminders == 0 &&
      rationMonths == 0 &&
      unreadable.isEmpty;
}

class MyData {
  static Future<MyDataSummary> load() async {
    final date = await PregnancyDateStore.load();
    final food = await FoodChoicesStore.load();
    final meds = await MedicationStore.load();
    final rems = await ReminderStore.load();
    final appts = await AppointmentStore.load();
    final personal = await PersonalReminderStore.load();
    final questions = await DoctorQuestionStore.load();
    final readings = await ReadingStore.load();
    final contractions = await ContractionStore.load();
    final work = await WorkModeStore.load();
    final ration = await RationStore.load();
    final plan = await BirthPlanStore.load();
    final bag = await HospitalBagStore.load();
    var photos = 0;
    try {
      photos = (await McpPhotoStore.list()).length;
    } catch (_) {}
    return MyDataSummary(
      pregnancyDate: date.record,
      diet: food.diet,
      foodTicks: food.atHome.length,
      medicines: meds.entries.length,
      medicineReminders: rems.entries.length,
      appointments: appts.entries.length,
      personalReminders: personal.entries.length,
      questions: questions.entries.length,
      hasPlan: !plan.plan.isEmpty,
      contacts: plan.contacts.length,
      bagTicked: bag.bag.tickedCount,
      mcpPhotos: photos,
      readings: readings.entries.length,
      contractions: contractions.entries.length,
      workReminders: work.mode.reminders.length +
          (work.mode.days.isEmpty ? 0 : 1),
      rationMonths: ration.months.length,
      unreadable: [
        if (date.hadProblem) MyDataSection.pregnancyDate,
        if (meds.hadProblem) MyDataSection.medicines,
        if (rems.hadProblem) MyDataSection.medicineReminders,
        if (appts.hadProblem) MyDataSection.appointments,
        if (personal.hadProblem) MyDataSection.personalReminders,
        if (questions.hadProblem) MyDataSection.questions,
        if (readings.hadProblem) MyDataSection.readings,
        if (contractions.hadProblem) MyDataSection.contractions,
        if (plan.hadProblem) MyDataSection.birthPlan,
        if (bag.hadProblem) MyDataSection.hospitalBag,
        if (work.hadProblem) MyDataSection.workMode,
        if (ration.hadProblem) MyDataSection.anganwadiRation,
      ],
    );
  }

  /// Cancels all notifications, then removes everything this app saved on
  /// the phone. Every value in this app's storage is the user's own data,
  /// so all of it is cleared (this also covers any older or unreadable
  /// entries). [cancelNotifications] can be replaced in tests.
  static Future<void> deleteAll({
    Future<void> Function() cancelNotifications = NotificationService.cancelAll,
    Future<void> Function() deletePhotos = McpPhotoStore.deleteAll,
    bool keepLanguage = false,
  }) async {
    await cancelNotifications();
    final prefs = await SharedPreferences.getInstance();
    final language = prefs.getString('app_language_v1');
    await prefs.clear();
    // MCP card photos are files, not in storage above.
    await deletePhotos();
    if (keepLanguage && language != null) {
      // Used by "Fill with sample data" (showcase build).
      await prefs.setString('app_language_v1', language);
    } else {
      // The language choice was cleared too: back to English.
      AppLanguages.reset();
    }
    // The app lock setting was cleared too.
    AppLock.reset();
  }
}
