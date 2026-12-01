import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:garbhmitra/logic/backup.dart';
import 'package:garbhmitra/logic/backup_lock.dart';
import 'package:garbhmitra/screens/my_data_screen.dart';

import 'test_app.dart';

Finder _deleteButton() =>
    find.widgetWithText(FilledButton, 'Delete all my data');

Future<void> _show(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: find.byType(Scrollable));
  await tester.pumpAndSettle();
}

/// Pretend files: remembers what was saved and returns [toOpen] when the
/// user "picks" a file.
class _FakeFiles extends BackupFiles {
  String? savedName;
  String? savedText;
  String? toOpen;
  _FakeFiles([this.toOpen]);

  @override
  Future<bool> save(String fileName, Uint8List bytes) async {
    savedName = fileName;
    savedText = utf8.decode(bytes);
    return true;
  }

  @override
  Future<String?> pick() async => toOpen;
}

/// Pretend lock: fast, so widget tests need no real Argon2id. It wraps the
/// copy in the protected-file shape and checks the password.
class _FakeLock extends BackupLock {
  const _FakeLock();

  @override
  Future<String> protect(String plain, String password) async => jsonEncode({
    'app': 'GarbhMitra',
    'format': 2,
    'protected': true,
    'plain': plain,
    'pw': password,
  });

  @override
  Future<String> unprotect(String text, String password) async {
    final d = jsonDecode(text) as Map;
    if (d['pw'] != password) throw const WrongPasswordException();
    return d['plain'] as String;
  }
}

Future<void> _type(WidgetTester tester, String label, String text) async {
  await tester.enterText(find.widgetWithText(TextField, label), text);
  await tester.pump();
}

