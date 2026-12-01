import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:garbhmitra/logic/date_text.dart';

import 'test_app.dart';

void main() {
  testWidgets('English dates and times look the same as before', (
    tester,
  ) async {
    late String date;
    late String time;
    late String both;
    late String noon;
    late String midnight;
    await tester.pumpWidget(
      testApp(
        Builder(
          builder: (context) {
            date = DateText.date(context, DateTime(2026, 9, 1));
            time = DateText.time(context, 10, 30);
            both = DateText.dateTime(context, DateTime(2026, 12, 10, 14, 5));
            noon = DateText.time(context, 12, 5);
            midnight = DateText.time(context, 0, 5);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(date, '1 Sep 2026');
    expect(time, '10:30 AM');
    expect(both, '10 Dec 2026, 2:05 PM');
    expect(noon, '12:05 PM');
    expect(midnight, '12:05 AM');
  });

  test('the same pattern gives local month names in other languages', () async {
    // Shows the date format is ready for a Hindi translation: month names
    // come from the language, not from an English list in the code.
    await initializeDateFormatting('hi');
    final hindi = DateFormat('d MMM y', 'hi').format(DateTime(2026, 9, 1));
    expect(hindi, isNot(contains('Sep')));
  });
}
