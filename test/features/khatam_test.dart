import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/mushaf/mushaf_page_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

void main() {
  final card = find.byKey(const ValueKey('khatam-card'));

  Future<void> showCard(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      card,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    // All of it, clear of the navigation bar.
    await Scrollable.ensureVisible(tester.element(card), alignment: 0.5);
    await tester.pumpAndSettle();
  }

  testWidgets('from the home screen: plan 15 days, read, tick off', (
    tester,
  ) async {
    final app = await TestApp.pump(tester);
    await showCard(tester);
    expect(
      find.descendant(of: card, matching: find.text('Khatam planner')),
      findsOneWidget,
    );
    await tester.tap(card);
    await app.settle(tester);

    // 30 days by default; any number can be chosen.
    expect(find.byKey(const ValueKey('khatam-days')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('khatam-days'))).data,
      '30 days',
    );
    expect(find.text('About 21 pages a day'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, '15 days'));
    await app.settle(tester);
    await tester.tap(find.byTooltip('Increase'));
    await app.settle(tester);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('khatam-days'))).data,
      '16 days',
    );
    await tester.tap(find.byTooltip('Decrease'));
    await app.settle(tester);
    await tester.tap(find.byKey(const ValueKey('khatam-start')));
    await app.settle(tester);

    expect(find.text('Day 1 of 15'), findsOneWidget);
    expect(find.text('On track'), findsOneWidget);
    // 604 pages in 15: 40 or 41 a day.
    expect(find.text('Pages 1–40'), findsOneWidget);
    expect(
      find.textContaining('Al-Faatiha 1:1 – Al-Baqara 2:'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('khatam-mark-read')));
    await app.settle(tester);
    expect(find.text('Pages 41–80'), findsOneWidget);
    expect(find.textContaining('1 of 15 readings done'), findsOneWidget);
    expect(find.text('On track'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(prefs.getString('khatam.plan')!) as Map;
    expect(saved['days'], 15);
    expect(saved['done'], [0]);

    // Read opens the mushaf at the reading's first page.
    await tester.tap(find.byKey(const ValueKey('khatam-read')));
    await app.settle(tester);
    expect(find.byKey(MushafPageView.keyFor(41)), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('home shows the running plan and how it stands', (tester) async {
    final app = await TestApp.pump(
      tester,
      // Started on 1 January; the test clock is 5 January.
      prefs: {
        'khatam.plan': jsonEncode({
          'start': '2026-01-01',
          'days': 30,
          'done': [0, 1],
        }),
      },
    );
    await showCard(tester);
    expect(
      find.descendant(
        of: card,
        matching: find.text('Khatam planner · Day 5 of 30'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('2 days behind')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Pages 41–60')),
      findsOneWidget,
    );
    final markRead = find.descendant(
      of: card,
      matching: find.byKey(const ValueKey('khatam-mark-read')),
    );
    await tester.ensureVisible(markRead);
    await app.settle(tester);
    await tester.tap(markRead);
    await app.settle(tester);
    expect(
      find.descendant(of: card, matching: find.text('1 day behind')),
      findsOneWidget,
    );
    await app.dispose(tester);
  });

  testWidgets('the last reading completes the Khatam; then a new one', (
    tester,
  ) async {
    final app = await TestApp.pump(
      tester,
      location: '/khatam',
      prefs: {
        'khatam.plan': jsonEncode({
          'start': '2026-01-04',
          'days': 2,
          'done': [0],
        }),
      },
    );
    expect(find.text('Page 303–604'), findsNothing);
    expect(find.text('Pages 303–604'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('khatam-mark-read')));
    await app.settle(tester);
    expect(find.text('Khatam complete'), findsOneWidget);
    expect(find.textContaining('MashaAllah'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('khatam-new')));
    await app.settle(tester);
    expect(find.byKey(const ValueKey('khatam-start')), findsOneWidget);
    await app.dispose(tester);
  });

  testWidgets('a plan can be ended, after confirming', (tester) async {
    final app = await TestApp.pump(
      tester,
      location: '/khatam',
      prefs: {
        'khatam.plan': jsonEncode({
          'start': '2026-01-05',
          'days': 30,
          'done': <int>[],
        }),
      },
    );
    await tester.tap(find.byKey(const ValueKey('khatam-menu')));
    await app.settle(tester);
    await tester.tap(find.text('End plan'));
    await app.settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'End plan'));
    await app.settle(tester);
    expect(find.byKey(const ValueKey('khatam-start')), findsOneWidget);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('khatam.plan'), isNull);
    await app.dispose(tester);
  });
}
