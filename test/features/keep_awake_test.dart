import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_app/features/reader/ayah_tile.dart';
import 'package:quran_app/features/reader/reader_controls.dart';
import 'package:quran_app/features/settings/settings_controller.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('a reader keeps the screen on, by default, and follows the '
      'setting while open', (tester) async {
    final calls = <bool>[];
    final app = await TestApp.pump(
      tester,
      location: '/surah/36',
      overrides: [
        screenWakeProvider.overrideWithValue(({required on}) => calls.add(on)),
      ],
    );
    expect(calls, [true]);

    final container = ProviderScope.containerOf(
      tester.element(find.byType(AyahTile).first),
    );
    await container
        .read(settingsControllerProvider.notifier)
        .setKeepScreenAwake(keepAwake: false);
    await app.settle(tester);
    expect(calls, [true, false]);

    await container
        .read(settingsControllerProvider.notifier)
        .setKeepScreenAwake(keepAwake: true);
    await app.settle(tester);
    expect(calls.last, isTrue);

    // Leaving the reader lets the screen sleep again.
    GoRouter.of(tester.element(find.byType(AyahTile).first)).go('/');
    await app.settle(tester);
    expect(calls.last, isFalse);
    await app.dispose(tester);
  });

  testWidgets('the mushaf too', (tester) async {
    final calls = <bool>[];
    final app = await TestApp.pump(
      tester,
      location: '/mushaf?page=5',
      overrides: [
        screenWakeProvider.overrideWithValue(({required on}) => calls.add(on)),
      ],
    );
    expect(calls, [true]);
    await app.dispose(tester);
    expect(calls.last, isFalse);
  });
}
