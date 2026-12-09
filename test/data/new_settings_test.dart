import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/data/settings_repository.dart';
import 'package:quran_app/domain/models/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('Urdu font, speed and Wi-Fi only persist', () async {
    SharedPreferences.setMockInitialValues({});
    final repo = SettingsRepository(await SharedPreferences.getInstance());
    final defaults = repo.load();
    expect(defaults.urduFont, UrduFont.naskh);
    expect(defaults.playbackSpeed, 1);
    expect(defaults.downloadOnWifiOnly, isFalse);

    await repo.save(
      const AppSettings(
        urduFont: UrduFont.nastaliq,
        playbackSpeed: 1.25,
        downloadOnWifiOnly: true,
      ),
    );
    final loaded = repo.load();
    expect(loaded.urduFont, UrduFont.nastaliq);
    expect(loaded.playbackSpeed, 1.25);
    expect(loaded.downloadOnWifiOnly, isTrue);
  });

  test('unknown values fall back to the defaults', () async {
    SharedPreferences.setMockInitialValues({
      'settings.urduFont': 'comic',
      'settings.recitation.speed': 3.0,
      'settings.quranFont': 'lateef', // a font since removed
    });
    final loaded = SettingsRepository(
      await SharedPreferences.getInstance(),
    ).load();
    expect(loaded.urduFont, UrduFont.naskh);
    expect(loaded.playbackSpeed, 1);
    expect(loaded.quranFont, QuranFont.indoPakNastaleeq);
  });
}
