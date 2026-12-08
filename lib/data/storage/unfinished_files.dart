import 'dart:io';

/// Deletes what an interrupted download or install left in [directory]
/// (the app closed mid-way): a half-written `.download` or `.part` file can
/// be tens of megabytes, and would otherwise stay until that download is
/// tried again, if ever. Call only while nothing is being downloaded into
/// [directory], as at launch. Never throws.
Future<void> deleteUnfinishedFiles(Directory directory) async {
  try {
    if (!await directory.exists()) return;
    await for (final entity in directory.list()) {
      if (entity is File &&
          (entity.path.endsWith('.download') ||
              entity.path.endsWith('.part'))) {
        await entity.delete();
      }
    }
  } on FileSystemException {
    // Unreadable or already gone: nothing to clean.
  }
}
