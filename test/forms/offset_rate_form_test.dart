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
  }) async {
    await tester.pumpWidget(
      MaterialApp(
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
