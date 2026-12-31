import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaato/app.dart';
import 'package:kaato/features/rules/rules_view.dart';
import 'package:kaato/theme/icons.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_utils.dart';

Future<void> pumpToGame(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: KaatoApp()));
  await tester.pumpAndSettle();
  await tester.tap(find.text('I know the rules, start scoring'));
  await tester.pumpAndSettle();
  await addPlayers(tester, ['Anna', 'Björn']);
  await tester.tap(find.text('Start game'));
  await tester.pumpAndSettle();
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('rules panel opens in-game with categories and active rules', (
    tester,
  ) async {
    await pumpToGame(tester);

    await tester.tap(find.byIcon(KaatoIcons.help));
    await tester.pumpAndSettle();

    // Categorized rows, collapsed by default (progressive disclosure).
    expect(find.text('Setup & field'), findsOneWidget);
    expect(find.text('Overshoot & reset'), findsOneWidget);
    expect(find.text('The formation'), findsNothing);

    // Expanding a category reveals its rule cards.
    await tester.tap(find.text('Setup & field'));
    await tester.pumpAndSettle();
    expect(find.text('The formation'), findsOneWidget);

    // And closes again in place.
    await tester.tap(find.text('Setup & field'));
    await tester.pumpAndSettle();
    expect(find.text('The formation'), findsNothing);

    // The house rules of the current game, below the categories.
    await tester.scrollUntilVisible(
      find.text('Target score'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(RulesView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(find.text('50'), findsOneWidget);
    expect(find.text('Back to 25'), findsOneWidget);
  });

  testWidgets('category rows announce whether they are open', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpToGame(tester);
    await tester.tap(find.byIcon(KaatoIcons.help));
    await tester.pumpAndSettle();

    final row = find.bySemanticsLabel('Setup & field');
    expect(
      tester.getSemantics(row),
      isSemantics(isButton: true, hasExpandedState: true, isExpanded: false),
    );
    await tester.tap(find.text('Setup & field'));
    await tester.pumpAndSettle();
    expect(tester.getSemantics(row), isSemantics(isExpanded: true));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('search flattens to matching rule cards', (tester) async {
    await pumpToGame(tester);
    await tester.tap(find.byIcon(KaatoIcons.help));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'leaning');
    await tester.pumpAndSettle();

    expect(find.text("Leaning pins don't count"), findsOneWidget);
    expect(find.text('Setup & field'), findsNothing);
  });

  testWidgets('miss dots deep-link to the elimination rule', (tester) async {
    await pumpToGame(tester);

    // Dots only appear once a miss exists (audit #6): record one first.
    await tester.tap(find.text('Miss'));
    await tester.pumpAndSettle();
    // Tap the miss-streak dots on the player card.
    await tester.tap(
      find.byIcon(KaatoIcons.dotFilled).first,
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();

    // Panel opens with the misses category already expanded.
    expect(find.text("Three misses and you're out"), findsOneWidget);
  });
}
