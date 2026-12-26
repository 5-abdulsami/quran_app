import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/features/search/voice_search.dart';

import '../../helpers/test_app.dart';

void main() {
  final mic = find.byKey(const ValueKey('voice-search'));

  testWidgets('asks for the language once, then searches what was said', (
    tester,
  ) async {
    final languages = <String>[];
    final app = await TestApp.pump(
      tester,
      location: '/search',
      overrides: [
        voiceSearchSupportedProvider.overrideWithValue(true),
        voiceListenerProvider.overrideWithValue(({
          required language,
          required prompt,
        }) async {
          languages.add(language);
          return ['open surah yaseen'];
        }),
      ],
    );
    await tester.tap(mic);
    await app.settle(tester);
    await tester.tap(find.byKey(const ValueKey('language-ur')));
    await app.settle(tester);
    expect(languages, ['ur']);
    expect(find.byKey(const ValueKey('search-go-to')), findsOneWidget);

    await tester.tap(find.byTooltip('Clear'));
    await app.settle(tester);
    await tester.tap(mic);
    await app.settle(tester);
    expect(languages, ['ur', 'ur']);
    await app.dispose(tester);
  });

  testWidgets('says so on a phone without speech recognition', (tester) async {
    final app = await TestApp.pump(
      tester,
      location: '/search',
      prefs: {'settings.voiceLanguage': 'en'},
      overrides: [
        voiceSearchSupportedProvider.overrideWithValue(true),
        voiceListenerProvider.overrideWithValue(
          ({required language, required prompt}) async =>
              throw PlatformException(code: 'unavailable'),
        ),
      ],
    );
    await tester.tap(mic);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining("isn't available"), findsOneWidget);
    await app.settle(tester);
    await app.dispose(tester);
  });
}
