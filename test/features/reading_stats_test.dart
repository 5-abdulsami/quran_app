import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

void main() {
  final stats = find.byKey(const ValueKey('reading-stats'));

  Future<Map<String, dynamic>> savedLog() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('stats.readingLog');
    return raw == null ? {} : jsonDecode(raw) as Map<String, dynamic>;
  }

  testWidgets('time in the reader is counted; the home screen shows the '
      'streak', (tester) async {
    var now = DateTime(2026, 1, 5, 9);
    final app = await TestApp.pump(tester, clock: () => now);
    // Nothing read yet: no card.
    expect(stats, findsNothing);

    GoRouter.of(
      tester.element(find.byType(Scaffold).first),
    ).push<void>('/surah/36').ignore();
    await app.settle(tester);
    expect(find.byType(AyahTile), findsWidgets);
    // Two and a half minutes with the reader open.
    now = now.add(const Duration(seconds: 150));
    await tester.pump(const Duration(seconds: 30));
    GoRouter.of(tester.element(find.byType(AyahTile).first)).go('/');
    await app.settle(tester);

    final seconds = (await savedLog())['seconds'] as Map;
    expect(seconds['2026-01-05'], 150);
    await tester.scrollUntilVisible(
      stats,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      find.descendant(of: stats, matching: find.text('1 day streak')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: stats, matching: find.text('3 min this week')),
      findsOneWidget,
    );
    await app.dispose(tester);
  });

  testWidgets('the stats screen', (tester) async {
    final app = await TestApp.pump(
      tester,
      location: '/stats',
      prefs: {
        'stats.readingLog': jsonEncode({
          'seconds': {
            '2025-12-20': 600,
            '2025-12-21': 600,
            '2025-12-22': 600,
            '2025-12-23': 600,
            '2026-01-03': 120,
            '2026-01-04': 900,
            '2026-01-05': 30,
          },
          'khatams': 1,
        }),
      },
    );
    // Current streak: the 3rd and 4th (today, the 5th, still has time).
    expect(find.text('Current streak'), findsOneWidget);
    expect(find.text('2 days'), findsOneWidget);
    expect(find.text('4 days'), findsOneWidget); // best
    expect(find.text('6'), findsOneWidget); // days read
    expect(find.text('1'), findsOneWidget); // khatams
    expect(find.text('15 min'), findsOneWidget); // the 4th, this week
    await app.dispose(tester);
  });

  testWidgets('a Khatam completed is counted, and its reading day', (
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
    await tester.tap(find.byKey(const ValueKey('khatam-mark-read')));
    await app.settle(tester);
    final log = await savedLog();
    expect(log['khatams'], 1);
    expect((log['seconds'] as Map)['2026-01-05'], 60);
    await app.dispose(tester);
  });

  testWidgets('from a Khatam reading to the mushaf and back: the time is '
      'counted, and closing the mushaf is no error', (tester) async {
    var now = DateTime(2026, 1, 5, 9);
    final app = await TestApp.pump(
      tester,
      location: '/khatam',
      clock: () => now,
      prefs: {
        'khatam.plan': jsonEncode({
          'start': '2026-01-05',
          'days': 30,
          'done': <int>[],
        }),
      },
    );
    await tester.tap(find.byKey(const ValueKey('khatam-read')));
    await app.settle(tester);
    now = now.add(const Duration(minutes: 3));
    await tester.pageBack();
    await app.settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('khatam-read')), findsOneWidget);
    final seconds = (await savedLog())['seconds'] as Map;
    expect(seconds['2026-01-05'], 180);
    await app.dispose(tester);
  });
}
