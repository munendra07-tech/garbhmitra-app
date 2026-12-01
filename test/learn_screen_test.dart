import 'package:flutter_test/flutter_test.dart';
import 'package:garbhmitra/data/learn_content.dart';
import 'package:garbhmitra/logic/read_aloud.dart';
import 'package:garbhmitra/screens/learn_screen.dart';

import 'test_app.dart';

void main() {
  for (final id in ['movement', 'sleep']) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('$id topic shows points, numbered sources and licence line '
          '(text x$scale)', (tester) async {
        usePhoneSize(tester);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final topic = LearnLibrary.byId(id)!;
        await tester.pumpWidget(testApp(LearnTopicScreen(topic: topic)));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        expect(
          find.text('DRAFT: not yet reviewed by a doctor'),
          findsOneWidget,
        );
        expect(find.text(topic.sections.first.heading), findsOneWidget);
        expect(find.textContaining('Sources: '), findsWidgets);

        await tester.scrollUntilVisible(
          find.text('Where this comes from'),
          300,
        );
        final used = topic.usedSources;
        await tester.scrollUntilVisible(
          find.textContaining('1. ${used.first.label}'),
          300,
        );
        expect(find.textContaining('1. ${used.first.label}'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.textContaining('Open Government Licence v3.0'),
          300,
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('Read aloud speaks the points, without source numbers', (
    tester,
  ) async {
    usePhoneSize(tester);
    final speech = _FakeSpeech();
    await tester.pumpWidget(
      testApp(
        LearnTopicScreen(topic: LearnLibrary.byId('sleep')!, speech: speech),
      ),
    );
    await tester.tap(find.byTooltip('Read aloud'));
    await tester.pumpAndSettle();
    final all = speech.spoken.join('\n');
    expect(all, contains('DRAFT: not yet reviewed by a doctor'));
    expect(all, contains('Sleeping position'));
    expect(all, contains('go to sleep on your side'));
    expect(all, isNot(contains('Sources:')));
    expect(speech.language, 'en-IN');
    // Finished: the button offers Read aloud again.
    expect(find.byTooltip('Read aloud'), findsOneWidget);
  });

  testWidgets('Read aloud says so when the phone has no voice', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(
      testApp(
        LearnTopicScreen(
          topic: LearnLibrary.byId('movement')!,
          speech: _FakeSpeech(works: false),
        ),
      ),
    );
    await tester.tap(find.byTooltip('Read aloud'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not available on this phone'), findsOneWidget);
  });

  test('long text is split between parts, never inside one', () {
    final parts = List.generate(10, (i) => 'x' * 900);
    final chunks = ReadAloud.chunks(parts);
    expect(chunks.every((c) => c.length <= 3000), isTrue);
    expect(chunks.join('\n'), parts.join('\n'));
  });

  testWidgets('the Learn list opens the sleep topic', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(testApp(const LearnScreen()));
    await tester.tap(find.text('Sleep and rest'));
    await tester.pumpAndSettle();
    expect(find.text('Sleeping position'), findsOneWidget);
  });
}

class _FakeSpeech implements SpeechEngine {
  final bool works;
  final spoken = <String>[];
  String? language;
  _FakeSpeech({this.works = true});

  @override
  Future<bool> speak(String text, String languageTag) async {
    language = languageTag;
    if (works) spoken.add(text);
    return works;
  }

  @override
  Future<void> stop() async {}
}
