import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/input/date_time_form_field.dart';

void main() {
  Future<void> openPicker(WidgetTester tester) async {
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
  }

  testWidgets('time-only selection uses today even with an older value', (
    tester,
  ) async {
    final controller = TextEditingController(text: '2020-01-02T03:04:05');
    addTearDown(controller.dispose);
    DateTime? changed;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DateTimeFormField(
            controller: controller,
            includeDate: false,
            onChange: (value) => changed = value,
          ),
        ),
      ),
    );

    final before = DateTime.now();
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsNothing);
    final picker = tester.widget<TimePickerDialog>(
      find.byType(TimePickerDialog),
    );
    expect(picker.initialTime, const TimeOfDay(hour: 3, minute: 4));
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    final after = DateTime.now();

    final selected = DateTime.parse(controller.text);
    expect(
      DateUtils.isSameDay(selected, before) ||
          DateUtils.isSameDay(selected, after),
      isTrue,
    );
    expect(selected.hour, 3);
    expect(selected.minute, 4);
    expect(changed, selected);
  });

  testWidgets(
    'defaults to minute precision and supports a current-time button',
    (tester) async {
      final controller = TextEditingController(text: '2024-01-02T03:04:05');
      addTearDown(controller.dispose);
      var pressed = false;
      DateTime? changed;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: DateTimeFormField(
              controller: controller,
              currentTimeProvider: () async {
                pressed = true;
                return DateTime(2024, 1, 3, 4, 5, 6);
              },
              onCurrentTimeError: (error) => fail('$error'),
              onChange: (value) => changed = value,
              currentTimeTooltip: 'Use current time',
            ),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Use current time'));
      await tester.pump();
      expect(pressed, isTrue);
      expect(changed, DateTime(2024, 1, 3, 4, 5, 6));
      expect(DateTime.parse(controller.text), changed);

      await openPicker(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(DateTime.parse(controller.text).second, 0);
    },
  );

  testWidgets('current-time errors leave the field unchanged', (tester) async {
    final controller = TextEditingController(text: '2024-01-02T03:04:05');
    final error = StateError('clock unavailable');
    Object? reported;
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DateTimeFormField(
            controller: controller,
            currentTimeProvider: () async => throw error,
            onCurrentTimeError: (value) => reported = value,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(IconButton));
    await tester.pump();
    expect(reported, same(error));
    expect(controller.text, '2024-01-02T03:04:05');
  });

  testWidgets('seconds and capture are optional and wait for a result', (
    tester,
  ) async {
    final controller = TextEditingController(text: '2024-01-02T03:04:05');
    final capture = Completer<DateTime>();
    addTearDown(controller.dispose);
    DateTime? captured;
    Object? captureError;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DateTimeFormField(
            controller: controller,
            includeSeconds: true,
            captureOnOpen: () => capture.future,
            onCapture: (time, error) {
              captured = time;
              captureError = error;
            },
          ),
        ),
      ),
    );
    await openPicker(tester);
    await tester.enterText(find.byType(TextField).last, '60');
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<TextField>(find.byType(TextField).last)
          .decoration!
          .errorText,
      isNotNull,
    );

    await tester.enterText(find.byType(TextField).last, '17');
    await tester.tap(find.byType(TextButton).last);
    await tester.pump();
    expect(
      tester.widget<TextButton>(find.byType(TextButton).last).onPressed,
      isNull,
    );
    expect(DateTime.parse(controller.text).second, 5);
    final capturedTime = DateTime(2024, 1, 2, 3, 4, 20);
    capture.complete(capturedTime);
    await tester.pumpAndSettle();
    expect(DateTime.parse(controller.text).second, 17);
    expect(captured, capturedTime);
    expect(captureError, isNull);
  });

  testWidgets('minute-only picker waits and reports capture errors', (
    tester,
  ) async {
    final controller = TextEditingController(text: '2024-01-02T03:04:05');
    final capture = Completer<DateTime>();
    addTearDown(controller.dispose);
    Object? captureError;
    final error = StateError('clock unavailable');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DateTimeFormField(
            controller: controller,
            captureOnOpen: () => capture.future,
            onCapture: (_, resultError) => captureError = resultError,
          ),
        ),
      ),
    );
    await tester.tap(find.byType(TextFormField));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(TextButton).last);
    await tester.pump();
    expect(DateTime.parse(controller.text).second, 5);
    capture.completeError(error);
    await tester.pumpAndSettle();
    expect(DateTime.parse(controller.text).second, 0);
    expect(captureError, same(error));
  });
}
