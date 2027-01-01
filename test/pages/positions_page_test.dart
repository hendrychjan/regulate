import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/controllers/app_controller.dart';
import 'package:regulate/database/app_database.dart';
import 'package:regulate/forms/position_form.dart';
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
    final selector = tester.widget<DropdownButton<Watch>>(
      find.byType(DropdownButton<Watch>),
    );
    expect(selector.value, isNull);
    expect(find.byKey(const ValueKey('positions-add')), findsNothing);
    final decorator = tester.widget<InputDecorator>(find.byType(InputDecorator));
    final label = tester.getRect(find.text(decorator.decoration.labelText!));
    final hint = tester.getRect(find.byWidget(selector.hint!));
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
    await tester.tap(find.byKey(const ValueKey('positions-add')));
    await tester.pumpAndSettle();
    expect(tester.widget<PositionForm>(find.byType(PositionForm)).watch.id, watchId);
    Navigator.of(tester.element(find.byType(PositionForm))).pop();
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
