import 'dart:io';

import 'package:meta/meta.dart';
import 'package:path/path.dart' as p;

import '../../core/app/app_config.dart';
import '../../core/semantic/semantic_pack.dart';

/// The licence of the model in the pack (intfloat/multilingual-e5-small,
/// MIT), shown on the licences page.
const smartSearchModelLicence = 'assets/licenses/MIT-multilingual-e5-small.txt';

/// The smart search pack published with the app (built by
/// tool/semantic/build_semantic_pack.py). A new pack goes in a new release
/// under a new name, so a file the app already knows never changes.
@immutable
class SemanticPackInfo {
  const SemanticPackInfo({
    required this.fileName,
    required this.bytes,
    required this.sha256,
  });

  final String fileName;

  /// The download's size, shown before it starts.
  final int bytes;

  /// The file's SHA-256, checked before it is installed.
  final String sha256;

  Uri get url => Uri.parse('${AppConfig.smartSearchBaseUrl}/$fileName');

  static const current = SemanticPackInfo(
    fileName: 'semantic-v1.bin',
    bytes: 46319400,
    sha256: 'ed9be7d2fd11e7318a3c9b3fbd06e3a1b0a461c7b7809221015d56e321907b1a',
  );
}

/// The smart search pack on this device, in [directory].
class SemanticPackStore {
  SemanticPackStore(this.directory, {this.pack = SemanticPackInfo.current});

  final Directory directory;
  final SemanticPackInfo pack;

  File get file => File(p.join(directory.path, pack.fileName));

  /// Where a download is written before it is checked.
  File get downloadFile => File('${file.path}.download');

  bool get isInstalled => file.existsSync();

  /// Moves a checked download into place, after making sure it is a pack
  /// this app reads.
  Future<void> install(File download) async {
    final head = await download
        .openRead(0, 12)
        .fold<List<int>>([], (bytes, chunk) => bytes..addAll(chunk));
    if (head.length < 12 ||
        String.fromCharCodes(head.sublist(0, 4)) != 'QSEM' ||
        head[4] != SemanticPack.formatVersion) {
      throw const FormatException('Not a smart search pack');
    }
    await download.rename(file.path);
    // Packs of other versions are no longer used.
    for (final entity in directory.listSync()) {
      if (entity is File && entity.path != file.path) entity.deleteSync();
    }
  }

  void remove() {
    if (directory.existsSync()) directory.deleteSync(recursive: true);
  }
}
