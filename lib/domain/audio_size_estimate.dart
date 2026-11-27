// Download size estimates for recitation audio, shown before a download
// starts. Pure, so the arithmetic is unit tested without files or network.

import '../core/quran/references.dart';
import 'models/reciter.dart';

/// The Uthmani text length of every verse, by mushaf-wide id (1..6236).
///
/// Recitation time, and so MP3 size, follows the text's length closely; each
/// [Reciter.bytesPerChar] turns a length into bytes.
class VerseLengths {
  VerseLengths(this._byId)
    : assert(_byId.length == totalAyahCount, 'one length per verse');

  /// Index 0 is verse 1:1.
  final List<int> _byId;

  /// The text length a file recites (`SSSAAA.mp3`), or 0 for an unknown one.
  int lengthOf(String fileName) {
    if (fileName.length < 6) return 0;
    final surah = int.tryParse(fileName.substring(0, 3));
    final ayah = int.tryParse(fileName.substring(3, 6));
    if (surah == null || ayah == null) return 0;
    if (surah < 1 || surah > surahCount) return 0;
    if (ayah < 1 || ayah > ayahCounts[surah - 1]) return 0;
    var id = ayah;
    for (var s = 1; s < surah; s++) {
      id += ayahCounts[s - 1];
    }
    return _byId[id - 1];
  }
}

/// About how many bytes [fileNames] take for [reciters], skipping files
/// [have] already holds per reciter id.
int estimateDownloadBytes({
  required Iterable<String> fileNames,
  required List<Reciter> reciters,
  required VerseLengths lengths,
  Map<String, Set<String>> have = const {},
}) {
  var total = 0.0;
  for (final reciter in reciters) {
    final present = have[reciter.id] ?? const <String>{};
    for (final name in fileNames) {
      if (present.contains(name)) continue;
      total += lengths.lengthOf(name) * reciter.bytesPerChar;
    }
  }
  return total.round();
}
