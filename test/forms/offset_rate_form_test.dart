import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/info_card.dart';
import 'package:regulate/components/input/date_time_form_field.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/forms/offset_rate_form.dart';

void main() {
  late AppController controller;

  setUp(() {
    controller = AppController(database: AppDatabase(NativeDatabase.memory()));
    controller.settingsService.appSetting = const AppSetting(
      id: 1,
      useNetworkTime: false,
    );
  });

  tearDown(() async {
    await controller.db.close();
  });

  Future<void> openForm(
    WidgetTester tester,
    OffsetRate initial, {
    Future<void> Function(OffsetRate)? onSubmit,
    Brightness brightness = Brightness.light,
    double systemBottom = 0,
    double keyboardBottom = 0,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(brightness: brightness),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: EdgeInsets.only(
              bottom: keyboardBottom > 0 ? 0 : systemBottom,
            ),
            viewPadding: EdgeInsets.only(bottom: systemBottom),
            viewInsets: EdgeInsets.only(bottom: keyboardBottom),
          ),
          child: child!,
        ),
        home: OffsetRateForm(
          watch: const Watch(id: 1, name: 'Test watch'),
          position: const Position(id: 1, description: 'Dial up', watch: 1),
          config: FormConfig(
            formKey: GlobalKey<FormState>(),
            title: 'Measurement',
            submitText: 'Save',
            initialValue: initial,
            onSubmit: onSubmit ?? (_) async {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String id) => find.byKey(ValueKey(id));

  String fieldValue(WidgetTester tester, String id) =>
      tester.widget<DateTimeFormField>(field(id)).controller.text;

  Future<void> tapField(WidgetTester tester, String id) async {
    await tester.ensureVisible(field(id));
    await tester.tap(field(id));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    expect(find.byType(TimePickerDialog), findsOneWidget);
  }

  Future<void> setCapture(WidgetTester tester, bool enabled) async {
    final checkbox = find.byType(CheckboxListTile);
    await tester.ensureVisible(checkbox);
    if (tester.widget<CheckboxListTile>(checkbox).value != enabled) {
      await tester.tap(checkbox);
      await tester.pumpAndSettle();
    }
  }

  Future<void> finishPicker(WidgetTester tester) async {
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
  }

  testWidgets('timed measurement fields do not overlap', (tester) async {
    await openForm(
      tester,
      OffsetRate(
        id: 1,
        measuredPosition: 1,
        watch: 1,
        preciseTimeStart: DateTime(2020),
      ),
    );

    final preciseStart = tester.getRect(field('precise-start'));
    final watchStart = tester.getRect(field('watch-start'));
    expect(preciseStart.bottom, lessThanOrEqualTo(watchStart.top));
  });

  testWidgets('timed guidance is shown in a themed information box', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      await openForm(
        tester,
        OffsetRate(
          id: 1,
          measuredPosition: 1,
          watch: 1,
          preciseTimeStart: DateTime(2020),
        ),
        brightness: brightness,
      );

      final callout = find.byType(InfoCard);
      expect(callout, findsOneWidget);
      expect(
        tester.getRect(callout).bottom,
        lessThan(tester.getRect(field('measurement-watch')).top),
      );
    }
  });

  testWidgets('guidance appears above fields only in timed mode', (
    tester,
  ) async {
    await openForm(
      tester,
      OffsetRate(
        id: 1,
        measuredPosition: 1,
        watch: 1,
        offsetRate: 1,
        preciseTimeEnd: DateTime(2020),
      ),
    );
    expect(find.byType(InfoCard), findsNothing);
    await tester.tap(field('timed-mode'));
    await tester.pumpAndSettle();
    expect(find.byType(InfoCard), findsOneWidget);
    expect(
      tester.getRect(find.byType(InfoCard)).bottom,
      lessThan(tester.getRect(field('measurement-watch')).top),
    );
  });

  testWidgets('last field scrolls above system and keyboard insets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    for (final keyboardBottom in [0.0, 300.0]) {
      await openForm(
        tester,
        OffsetRate(
          id: 1,
          measuredPosition: 1,
          watch: 1,
          preciseTimeStart: DateTime(2020),
        ),
        systemBottom: 36,
        keyboardBottom: keyboardBottom,
      );
      await tester.drag(
        find.byType(SingleChildScrollView),
        const Offset(0, -2000),
      );
      await tester.pumpAndSettle();
      final lastField = tester.getRect(field('calculated-offset'));
      final obstructedBottom = keyboardBottom > 0 ? keyboardBottom : 36;
      expect(lastField.bottom, lessThanOrEqualTo(700 - obstructedBottom));
    }
  });

  testWidgets('capture is optional and canceling leaves precise time intact', (
    tester,
  ) async {
    final oldTime = DateTime(2020, 1, 2, 3, 4, 5);
    await openForm(
      tester,
      OffsetRate(
        id: 1,
        measuredPosition: 1,
        watch: 1,
        preciseTimeStart: oldTime,
        watchTimeStart: oldTime,
      ),
    );

    await setCapture(tester, false);
    await tapField(tester, 'watch-start');
    await finishPicker(tester);
    expect(DateTime.parse(fieldValue(tester, 'precise-start')), oldTime);

    await setCapture(tester, true);
    final watchBeforeCancel = fieldValue(tester, 'watch-start');
    await tapField(tester, 'watch-start');
    Navigator.of(tester.element(find.byType(TimePickerDialog))).pop();
    await tester.pumpAndSettle();
    expect(fieldValue(tester, 'watch-start'), watchBeforeCancel);
    expect(DateTime.parse(fieldValue(tester, 'precise-start')), oldTime);
  });

  testWidgets('precise start and end select time using today', (tester) async {
    final oldTime = DateTime(2020, 1, 2, 3, 4, 5);
    await openForm(
      tester,
      OffsetRate(
        id: 1,
        measuredPosition: 1,
        watch: 1,
        preciseTimeStart: oldTime,
        preciseTimeEnd: oldTime,
      ),
    );

    for (final id in ['precise-start', 'precise-end']) {
      final before = DateTime.now();
      final input = find.descendant(
        of: field(id),
        matching: find.byType(TextFormField),
      );
      await tester.ensureVisible(input);
      await tester.tap(input);
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsNothing);
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await finishPicker(tester);
      final after = DateTime.now();
      final selected = DateTime.parse(fieldValue(tester, id));
      expect(
        DateUtils.isSameDay(selected, before) ||
            DateUtils.isSameDay(selected, after),
        isTrue,
      );
    }
  });

  testWidgets('manual measurement date still allows date selection', (
    tester,
  ) async {
    await openForm(
      tester,
      OffsetRate(
        id: 1,
        measuredPosition: 1,
        watch: 1,
        offsetRate: 1,
        preciseTimeEnd: DateTime(2020),
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(DateTimeFormField),
        matching: find.byType(TextFormField),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
  });

  testWidgets(
    'captures start and end precise times when watch fields are tapped',
    (tester) async {
      final oldTime = DateTime(2020, 1, 2, 3, 4, 5);
      await openForm(
        tester,
        OffsetRate(
          id: 1,
          measuredPosition: 1,
          watch: 1,
          preciseTimeStart: oldTime,
          watchTimeStart: oldTime,
          preciseTimeEnd: oldTime.add(const Duration(days: 1)),
          watchTimeEnd: oldTime.add(const Duration(days: 1)),
        ),
      );
      await setCapture(tester, true);

      final beforeStart = DateTime.now().subtract(const Duration(seconds: 1));
      await tapField(tester, 'watch-start');
      final afterStartTap = DateTime.now();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 2)),
      );
      await finishPicker(tester);
      final capturedStart = DateTime.parse(fieldValue(tester, 'precise-start'));
      expect(capturedStart.isAfter(beforeStart), isTrue);
      expect(capturedStart.isBefore(afterStartTap), isTrue);
      expect(
        DateTime.parse(fieldValue(tester, 'precise-end')),
        oldTime.add(const Duration(days: 1)),
      );

      final beforeEnd = DateTime.now().subtract(const Duration(seconds: 1));
      await tapField(tester, 'watch-end');
      await finishPicker(tester);
      final capturedEnd = DateTime.parse(fieldValue(tester, 'precise-end'));
      expect(capturedEnd.isAfter(beforeEnd), isTrue);
      expect(capturedEnd.isBefore(DateTime.now()), isTrue);
      expect(
        DateTime.parse(fieldValue(tester, 'precise-start')),
        capturedStart,
      );
    },
  );

  testWidgets('saves the captured precise end and calculates the rate', (
    tester,
  ) async {
    final start = DateTime.now().subtract(const Duration(days: 1));
    OffsetRate? saved;
    await openForm(
      tester,
      OffsetRate(
        id: 1,
        measuredPosition: 1,
        watch: 1,
        preciseTimeStart: start,
        watchTimeStart: start,
      ),
      onSubmit: (value) async => saved = value,
    );
    await setCapture(tester, true);
    await tapField(tester, 'watch-end');
    await finishPicker(tester);
    final preciseEnd = fieldValue(tester, 'precise-end');

    await tester.tap(field('form-submit'));
    await tester.pumpAndSettle();
    expect(saved, isNotNull);
    expect(
      saved!.preciseTimeEnd!.difference(DateTime.parse(preciseEnd)).abs(),
      lessThan(const Duration(seconds: 1)),
    );
    expect(saved!.watchTimeEnd, isNotNull);
    expect(saved!.offsetRate, isNotNull);
  });

  testWidgets('current-time button updates the displayed precise time', (
    tester,
  ) async {
    final oldTime = DateTime(2020, 1, 2, 3, 4, 5);
    await openForm(
      tester,
      OffsetRate(
        id: 1,
        measuredPosition: 1,
        watch: 1,
        preciseTimeStart: oldTime,
        watchTimeStart: oldTime,
      ),
    );
    final button = find.descendant(
      of: field('precise-start'),
      matching: find.byType(IconButton),
    );
    await tester.ensureVisible(button);
    final before = DateTime.now().subtract(const Duration(seconds: 1));
    await tester.tap(button);
    await tester.pumpAndSettle();
    final captured = DateTime.parse(fieldValue(tester, 'precise-start'));
    expect(captured.isAfter(before), isTrue);
    expect(
      captured.isBefore(DateTime.now().add(const Duration(seconds: 1))),
      isTrue,
    );
  });
}
