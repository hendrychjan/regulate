import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regulate/components/info_card.dart';

void main() {
  testWidgets('card types use readable themed colors in light and dark modes', (
    tester,
  ) async {
    for (final brightness in Brightness.values) {
      final scheme = ColorScheme.fromSeed(
        seedColor: Colors.blue,
        brightness: brightness,
      );
      final backgrounds = <InfoCardType, Color>{};

      for (final type in InfoCardType.values) {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(colorScheme: scheme),
            home: Scaffold(
              body: InfoCard(type: type, message: 'Example'),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final card = find.byType(InfoCard);
        final container = tester.widget<Container>(
          find.descendant(of: card, matching: find.byType(Container)).first,
        );
        final background = (container.decoration! as BoxDecoration).color!;
        final foreground = tester
            .widget<Text>(
              find.descendant(of: card, matching: find.byType(Text)),
            )
            .style!
            .color!;
        final light = math.max(
          background.computeLuminance(),
          foreground.computeLuminance(),
        );
        final dark = math.min(
          background.computeLuminance(),
          foreground.computeLuminance(),
        );
        expect((light + 0.05) / (dark + 0.05), greaterThanOrEqualTo(4.5));
        expect(
          tester
              .widget<Icon>(
                find.descendant(of: card, matching: find.byType(Icon)),
              )
              .icon,
          isNotNull,
        );
        backgrounds[type] = background;
      }

      expect(backgrounds[InfoCardType.message], scheme.primaryContainer);
      expect(
        backgrounds[InfoCardType.message],
        isNot(backgrounds[InfoCardType.info]),
      );
      expect(backgrounds[InfoCardType.error], scheme.errorContainer);
    }
  });

  testWidgets('custom icon overrides the type icon', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: InfoCard(
            message: 'Example',
            type: InfoCardType.warning,
            icon: Icons.watch,
          ),
        ),
      ),
    );

    expect(tester.widget<Icon>(find.byType(Icon)).icon, Icons.watch);
  });
}
