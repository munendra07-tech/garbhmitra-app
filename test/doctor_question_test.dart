import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/data/doctor_question.dart';
import 'package:garbhmitra/logic/my_data.dart';
import 'package:garbhmitra/screens/questions_screen.dart';

import 'test_app.dart';

DoctorQuestion _q(String id, String text, {bool asked = false}) =>
    DoctorQuestion(
      id: id,
      text: text,
      asked: asked,
      createdAt: DateTime(2026, 11, 1),
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('model and store', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('text is trimmed, line breaks kept, long text shortened', () {
      expect(DoctorQuestion.clean('  a\nb  '), 'a\nb');
      expect(DoctorQuestion.clean('x' * 500).length, DoctorQuestion.maxLength);
    });

    test('empty text is invalid', () {
      expect(_q('1', '  ').isValid, isFalse);
      expect(_q('1', 'Is this normal?').isValid, isTrue);
    });

    test('saved questions load back exactly', () async {
      await DoctorQuestionStore.save([
        _q('1', 'Line one\nline two', asked: true),
      ]);
      final r = await DoctorQuestionStore.load();
      expect(r.hadProblem, isFalse);
      expect(r.entries.single.text, 'Line one\nline two');
      expect(r.entries.single.asked, isTrue);
    });

    test('corrupt data is reported and not overwritten', () async {
      SharedPreferences.setMockInitialValues({'doctor_questions_v1': '{'});
      final r = await DoctorQuestionStore.load();
      expect(r.hadProblem, isTrue);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('doctor_questions_v1'), '{');
    });

    test('My data counts questions', () async {
      await DoctorQuestionStore.save([_q('1', 'A'), _q('2', 'B')]);
      expect((await MyData.load()).questions, 2);
    });
  });

  group('screen', () {
    testWidgets('empty list shows hint and Add button', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const QuestionsScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('No questions yet'), findsOneWidget);
      expect(find.text('Add question'), findsOneWidget);
    });

    testWidgets('adding a question saves it', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(testApp(const QuestionsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add question'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), '  Is this normal?  ');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Is this normal?'), findsOneWidget);
      expect(find.text('1 question to ask'), findsOneWidget);
      final r = await DoctorQuestionStore.load();
      expect(r.entries.single.text, 'Is this normal?');
    });

    testWidgets('ticking moves a question to Already asked', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({});
      await DoctorQuestionStore.save([_q('1', 'First'), _q('2', 'Second')]);
      await tester.pumpWidget(testApp(const QuestionsScreen()));
      await tester.pumpAndSettle();
      await tester.tap(find.text('First'));
      await tester.pumpAndSettle();
      expect(find.text('Already asked'), findsOneWidget);
      expect(find.text('1 question to ask'), findsOneWidget);

      await tester.tap(find.text('Remove asked'));
      await tester.pumpAndSettle();
      final r = await DoctorQuestionStore.load();
      expect(r.entries.map((q) => q.text), ['Second']);
    });

    testWidgets('unreadable data turns off changes', (tester) async {
      usePhoneSize(tester);
      SharedPreferences.setMockInitialValues({'doctor_questions_v1': 'x'});
      await tester.pumpWidget(testApp(const QuestionsScreen()));
      await tester.pumpAndSettle();
      expect(find.textContaining('could not be read'), findsOneWidget);
      expect(find.text('Add question'), findsNothing);
    });
  });
}
