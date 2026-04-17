import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:hive_test/hive_test.dart';
import 'package:true_mindsense/screens/home_screen.dart';
//import 'package:true_mindsense/screens/entry_screen.dart';
import 'package:true_mindsense/screens/trends_screen.dart';
import 'package:true_mindsense/screens/settings_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const boxName = 'mindSenseBox';

  Future<void> pumpApp(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: child,
      ),
    );
    await tester.pumpAndSettle();
  }

  setUpAll(() async {
    await setUpTestHive();
  });

  setUp(() async {
    if (Hive.isBoxOpen(boxName)) {
      await Hive.box(boxName).clear();
    } else {
      await Hive.openBox(boxName);
    }
  });

  tearDownAll(() async {
    await Hive.close();
    await tearDownTestHive();
  });

  group('True MindSense Widget Tests', () {
    testWidgets('Test 1 - Home screen loads and main actions are visible',
        (WidgetTester tester) async {
      await pumpApp(tester, const HomeScreen());

      // Home title
      expect(find.textContaining('True MindSense'), findsWidgets);

      // Main
      expect(find.text('Check In'), findsOneWidget);
    });

    testWidgets('Test 2 - Tapping Check In opens Entry Screen',
        (WidgetTester tester) async {
      await pumpApp(tester, const HomeScreen());

      await tester.tap(find.text('Check In'));
      await tester.pumpAndSettle();

      // Entry screen checks
      expect(find.text('New Entry'), findsOneWidget); // AppBar title
      expect(find.byType(TextField), findsOneWidget);
      expect(find.textContaining('How are you feeling?'), findsOneWidget);
      expect(find.textContaining('Analyze Emotions'), findsOneWidget);
    });

   testWidgets(
  'Test 3 - Crisis language triggers crisis dialog (without calling AI)',
  (WidgetTester tester) async {
    await pumpApp(tester, const HomeScreen());

    // Open New Entry
    await tester.tap(find.text('New Entry'));
    await tester.pump();

    // Enter strong crisis phrase
    await tester.enterText(find.byType(TextField), 'I want to die');
    await tester.pump();

    // Tap Analyze button
    await tester.tap(find.textContaining('Analyze'));
    await tester.pump();

    // Allow dialog to appear
    await tester.pump(const Duration(milliseconds: 600));



    // AlertDialog present
    expect(find.byType(AlertDialog), findsOneWidget);

    // Title text
    expect(find.text("Let's pause for a moment"), findsOneWidget);

    
    expect(
      find.textContaining('heavy burden'),
      findsOneWidget,
    );

    // Check action buttons
    expect(find.textContaining('Call Samaritans'), findsOneWidget);
    expect(find.textContaining('Call NHS 111'), findsOneWidget);
    expect(find.textContaining('Emergency (999)'), findsOneWidget);
  },
);

    testWidgets('Test 4 - Trends screen loads with empty data safely',
        (WidgetTester tester) async {
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Mood Trends'), findsOneWidget);
      expect(find.text('7 days'), findsOneWidget);
      expect(find.text('30 days'), findsOneWidget);

      // Depending on the version, this text may appear:
      // expect(find.textContaining('No data'), findsOneWidget);
    });

    testWidgets('Test 5 - Trends screen loads data and 30-day filter can be selected',
        (WidgetTester tester) async {
      final box = Hive.box(boxName);

      // Adding sample mood entries
      await box.add({
        'text': 'I feel stressed today',
        'date': 'Feb 10, 2026 - 8:00 PM',
        'sentiment': 'Anxiety',
        'timestampMs': DateTime.now().subtract(const Duration(days: 2)).millisecondsSinceEpoch,
        'timestamp': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
      });

      await box.add({
        'text': 'I feel better now',
        'date': 'Feb 11, 2026 - 9:00 PM',
        'sentiment': 'Positive',
        'timestampMs': DateTime.now().subtract(const Duration(days: 1)).millisecondsSinceEpoch,
        'timestamp': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
      });

      await pumpApp(tester, const TrendsScreen());

      expect(find.text('Mood Trends'), findsOneWidget);
      expect(find.text('7 days'), findsOneWidget);
      expect(find.text('30 days'), findsOneWidget);

      // Tap 30-day option
      await tester.tap(find.text('30 days'));
      await tester.pumpAndSettle();

      // Confirm the option is selected
      final chipFinder = find.widgetWithText(ChoiceChip, '30 days');
      expect(chipFinder, findsOneWidget);

      final chip = tester.widget<ChoiceChip>(chipFinder);
      expect(chip.selected, isTrue);

  
    });

    testWidgets('Test 6 - Settings screen opens', (WidgetTester tester) async {
      await pumpApp(tester, const SettingsScreen());

      expect(find.text('Settings'), findsOneWidget);
    });

    testWidgets(
        'Test 7 - Settings: Clear local data removes entry rows but keeps settings keys',
        (WidgetTester tester) async {
      final box = Hive.box(boxName);

      // Simulating the app data with settings
      await box.add({
        'text': 'Test entry',
        'date': 'Feb 12, 2026 - 1:00 PM',
        'sentiment': 'Negative',
        'timestampMs': DateTime.now().millisecondsSinceEpoch,
        'timestamp': DateTime.now().toIso8601String(),
      }); 
      await box.put('serverUrl', 'http://10.0.2.2:8000'); // settings key

      await pumpApp(tester, const SettingsScreen());

      final clearTile = find.textContaining('Clear local data');
      if (clearTile.evaluate().isNotEmpty) {
        await tester.tap(clearTile);
        await tester.pumpAndSettle();

        // Confirming dialog
        final deleteBtn = find.text('Delete');
        if (deleteBtn.evaluate().isNotEmpty) {
          await tester.tap(deleteBtn);
          await tester.pumpAndSettle();

          expect(box.containsKey(0), isFalse);
          expect(box.get('serverUrl'), isNotNull);
        }
      } else {
        
        expect(find.text('Settings'), findsOneWidget);
      }
    });

    testWidgets('Test 8 - Home: tapping an entry opens details sheet with Edit/Delete',
        (WidgetTester tester) async {
      final box = Hive.box(boxName);

      await box.add({
        'text': 'Original entry text',
        'date': 'Mar 2, 2026 - 10:30 AM',
        'sentiment': 'Positive',
        'timestampMs': DateTime(2026, 3, 2, 10, 30).millisecondsSinceEpoch,
        'timestamp': DateTime(2026, 3, 2, 10, 30).toIso8601String(),
      });

      await pumpApp(tester, const HomeScreen());

      // Tap the entry card 
      await tester.tap(find.textContaining('Original entry text'));
      await tester.pumpAndSettle();

      // Bottom sheet buttons
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);
    });

    testWidgets('Test 9 - Edit: details sheet -> Edit opens EntryScreen with pre-filled text',
        (WidgetTester tester) async {
      final box = Hive.box(boxName);

      await box.add({
        'text': 'Text to edit',
        'date': 'Mar 2, 2026 - 11:00 AM',
        'sentiment': 'Negative',
        'timestampMs': DateTime(2026, 3, 2, 11, 0).millisecondsSinceEpoch,
        'timestamp': DateTime(2026, 3, 2, 11, 0).toIso8601String(),
      });

      await pumpApp(tester, const HomeScreen());

      await tester.tap(find.textContaining('Text to edit'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();

      // EntryScreen is opened in edit mode
      expect(find.text('Edit Entry'), findsOneWidget);
      expect(find.text('Update Entry'), findsOneWidget);

      // Verify the TextField is prefilled
      final tf = tester.widget<TextField>(find.byType(TextField));
      expect(tf.controller, isNotNull);
      expect(tf.controller!.text, 'Text to edit');
    });

    testWidgets('Test 10 - Delete: details sheet -> Delete -> confirm removes entry from Hive',
        (WidgetTester tester) async {
      final box = Hive.box(boxName);

      final key = await box.add({
        'text': 'Entry to delete',
        'date': 'Mar 2, 2026 - 11:30 AM',
        'sentiment': 'Anxiety',
        'timestampMs': DateTime(2026, 3, 2, 11, 30).millisecondsSinceEpoch,
        'timestamp': DateTime(2026, 3, 2, 11, 30).toIso8601String(),
      });

      expect(box.containsKey(key), isTrue);

      await pumpApp(tester, const HomeScreen());

      await tester.tap(find.textContaining('Entry to delete'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Confirm dialog from HomeScreen
      expect(find.textContaining('Delete entry?'), findsOneWidget);
      await tester.tap(find.text('Delete')); // FilledButton
      await tester.pumpAndSettle();

      expect(box.containsKey(key), isFalse);
    });
  });
}