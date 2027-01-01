import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/main.dart' as regulate;
import 'package:regulate/pages/home_page.dart';
import 'package:regulate/pages/position_detail_page.dart';
import 'package:regulate/pages/settings_page.dart';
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

  tearDown(() async {
    await controller.db.close();
  });

  MaterialApp app(Widget page) => MaterialApp(
    theme: ThemeData(
      platform: TargetPlatform.iOS,
      appBarTheme: regulate.appBarTheme,
    ),
    home: page,
  );

  testWidgets('watch Add opens the create form from the app bar', (
    tester,
  ) async {
    await tester.pumpWidget(app(WatchesPage()));
    await tester.pumpAndSettle();

    expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isFalse);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byTooltip('Add')),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.add), findsOneWidget);
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Create a watch'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
    expect(
      tester.widget<AppBar>(find.byType(AppBar).last).centerTitle,
      isFalse,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('app bar actions match title inset in both directions', (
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
      final bar = tester.getRect(find.byType(AppBar));
      final title = tester.getRect(find.text('Watches'));
      final icon = tester.getRect(find.byIcon(Icons.add));
      if (direction == TextDirection.ltr) {
        expect(icon.right, closeTo(bar.right - (title.left - bar.left), 0.01));
      } else {
        expect(icon.left, closeTo(bar.left + (bar.right - title.right), 0.01));
      }
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('watch edit form has a delete icon that opens confirmation', (
    tester,
  ) async {
    await tester.runAsync(
      () => controller.watchesRepository.save(Watch(id: 0, name: 'Test watch')),
    );
    await tester.pumpWidget(app(WatchesPage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test watch'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Update'), findsOneWidget);
    expect(find.byIcon(Icons.save), findsOneWidget);
    expect(find.text('Update'), findsNothing);
    expect(find.byIcon(Icons.delete), findsOneWidget);
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Name of your watch'),
      'Updated watch',
    );
    await tester.tap(find.byTooltip('Update'));
    await tester.pumpAndSettle();
    expect(find.text('Updated watch'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('measurement edit uses the update icon to save changes', (
    tester,
  ) async {
    late Watch watch;
    late Position position;
    await tester.runAsync(() async {
      final watchId = await controller.watchesRepository.save(
        const Watch(id: 0, name: 'Test watch'),
      );
      watch = Watch(id: watchId, name: 'Test watch');
      final positionId = await controller.positionsRepository.save(
        Position(id: 0, description: 'Dial up', watch: watchId),
      );
      position = Position(
        id: positionId,
        description: 'Dial up',
        watch: watchId,
      );
      await controller.offsetRateRepository.save(
        OffsetRate(
          id: 0,
          measuredPosition: positionId,
          watch: watchId,
          offsetRate: 1,
          preciseTimeEnd: DateTime(2020, 1, 2),
        ),
      );
    });
    await tester.pumpWidget(
      app(PositionDetailPage(watch: watch, position: position)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Measurements'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offset rate: 1.00 s/day'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Update'), findsOneWidget);
    expect(find.byIcon(Icons.save), findsOneWidget);
    expect(find.text('Update'), findsNothing);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Offset rate (seconds per day)'),
      '2',
    );
    await tester.tap(find.byTooltip('Update'));
    await tester.pumpAndSettle();
    expect(find.text('Offset rate: 2.00 s/day'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('home running measurement opens a fullscreen editable form', (
    tester,
  ) async {
    late Position position;
    await tester.runAsync(() async {
      final watchId = await controller.watchesRepository.save(
        const Watch(id: 0, name: 'Test watch'),
      );
      final positionId = await controller.positionsRepository.save(
        Position(id: 0, description: 'Dial up', watch: watchId),
      );
      position = Position(
        id: positionId,
        description: 'Dial up',
        watch: watchId,
      );
      await controller.offsetRateRepository.save(
        OffsetRate(
          id: 0,
          measuredPosition: positionId,
          watch: watchId,
          preciseTimeStart: DateTime(2020),
          watchTimeStart: DateTime(2020),
        ),
      );
    });
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Test watch'));
    await tester.pumpAndSettle();

    final title = find.text('Finish measurement');
    expect(title, findsOneWidget);
    expect(ModalRoute.of(tester.element(title))!.fullscreenDialog, isTrue);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byTooltip('Finish'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
    expect(
      tester
          .widget<TextFormField>(find.widgetWithText(TextFormField, 'Watch'))
          .controller!
          .text,
      'Test watch',
    );
    await tester.tap(find.byTooltip('Finish'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(await tester.runAsync(() => controller.offsetRateRepository.getAll(position)), hasLength(1));

    await tester.tap(find.text('Test watch'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('No measurements running'), findsOneWidget);
    expect(await tester.runAsync(() => controller.offsetRateRepository.getAll(position)), isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('measurement Add appears only on its tab and opens the form', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(
        const PositionDetailPage(
          watch: Watch(id: 1, name: 'Test watch'),
          position: Position(id: 1, description: 'Dial up', watch: 1),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isFalse);
    expect(find.byTooltip('Save'), findsOneWidget);
    expect(find.byTooltip('Delete'), findsOneWidget);
    expect(find.byIcon(Icons.save), findsOneWidget);
    expect(find.byIcon(Icons.delete), findsOneWidget);
    expect(find.byTooltip('Add'), findsNothing);
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete position?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Measurements'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Save'), findsNothing);
    expect(find.byTooltip('Delete'), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byTooltip('Add')),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Add measurement'), findsOneWidget);
    expect(
      tester.widget<AppBar>(find.byType(AppBar).last).centerTitle,
      isFalse,
    );
    Navigator.of(tester.element(find.text('Add measurement'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Add'), findsNothing);
    expect(find.byTooltip('Save'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('home and settings titles are left aligned on iOS', (
    tester,
  ) async {
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();
    expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();

    await tester.pumpWidget(app(const SettingsPage()));
    await tester.pumpAndSettle();
    expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('home tools are in the app bar menu and remain disabled', (
    tester,
  ) async {
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();

    expect(find.byType(FloatingActionButton), findsNothing);
    final toolsIcon = tester.widget<Icon>(find.byIcon(Icons.build_outlined));
    final context = tester.element(find.byIcon(Icons.build_outlined));
    expect(toolsIcon.color, Theme.of(context).colorScheme.primary);
    expect(find.text('Night position'), findsNothing);
    expect(find.text('Measurement'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byTooltip('Tools'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Tools'));
    await tester.pumpAndSettle();

    expect(find.text('Night position'), findsOneWidget);
    expect(find.text('Measurement'), findsOneWidget);
    expect(find.text('Get current error'), findsOneWidget);
    expect(find.byIcon(Icons.straighten), findsOneWidget);
    final items = tester.widgetList<PopupMenuItem<void>>(
      find.byType(PopupMenuItem<void>),
    );
    expect(items.length, 3);
    expect(items.every((item) => !item.enabled), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
