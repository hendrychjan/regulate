import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/pages/positions_page.dart';

void main() {
  late AppController controller;

  setUp(() {
    controller = AppController(database: AppDatabase(NativeDatabase.memory()));
  });

  tearDown(() async {
    await controller.db.close();
  });

  void expectEmptyWatchSelector(WidgetTester tester) {
    expect(find.text('Select a watch'), findsOneWidget);
    expect(find.text('Create a watch first'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byTooltip('Add'), findsNothing);
    expect(tester.widget<AppBar>(find.byType(AppBar)).centerTitle, isFalse);
    final label = tester.getRect(find.text('Watch'));
    final hint = tester.getRect(find.text('Select a watch'));
    expect(label.bottom, lessThanOrEqualTo(hint.top));
    expect(tester.takeException(), isNull);
  }

  testWidgets('empty watch selector keeps its label above the hint', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: PositionsPage()));
    await tester.pumpAndSettle();

    expectEmptyWatchSelector(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });

  testWidgets('deleting the last watch restores a non-overlapping hint', (
    tester,
  ) async {
    final watchId = await tester.runAsync(
      () => controller.watchesRepository.save(Watch(id: 0, name: 'Test watch')),
    );
    await tester.pumpWidget(const MaterialApp(home: PositionsPage()));
    await tester.pumpAndSettle();

    expect(find.text('Test watch'), findsOneWidget);
    expect(find.text('No positions yet'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.byTooltip('Add')),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Create a position'), findsOneWidget);
    expect(find.text('Test watch'), findsOneWidget);
    expect(
      tester.widget<AppBar>(find.byType(AppBar).last).centerTitle,
      isFalse,
    );
    Navigator.of(tester.element(find.text('Create a position'))).pop();
    await tester.pumpAndSettle();

    await tester.runAsync(
      () => controller.watchesRepository.delete(
        Watch(id: watchId!, name: 'Test watch'),
      ),
    );
    await tester.pumpAndSettle();

    expectEmptyWatchSelector(tester);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
