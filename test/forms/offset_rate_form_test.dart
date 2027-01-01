import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/form_base.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/forms/offset_rate_form.dart';

void main() {
  late AppController controller;
  final format = DateFormat('y-MM-dd HH:mm:ss');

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

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  String fieldValue(WidgetTester tester, String label) =>
      tester.widget<TextFormField>(field(label)).controller!.text;

  Future<void> tapField(WidgetTester tester, String label) async {
    await tester.ensureVisible(field(label));
    await tester.tap(field(label));
    await tester.pumpAndSettle();
  }

  Future<void> finishPicker(WidgetTester tester) async {
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK').last);
    await tester.pumpAndSettle();
  }

  testWidgets('timed measurement fields use standard spacing', (tester) async {
    await openForm(
      tester,
      OffsetRate(
        id: 1,
        measuredPosition: 1,
        watch: 1,
        preciseTimeStart: DateTime(2020),
      ),
    );

    final preciseStart = tester.getRect(field('Precise start time'));
    final watchStart = tester.getRect(field('Watch start time'));
    expect(watchStart.top - preciseStart.bottom, 16);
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

      final guidance = find.text(
        'Record the precise time and the time shown on the watch. Save the '
        'start times, then return later to enter the end times.',
      );
      final scheme = Theme.of(tester.element(guidance)).colorScheme;
      final callout = find.ancestor(
        of: guidance,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Container &&
              widget.decoration is BoxDecoration &&
              (widget.decoration! as BoxDecoration).color ==
                  scheme.surfaceContainerHighest,
        ),
      );
      expect(callout, findsOneWidget);
      expect(
        find.descendant(of: callout, matching: find.byIcon(Icons.info_outline)),
        findsOneWidget,
      );
      expect(
        tester.getRect(callout).bottom,
        lessThan(tester.getRect(field('Watch')).top),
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
    expect(find.byIcon(Icons.info_outline), findsNothing);
    await tester.tap(find.text('Measure over time'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
    expect(
      tester.getRect(find.byIcon(Icons.info_outline)).bottom,
      lessThan(tester.getRect(field('Watch')).top),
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
      final lastField = tester.getRect(field('Calculated offset (±HH:MM:SS)'));
      final obstructedBottom = keyboardBottom > 0 ? keyboardBottom : 36;
      expect(lastField.bottom, lessThanOrEqualTo(700 - obstructedBottom - 16));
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

    await tapField(tester, 'Watch start time');
    await finishPicker(tester);
    expect(fieldValue(tester, 'Precise start time'), format.format(oldTime));

    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    final watchBeforeCancel = fieldValue(tester, 'Watch start time');
    await tapField(tester, 'Watch start time');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(fieldValue(tester, 'Watch start time'), watchBeforeCancel);
    expect(fieldValue(tester, 'Precise start time'), format.format(oldTime));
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
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();

      final beforeStart = DateTime.now().subtract(const Duration(seconds: 1));
      await tapField(tester, 'Watch start time');
      final afterStartTap = DateTime.now();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 2)),
      );
      await finishPicker(tester);
      final capturedStart = format.parse(
        fieldValue(tester, 'Precise start time'),
      );
      expect(capturedStart.isAfter(beforeStart), isTrue);
      expect(capturedStart.isBefore(afterStartTap), isTrue);
      expect(
        fieldValue(tester, 'Precise end time'),
        format.format(oldTime.add(const Duration(days: 1))),
      );

      final beforeEnd = DateTime.now().subtract(const Duration(seconds: 1));
      await tapField(tester, 'Watch end time');
      await finishPicker(tester);
      final capturedEnd = format.parse(fieldValue(tester, 'Precise end time'));
      expect(capturedEnd.isAfter(beforeEnd), isTrue);
      expect(capturedEnd.isBefore(DateTime.now()), isTrue);
      expect(
        fieldValue(tester, 'Precise start time'),
        format.format(capturedStart),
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
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tapField(tester, 'Watch end time');
    await finishPicker(tester);
    final preciseEnd = fieldValue(tester, 'Precise end time');

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(saved, isNotNull);
    expect(format.format(saved!.preciseTimeEnd!), preciseEnd);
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
    final buttons = find.byTooltip('Use current device time');
    await tester.ensureVisible(buttons.first);
    await tester.tap(buttons.first);
    await tester.pumpAndSettle();
    expect(
      format.parse(fieldValue(tester, 'Precise start time')).year,
      DateTime.now().year,
    );
  });
}
