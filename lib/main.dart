import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/divine_names_repository.dart';
import 'data/semantic/semantic_pack_store.dart';
import 'features/bootstrap/app_bootstrap.dart';
import 'ui/error_handling.dart';
import 'ui/system_ui.dart';
import 'ui/theme/quran_typography.dart';

Future<void> main() async {
  // The system launch screen stays up until the app is ready to show
  // (AppBootstrap allows the first frame): one splash, then the app.
  WidgetsFlutterBinding.ensureInitialized().deferFirstFrame();
  AppErrorHandling.install();
  registerLicenses();
  unawaited(SystemBars.enableEdgeToEdge());
  // Background playback is set up alongside, not before, the first frame:
  // only the first Play waits for it.
  final backgroundAudio = _initBackgroundAudio();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    AppBootstrap(
      prefs: prefs,
      backgroundAudio: backgroundAudio,
      firstFrameDeferred: true,
    ),
  );
}

/// Lets recitation keep playing in the background, with media controls in
/// the notification and on the lock screen.
Future<void> _initBackgroundAudio() async {
  try {
    await JustAudioBackground.init(
      androidNotificationChannelId: 'com.samionyx.quran_app.recitation',
      androidNotificationChannelName: 'Recitation',
      androidNotificationIcon: 'drawable/ic_stat_recitation',
      androidNotificationOngoing: true,
    );
  } on Object catch (error, stack) {
    // Platforms without the plugin still run; only background audio is lost.
    FlutterError.reportError(
      FlutterErrorDetails(exception: error, stack: stack, library: 'audio'),
    );
  }
}

/// Adds the licences of the bundled fonts, the smart search model and the
/// 99 Names to Flutter's licence page.
void registerLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (label, asset) in [
      for (final font in QuranFonts.all) (font.label, font.licenceAsset),
      ...supportFontLicences,
    ]) {
      yield LicenseEntryWithLineBreaks([
        '$label (font)',
      ], await rootBundle.loadString(asset));
    }
    // Smart search's downloadable model.
    yield LicenseEntryWithLineBreaks([
      'multilingual-e5-small (smart search model)',
    ], await rootBundle.loadString(smartSearchModelLicence));
    yield LicenseEntryWithLineBreaks([
      'asmaulhusna (99 Names of Allah)',
    ], await rootBundle.loadString(divineNamesLicence));
  });
}
