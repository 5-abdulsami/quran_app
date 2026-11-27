// What the user can save for offline listening: a surah or a juz.

import 'package:meta/meta.dart';

@immutable
sealed class DownloadTarget {
  const DownloadTarget();

  /// Stable text form, persisted while a download is pending.
  String get id;

  /// Parses [id]; null for anything unknown or out of range.
  static DownloadTarget? parse(String id) {
    final parts = id.split(':');
    if (parts.length != 2) return null;
    final number = int.tryParse(parts[1]);
    if (number == null) return null;
    return switch (parts[0]) {
      's' when number >= 1 && number <= 114 => SurahDownload(number),
      'j' when number >= 1 && number <= 30 => JuzDownload(number),
      _ => null,
    };
  }
}

final class SurahDownload extends DownloadTarget {
  const SurahDownload(this.surah);
  final int surah;

  @override
  String get id => 's:$surah';

  @override
  bool operator ==(Object other) =>
      other is SurahDownload && other.surah == surah;

  @override
  int get hashCode => Object.hash('s', surah);
}

final class JuzDownload extends DownloadTarget {
  const JuzDownload(this.juz);
  final int juz;

  @override
  String get id => 'j:$juz';

  @override
  bool operator ==(Object other) => other is JuzDownload && other.juz == juz;

  @override
  int get hashCode => Object.hash('j', juz);
}
