import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/dialog/watch_time_deviation_dialog.dart';
import 'package:regulate/components/input/date_time_form_field.dart';
import 'package:regulate/services/offset_service.dart';

class FakeOffsetService extends OffsetService {
  FakeOffsetService(this.fetch) : super(() => false);

  final Future<DateTime> Function() fetch;
  int captureCount = 0;

  @override
  Future<DateTime> getCurrentPreciseTime() {
    captureCount++;
    return fetch();
  }
}

void main() {
  const preciseKey = ValueKey('watch-time-deviation-precise-time');
  const watchKey = ValueKey('watch-time-deviation-watch-time');
  const resultKey = ValueKey('watch-time-deviation-result');

  Future<void> openDialog(
    WidgetTester tester,
    FakeOffsetService service,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => WatchTimeDeviationDialog(offsetService: service),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
  }

  Future<TimeOfDay> openWatchTimePicker(WidgetTester tester) async {
    await tester.ensureVisible(find.byKey(watchKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(watchKey));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('OK'),
      ),
    );
    await tester.pumpAndSettle();
    return tester
        .widget<TimePickerDialog>(find.byType(TimePickerDialog))
        .initialTime;
  }

  Future<void> selectSeconds(WidgetTester tester, int seconds) async {
    await tester.tap(
      find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.text('OK'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, seconds.toString());
    await tester.tap(find.widgetWithText(TextButton, 'OK').last);
    await tester.pumpAndSettle();
  }

  testWidgets('captures precise time when selecting watch time', (
    tester,
  ) async {
    final capture = Completer<DateTime>();
    final service = FakeOffsetService(() => capture.future);
    await openDialog(tester, service);

    final precise = tester.widget<DateTimeFormField>(find.byKey(preciseKey));
    expect(precise.enabled, isFalse);
    expect(precise.controller.text, isEmpty);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.byKey(resultKey), findsNothing);

    final watchTime = await openWatchTimePicker(tester);
    expect(service.captureCount, 1);
    await selectSeconds(tester, 10);
    expect(find.byKey(resultKey), findsNothing);
    expect(find.text('Capturing time…'), findsOneWidget);

    capture.complete(
      DateTime(2025, 1, 1, watchTime.hour, watchTime.minute, 30),
    );
    await tester.pumpAndSettle();

    expect(precise.controller.text, isNotEmpty);
    expect(find.byKey(resultKey), findsOneWidget);
    expect(find.textContaining('00:00:20 slow'), findsOneWidget);

    await tester.tap(find.text(watchTime.hour < 12 ? 'PM' : 'AM'));
    await tester.pumpAndSettle();
    expect(find.textContaining('11:59:40 fast'), findsOneWidget);
    await tester.tap(find.text(watchTime.hour < 12 ? 'AM' : 'PM'));
    await tester.pumpAndSettle();
    expect(find.textContaining('00:00:20 slow'), findsOneWidget);
    await tester.tap(find.text('Any'));
    await tester.pumpAndSettle();
    expect(find.textContaining('00:00:20 slow'), findsOneWidget);
  });

  testWidgets('cancelling a picker preserves the previous reading', (
    tester,
  ) async {
    final service = FakeOffsetService(() async => DateTime.now());
    await openDialog(tester, service);
    await openWatchTimePicker(tester);
    await selectSeconds(tester, 10);

    final precise = tester.widget<DateTimeFormField>(find.byKey(preciseKey));
    final watch = tester.widget<DateTimeFormField>(find.byKey(watchKey));
    final previousPrecise = precise.controller.text;
    final previousWatch = watch.controller.text;
    expect(find.byKey(resultKey), findsOneWidget);

    await tester.tap(find.byKey(watchKey));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();

    expect(service.captureCount, 2);
    expect(precise.controller.text, previousPrecise);
    expect(watch.controller.text, previousWatch);
    expect(find.byKey(resultKey), findsOneWidget);
  });

  testWidgets('shows on-time and ambiguous readings', (tester) async {
    final firstCapture = Completer<DateTime>();
    DateTime? nextCapture;
    final service = FakeOffsetService(
      () =>
          nextCapture == null ? firstCapture.future : Future.value(nextCapture),
    );
    await openDialog(tester, service);
    final watchTime = await openWatchTimePicker(tester);
    firstCapture.complete(
      DateTime(2025, 1, 1, watchTime.hour, watchTime.minute, 10),
    );
    await selectSeconds(tester, 10);
    expect(find.text('Your watch is on time.'), findsOneWidget);

    nextCapture = DateTime(
      2025,
      1,
      1,
      (watchTime.hour + 6) % 24,
      watchTime.minute,
      10,
    );
    await openWatchTimePicker(tester);
    await selectSeconds(tester, 10);
    expect(find.textContaining('equally fast or slow'), findsOneWidget);
  });

  testWidgets('failed captures clear stale results and can be retried', (
    tester,
  ) async {
    var attempt = 0;
    final service = FakeOffsetService(() async {
      attempt++;
      if (attempt == 2) throw StateError('Network unavailable');
      return DateTime.now();
    });
    await openDialog(tester, service);
    await openWatchTimePicker(tester);
    await selectSeconds(tester, 10);
    expect(find.byKey(resultKey), findsOneWidget);

    await openWatchTimePicker(tester);
    await selectSeconds(tester, 20);
    expect(find.byKey(resultKey), findsNothing);
    expect(
      find.byKey(const ValueKey('watch-time-deviation-capture-error')),
      findsOneWidget,
    );
    expect(
      tester.widget<DateTimeFormField>(find.byKey(preciseKey)).controller.text,
      isEmpty,
    );

    await openWatchTimePicker(tester);
    await selectSeconds(tester, 30);
    expect(service.captureCount, 3);
    expect(find.byKey(resultKey), findsOneWidget);
    expect(
      find.byKey(const ValueKey('watch-time-deviation-capture-error')),
      findsNothing,
    );
  });

  testWidgets('closing during a pending capture is safe', (tester) async {
    final capture = Completer<DateTime>();
    final service = FakeOffsetService(() => capture.future);
    await openDialog(tester, service);
    await openWatchTimePicker(tester);

    Navigator.of(tester.element(find.byType(TimePickerDialog))).pop();
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(WatchTimeDeviationDialog))).pop();
    await tester.pumpAndSettle();
    capture.complete(DateTime.now());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(WatchTimeDeviationDialog), findsNothing);
  });

  testWidgets('result remains reachable on a small screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await openDialog(tester, FakeOffsetService(() async => DateTime.now()));
    await openWatchTimePicker(tester);
    await selectSeconds(tester, 10);

    tester.view.viewInsets = const FakeViewPadding(bottom: 240);
    addTearDown(tester.view.resetViewInsets);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(resultKey));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byKey(resultKey)).dy,
      lessThanOrEqualTo(400),
    );
  });
}
