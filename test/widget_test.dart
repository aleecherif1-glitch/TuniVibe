import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:event_connect/main.dart';
import 'package:event_connect/widgets/event_card.dart';

void main() {
  testWidgets('splash opens the TuniVibe home screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TuniVibeApp());
    expect(find.text('TuniVibe'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    expect(find.text('Découvrez la Tunisie autrement.'), findsOneWidget);
    expect(find.text('À découvrir'), findsOneWidget);
    expect(find.text('Explorer'), findsAtLeastNWidgets(1));
  });

  testWidgets('favorites can be added and removed locally', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TuniVibeApp());
    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Dernière ligne droite').first,
      250,
      scrollable: find.byType(Scrollable).first,
    );
    final eventCard = find.ancestor(
      of: find.text('Dernière ligne droite').first,
      matching: find.byType(EventCard),
    );
    await tester.tap(
      find.descendant(
        of: eventCard,
        matching: find.byIcon(Icons.favorite_border_rounded),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(Icons.favorite_border_rounded),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dernière ligne droite'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.favorite_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Vos coups de cœur apparaîtront ici'), findsOneWidget);
  });
}
