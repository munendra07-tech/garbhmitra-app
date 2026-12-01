import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/medication_entry.dart';

void main() {
  test('empty name is rejected', () {
    expect(MedicationEntry.validate(name: '  ', instructions: 'x'), isNotNull);
  });

  test('empty instructions are rejected', () {
    expect(MedicationEntry.validate(name: 'x', instructions: ''), isNotNull);
  });

  test('valid input is accepted', () {
    expect(MedicationEntry.validate(name: 'x', instructions: 'y'), isNull);
  });

  test('instructions are saved and loaded exactly as typed', () {
    final created = DateTime(2026, 10, 1);
    final entry = MedicationEntry(
      id: '1',
      name: 'Sample medicine',
      instructions: '1 tablet at night\nafter food',
      reason: 'As told by doctor',
      prescribedBy: 'Dr Sample',
      source: InfoSource.copiedFromPrescription,
      lastCheckedWithDoctor: DateTime(2026, 10, 5),
      createdAt: created,
    );
    final back = MedicationEntry.fromJson(entry.toJson());
    expect(back.instructions, '1 tablet at night\nafter food');
    expect(back.name, 'Sample medicine');
    expect(back.source, InfoSource.copiedFromPrescription);
    expect(back.lastCheckedWithDoctor, DateTime(2026, 10, 5));
    expect(back.createdAt, created);
  });

  test('missing or unknown fields load safely', () {
    final back = MedicationEntry.fromJson({'source': 'something-new'});
    expect(back.source, InfoSource.other);
    expect(back.reason, isNull);
    expect(back.lastCheckedWithDoctor, isNull);
  });
}