import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Routes every uncaught error to the log instead of crashing the app, and
/// replaces Flutter's red (debug) / grey (release) error box with a calm,
/// language-neutral placeholder in release builds.
///
/// No crash-reporting SDK is used: the app collects no data. Native crashes
/// and ANRs still reach Google Play's Android vitals.
abstract final class AppErrorHandling {
  static void install() {
    final presentError = FlutterError.onError;
    FlutterError.onError = (details) {
      presentError?.call(details);
      _log(details.exception, details.stack, details.library);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      _log(error, stack, 'platform');
      return true; // Handled: keep the app running.
    };
    if (kReleaseMode) {
      ErrorWidget.builder = (_) => const _ErrorPlaceholder();
    }
  }

  static void _log(Object error, StackTrace? stack, String? library) =>
      developer.log(
        '$error',
        name: 'quran_app${library == null ? '' : '.$library'}',
        error: error,
        stackTrace: stack,
        level: 1000,
      );
}

/// Shown in place of a widget that failed to build. Depends on nothing
/// inherited, since it can appear outside the app's theme and localisations.
class _ErrorPlaceholder extends StatelessWidget {
  const _ErrorPlaceholder();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(16),
    child: Center(
      child: Icon(Icons.error_outline, size: 32, color: Color(0x80888888)),
    ),
  );
}
