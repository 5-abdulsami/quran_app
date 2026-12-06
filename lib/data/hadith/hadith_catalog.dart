import 'package:meta/meta.dart';

import '../../core/app/app_config.dart';
import '../../domain/models/hadith.dart';

/// One downloadable collection: the pack tool/build_hadith_packs.dart
/// writes, as published in the app's GitHub release.
@immutable
class HadithPack {
  const HadithPack({
    required this.collection,
    required this.bytes,
    required this.sha256,
    required this.hadithCount,
  });

  final HadithCollection collection;

  /// The download's size, shown before it starts and checked after.
  final int bytes;

  /// The file's SHA-256, checked before it is installed.
  final String sha256;
  final int hadithCount;

  Uri get url =>
      Uri.parse('${AppConfig.hadithPacksBaseUrl}/${collection.id}.json.gz');
}

/// The collections the Hadith tab offers.
abstract final class HadithCatalog {
  static const packs = {
    HadithCollection.bukhari: HadithPack(
      collection: HadithCollection.bukhari,
      bytes: 5386130,
      sha256:
          'aa0f8aad1183fadffa9cc563c07102f94d9e0627a871a1ebd0a934c07f04ad0f',
      hadithCount: 7277,
    ),
    HadithCollection.muslim: HadithPack(
      collection: HadithCollection.muslim,
      bytes: 3917757,
      sha256:
          '40dd3302202691bcd5fbaff2f00d9b334acc236df69a64800c3df527d512e5e9',
      hadithCount: 7459,
    ),
  };
}
