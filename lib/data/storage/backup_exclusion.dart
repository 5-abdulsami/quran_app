import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Keeps data the app can download or rebuild out of the phone's cloud
/// backup, so backups stay small and hold only what would be lost.
///
/// iOS backs up the app's support folder to iCloud unless told otherwise
/// (and App Store Review Guideline 2.23 requires downloadable content to be
/// left out); this marks a file or folder, through AppDelegate.swift. On
/// Android the same is done once, by the backup rules in the manifest, so
/// this does nothing there.
abstract final class BackupExclusion {
  static const _channel = MethodChannel('quran_app/backup');

  /// Leaves [entity] (and, for a folder, everything in it) out of backup.
  /// A folder is created if it does not exist, so it can be marked before
  /// anything is downloaded into it. Never throws.
  static Future<void> exclude(FileSystemEntity entity) async {
    if (!Platform.isIOS) return;
    try {
      if (entity is Directory) await entity.create(recursive: true);
      if (!await entity.exists()) return;
      await _channel.invokeMethod<void>('exclude', {'path': entity.path});
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(exception: error, stack: stack, library: 'backup'),
      );
    }
  }
}
