import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/dialog/delete_dialog.dart';
import 'package:regulate/components/dialog/watch_time_deviation_dialog.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/forms/offset_rate_form.dart';
import 'package:regulate/forms/watch_form.dart';
import 'package:regulate/main.dart' as regulate;
import 'package:regulate/pages/home_page.dart';
import 'package:regulate/pages/position_detail_page.dart';
import 'package:regulate/pages/watches_page.dart';

void main() {
  late AppController controller;

  setUp(() {
    controller = AppController(database: AppDatabase(NativeDatabase.memory()));
    controller.settingsService.appSetting = const AppSetting(
      id: 1,
      useNetworkTime: false,
    );
  });

  tearDown(() async => controller.db.close());

  MaterialApp app(Widget page) => MaterialApp(
    theme: ThemeData(appBarTheme: regulate.appBarTheme),
    home: page,
  );

  Future<({Watch watch, Position position})> createPosition(
    WidgetTester tester,
  ) async {
    return (await tester.runAsync(() async {
      final watchId = await controller.watchesRepository.save(
        const Watch(id: 0, name: 'Test watch'),
      );
      final positionId = await controller.positionsRepository.save(
        Position(id: 0, description: 'Dial up', watch: watchId),
      );
      return (
        watch: Watch(id: watchId, name: 'Test watch'),
        position: Position(
          id: positionId,
          description: 'Dial up',
          watch: watchId,
        ),
      );
    }))!;
  }

  Future<void> disposePage(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  }

  testWidgets('watch creation action opens a form', (tester) async {
    await tester.pumpWidget(app(WatchesPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('watches-add')));
    await tester.pumpAndSettle();
    expect(find.byType(WatchForm), findsOneWidget);
    await disposePage(tester);
  });

  testWidgets('app bar title and action do not overlap in either direction', (
    tester,
  ) async {
    for (final direction in TextDirection.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(appBarTheme: regulate.appBarTheme),
          builder: (context, child) =>
              Directionality(textDirection: direction, child: child!),
          home: WatchesPage(),
        ),
      );
      await tester.pumpAndSettle();
      final appBar = tester.widget<AppBar>(find.byType(AppBar));
      final title = tester.getRect(find.byWidget(appBar.title!));
      final action = tester.getRect(find.byKey(const ValueKey('watches-add')));
      expect(title.overlaps(action), isFalse);
    }
    await disposePage(tester);
  });

  testWidgets('watch edits save and delete cancellation keeps the watch', (
    tester,
  ) async {
    await tester.runAsync(
      () => controller.watchesRepository.save(
        const Watch(id: 0, name: 'Test watch'),
      ),
    );
    await tester.pumpWidget(app(WatchesPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test watch'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('form-delete')));
    await tester.pumpAndSettle();
    expect(find.byType(DeleteDialog), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('delete-cancel')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'Updated watch');
    await tester.tap(find.byKey(const ValueKey('form-submit')));
    await tester.pumpAndSettle();
    expect(find.text('Updated watch'), findsOneWidget);
    await disposePage(tester);
  });

  testWidgets('measurement edits are saved', (tester) async {
    final data = await createPosition(tester);
    await tester.runAsync(
      () => controller.offsetRateRepository.save(
        OffsetRate(
          id: 0,
          measuredPosition: data.position.id,
          watch: data.watch.id,
          offsetRate: 1,
          preciseTimeEnd: DateTime(2020, 1, 2),
        ),
      ),
    );
    await tester.pumpWidget(
      app(PositionDetailPage(watch: data.watch, position: data.position)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('position-measurements-tab')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(ListTile));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('measurement-rate')), '2');
    await tester.tap(find.byKey(const ValueKey('form-submit')));
    await tester.pumpAndSettle();
    final rates = await tester.runAsync(
      () => controller.offsetRateRepository.getAll(data.position),
    );
    expect(rates!.single.offsetRate, 2);
    await disposePage(tester);
  });

  testWidgets('home opens running measurement fullscreen and can delete it', (
    tester,
  ) async {
    final data = await createPosition(tester);
    await tester.runAsync(
      () => controller.offsetRateRepository.save(
        OffsetRate(
          id: 0,
          measuredPosition: data.position.id,
          watch: data.watch.id,
          preciseTimeStart: DateTime(2020),
          watchTimeStart: DateTime(2020),
        ),
      ),
    );
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text(data.watch.name));
    await tester.pumpAndSettle();

    final form = find.byType(OffsetRateForm);
    expect(form, findsOneWidget);
    expect(ModalRoute.of(tester.element(form))!.fullscreenDialog, isTrue);
    expect(
      tester
          .widget<TextFormField>(
            find.byKey(const ValueKey('measurement-watch')),
          )
          .controller!
          .text,
      data.watch.name,
    );
    await tester.tap(find.byKey(const ValueKey('form-submit')));
    await tester.pumpAndSettle();
    expect(find.byType(OffsetRateForm), findsNothing);
    expect(
      await tester.runAsync(
        () => controller.offsetRateRepository.getAll(data.position),
      ),
      hasLength(1),
    );

    await tester.tap(find.text(data.watch.name));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('form-delete')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('delete-confirm')));
    await tester.pumpAndSettle();
    expect(
      await tester.runAsync(
        () => controller.offsetRateRepository.getAll(data.position),
      ),
      isEmpty,
    );
    await disposePage(tester);
  });

  testWidgets('measurement creation is available on its tab', (tester) async {
    await tester.pumpWidget(
      app(
        const PositionDetailPage(
          watch: Watch(id: 1, name: 'Test watch'),
          position: Position(id: 1, description: 'Dial up', watch: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('position-save')), findsOneWidget);
    expect(find.byKey(const ValueKey('measurement-add')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('position-delete')));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextButton),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.byType(PositionDetailPage), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('position-measurements-tab')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('position-save')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('measurement-add')));
    await tester.pumpAndSettle();
    expect(find.byType(OffsetRateForm), findsOneWidget);
    await disposePage(tester);
  });

  testWidgets('home tools opens watch time deviation', (tester) async {
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();
    expect(find.byType(PopupMenuButton<void>), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<void>));
    await tester.pumpAndSettle();
    final deviationAction = find.byKey(
      const ValueKey('check-watch-time-deviation'),
    );
    expect(deviationAction, findsOneWidget);
    await tester.tap(deviationAction);
    await tester.pumpAndSettle();
    expect(find.byType(WatchTimeDeviationDialog), findsOneWidget);
    await disposePage(tester);
  });
}