void main() {
  testWidgets('Save a copy with a password, then restore it', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Rice'],
    });
    final files = _FakeFiles();
    await tester.pumpWidget(
      testApp(MyDataScreen(files: files, lock: const _FakeLock())),
    );
    await tester.pumpAndSettle();
    await _show(tester, find.text('Save a copy'));
    await tester.tap(find.text('Save a copy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Use a password'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a password'), findsOneWidget);
    expect(find.textContaining('If you forget it'), findsOneWidget);

    // Too short, then not the same, then right.
    await _type(tester, 'Password', 'short');
    await _type(tester, 'Type the password again', 'short');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 letters or numbers.'), findsOneWidget);
    await _type(tester, 'Password', 'mango-tree-42');
    await _type(tester, 'Type the password again', 'mango-tree-43');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('The two passwords are not the same.'), findsOneWidget);
    await _type(tester, 'Type the password again', 'mango-tree-42');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(BackupLock.isProtected(files.savedText!), isTrue);
    expect(find.textContaining('Copy saved with a password'), findsOneWidget);

    // Change the data, then restore the protected copy.
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('food_at_home_v1', ['Ragi']);
    files.toOpen = files.savedText;
    await _show(tester, find.text('Restore from a copy'));
    await tester.tap(find.text('Restore from a copy'));
    await tester.pumpAndSettle();
    expect(find.text('This copy has a password'), findsOneWidget);
    await _type(tester, 'Password', 'wrong-password');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.textContaining('does not open this copy'), findsOneWidget);
    // Asked again; nothing changed yet.
    expect(find.text('This copy has a password'), findsOneWidget);
    expect(prefs.getStringList('food_at_home_v1'), ['Ragi']);
    await _type(tester, 'Password', 'mango-tree-42');
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Replace the data on this phone?'), findsOneWidget);
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();
    expect(prefs.getStringList('food_at_home_v1'), ['Rice']);
  });

  testWidgets('Cancel at the password question saves nothing', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Rice'],
    });
    final files = _FakeFiles();
    await tester.pumpWidget(testApp(MyDataScreen(files: files)));
    await tester.pumpAndSettle();
    await _show(tester, find.text('Save a copy'));
    await tester.tap(find.text('Save a copy'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(files.savedText, isNull);
  });

  testWidgets('password dialogs fit at 2x text', (tester) async {
    usePhoneSize(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Rice'],
    });
    await tester.pumpWidget(
      testApp(MyDataScreen(files: _FakeFiles(), lock: const _FakeLock())),
    );
    await tester.pumpAndSettle();
    await _show(tester, find.text('Save a copy'));
    await tester.tap(find.text('Save a copy'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('Use a password'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a password'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('nothing saved: delete button is turned off', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(testApp(const MyDataScreen()));
    await tester.pumpAndSettle();
    await _show(tester, find.text('Nothing is saved on this phone.'));
    final button = tester.widget<FilledButton>(_deleteButton());
    expect(button.onPressed, isNull);
    final save = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Save a copy'),
    );
    expect(save.onPressed, isNull);
  });

  testWidgets('shows saved data, and delete all clears it', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({
      'pregnancy_date_kind_v1': 'lmp',
      'pregnancy_date_v1': '2026-09-01',
      'food_at_home_v1': ['Rice'],
    });
    await tester.pumpWidget(testApp(const MyDataScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Last period date: 1 Sep 2026'), findsOneWidget);
    expect(find.textContaining('1 food ticked'), findsOneWidget);

    await _show(tester, _deleteButton());
    await tester.tap(_deleteButton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete everything'));
    await tester.pumpAndSettle();

    expect(find.text('Nothing is saved on this phone.'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), isEmpty);
  });

  testWidgets('Cancel keeps the data', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Rice'],
    });
    await tester.pumpWidget(testApp(const MyDataScreen()));
    await tester.pumpAndSettle();
    await _show(tester, _deleteButton());
    await tester.tap(_deleteButton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('food_at_home_v1'), ['Rice']);
  });

  testWidgets('Save a copy writes a GarbhMitra backup file', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Rice'],
    });
    final files = _FakeFiles();
    await tester.pumpWidget(testApp(MyDataScreen(files: files)));
    await tester.pumpAndSettle();
    await _show(tester, find.text('Save a copy'));
    await tester.tap(find.text('Save a copy'));
    await tester.pumpAndSettle();
    expect(find.text('Protect your copy with a password?'), findsOneWidget);
    await tester.tap(find.text('No password'));
    await tester.pumpAndSettle();
    expect(files.savedName, startsWith('garbhmitra-backup-'));
    final read = Backup.read(files.savedText!);
    expect(read.ok, isTrue);
    expect(read.values['food_at_home_v1'], ['Rice']);
    expect(find.textContaining('Copy saved'), findsOneWidget);
  });

  testWidgets('Restore asks first, then replaces the data', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Rice'],
    });
    final backup = await Backup.create();
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Ragi'],
    });
    await tester.pumpWidget(testApp(MyDataScreen(files: _FakeFiles(backup))));
    await tester.pumpAndSettle();
    await _show(tester, find.text('Restore from a copy'));
    await tester.tap(find.text('Restore from a copy'));
    await tester.pumpAndSettle();
    expect(find.text('Replace the data on this phone?'), findsOneWidget);
    await tester.tap(find.text('Replace'));
    await tester.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('food_at_home_v1'), ['Rice']);
    expect(find.textContaining('Your copy was restored'), findsOneWidget);
  });

  testWidgets('a wrong file changes nothing', (tester) async {
    usePhoneSize(tester);
    SharedPreferences.setMockInitialValues({
      'food_at_home_v1': ['Ragi'],
    });
    await tester.pumpWidget(
      testApp(MyDataScreen(files: _FakeFiles('just some text'))),
    );
    await tester.pumpAndSettle();
    await _show(tester, find.text('Restore from a copy'));
    await tester.tap(find.text('Restore from a copy'));
    await tester.pumpAndSettle();
    expect(find.textContaining('not a GarbhMitra copy'), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getStringList('food_at_home_v1'), ['Ragi']);
  });
}
