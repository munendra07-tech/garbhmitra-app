// Showcase build: for showing GarbhMitra to experts, partners and possible
// reviewers before the pilot (owner decision, 11 Nov 2026).
//
// Built with:  flutter build apk --release --dart-define=SHOWCASE=true
// In that build only, the home screen says it is a showcase version, and
// My data offers "Fill with sample data" so every screen can be shown
// filled in. The normal app has neither.
//
// The sample data is clearly fake ("Example ..." names, 0000 phone
// numbers, no real medicine names) and no reminders are switched on, so
// nothing rings on a demo phone.

import 'package:shared_preferences/shared_preferences.dart';

import '../data/anganwadi_content.dart';
import '../data/anganwadi_ration_store.dart';
import '../data/appointment.dart';
import '../data/appointment_store.dart';
import '../data/birth_plan.dart';
import '../data/doctor_question.dart';
import '../data/food_choices_store.dart';
import '../data/food_content.dart';
import '../data/hospital_bag.dart';
import '../data/medication_entry.dart';
import '../data/medication_store.dart';
import '../data/personal_reminder.dart';
import '../data/pregnancy_date_store.dart';
import '../data/reading.dart';
import '../data/work_mode.dart';

/// True only in a build made with --dart-define=SHOWCASE=true.
const bool kShowcase = bool.fromEnvironment('SHOWCASE');

class SampleData {
  /// Replaces everything saved in the app with sample data. Notifications
  /// are cancelled first by the caller (My data), and none are scheduled.
  static Future<void> fill({DateTime? now}) async {
    final today = now ?? DateTime.now();
    final prefs = await SharedPreferences.getInstance();
    final language = prefs.getString('app_language_v1');
    await prefs.clear();
    // Keep the language she chose.
    if (language != null) await prefs.setString('app_language_v1', language);

    DateTime day(int days, [int hour = 10]) =>
        DateTime(today.year, today.month, today.day + days, hour);

    // About 20 weeks pregnant.
    await PregnancyDateStore.save(
      PregnancyDateRecord(DateKind.lmp, day(-20 * 7, 0)),
    );

    await AppointmentStore.save([
      Appointment(
        id: 'sample-a1',
        title: 'Example: check-up at the health centre',
        when: day(5),
        place: 'Example Primary Health Centre',
        notificationId: 900001,
      ),
      Appointment(
        id: 'sample-a2',
        title: 'Example: scan',
        when: day(19, 11),
        notificationId: 900002,
      ),
    ]);

    await MedicationStore.save([
      MedicationEntry(
        id: 'sample-m1',
        name: 'Example medicine',
        instructions:
            'Example: copy the instructions exactly as written '
            'on your prescription',
        reason: 'Example: what your doctor told you',
        prescribedBy: 'Example doctor',
        createdAt: day(-10),
      ),
    ]);

    await PersonalReminderStore.save(const [
      PersonalReminder(
        id: 900010,
        kind: PersonalReminderKind.water,
        hour: 11,
        minute: 0,
        enabled: false,
      ),
      PersonalReminder(
        id: 900011,
        kind: PersonalReminderKind.walk,
        hour: 17,
        minute: 30,
        enabled: false,
      ),
    ]);

    await DoctorQuestionStore.save([
      DoctorQuestion(
        id: 'sample-q1',
        text: 'Example: Which tests do I need at my next check-up?',
        createdAt: day(-2),
      ),
      DoctorQuestion(
        id: 'sample-q2',
        text: 'Example: Where should I go if I need help at night?',
        createdAt: day(-1),
      ),
    ]);

    await ReadingStore.save([
      Reading(
        id: 'sample-r1',
        kind: ReadingKind.bloodPressure,
        takenAt: day(-3, 9),
        systolic: 112,
        diastolic: 72,
      ),
      Reading(
        id: 'sample-r2',
        kind: ReadingKind.weight,
        takenAt: day(-3, 9),
        weightKg: 58,
      ),
      Reading(
        id: 'sample-r3',
        kind: ReadingKind.bloodSugar,
        takenAt: day(-1, 8),
        sugar: 90,
        sugarTiming: SugarTiming.fasting,
        note: 'Example note',
      ),
    ]);

    await BirthPlanStore.savePlan(
      const BirthPlan(
        hospital: 'Example District Hospital',
        hospitalAddress: 'Example: near the bus stand',
        transport: 'Example: free ambulance or a neighbour\'s auto',
        companion: 'Example: my mother',
        homeCare: 'Example: my sister-in-law',
      ),
    );
    await BirthPlanStore.saveContacts(const [
      SavedContact(
        id: 'sample-c1',
        role: ContactRole.asha,
        name: 'Example ASHA worker',
        phone: '0000000000',
      ),
      SavedContact(
        id: 'sample-c2',
        role: ContactRole.hospital,
        name: 'Example hospital',
        phone: '0000000001',
      ),
      SavedContact(
        id: 'sample-c3',
        role: ContactRole.ambulance,
        name: 'Example ambulance',
        phone: '0000000002',
      ),
      SavedContact(
        id: 'sample-c4',
        role: ContactRole.anganwadi,
        name: 'Example Anganwadi worker',
        phone: '0000000003',
      ),
    ]);

    // Working days: Monday to Friday, with reminders left switched off.
    await WorkModeStore.save(
      const WorkMode(
        days: {1, 2, 3, 4, 5},
        reminders: [
          WorkReminder(
            slot: 1,
            kind: PersonalReminderKind.water,
            hour: 11,
            minute: 0,
            enabled: false,
          ),
          WorkReminder(
            slot: 2,
            kind: PersonalReminderKind.restBreak,
            hour: 15,
            minute: 0,
            enabled: false,
          ),
        ],
      ),
    );

    // Her own record of months she received ration (example only).
    await RationStore.save({1, 2, 3, 4});
    await RationStore.saveState(AnganwadiState.andhraPradesh);

    await HospitalBagStore.save(
      HospitalBag(
        ticked: HospitalBagContent.suggestions.take(4).map((s) => s.id).toSet(),
      ),
    );

    // A couple of foods from each group, so meal ideas have something.
    final foods = FoodLibrary.forDiet(DietType.vegetarian);
    final picks = <String>{
      for (final g in FoodGroup.values)
        ...foods.where((f) => f.group == g).take(2).map((f) => f.name),
    };
    await FoodChoicesStore.save(FoodChoices(DietType.vegetarian, picks));
  }
}
