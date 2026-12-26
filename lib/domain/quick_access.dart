import 'package:meta/meta.dart';

/// A shortcut in the home screen's quick-access row. Saved as its [id].
///
/// A new kind of shortcut needs a class here, its case in [tryParse], and
/// its look in `QuickAccess` (lib/features/home/quick_access.dart).
@immutable
sealed class QuickAccessItem {
  const QuickAccessItem();

  /// The item saved as [id]; null when this version does not know it.
  static QuickAccessItem? tryParse(String id) {
    if (id == const NamesShortcut().id) return const NamesShortcut();
    final parts = id.split(':');
    final numbers = [for (final part in parts.skip(1)) ?int.tryParse(part)];
    if (numbers.length != parts.length - 1) return null;
    return switch ((parts.first, numbers)) {
      ('surah', [final n]) when n >= 1 && n <= 114 => SurahShortcut(n),
      ('verse', [final s, final a]) when s >= 1 && s <= 114 && a >= 1 =>
        VerseShortcut(s, a),
      _ => null,
    };
  }

  /// The row before the reader changes it.
  static const defaults = <QuickAccessItem>[
    SurahShortcut(18),
    SurahShortcut(36),
    SurahShortcut(55),
    SurahShortcut(67),
    SurahShortcut(56),
    NamesShortcut(),
    ayatAlKursi,
    lastVersesOfBaqarah,
  ];

  static const ayatAlKursi = VerseShortcut(2, 255);
  static const lastVersesOfBaqarah = VerseShortcut(2, 285);

  String get id;

  @override
  bool operator ==(Object other) => other is QuickAccessItem && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Opens a surah.
final class SurahShortcut extends QuickAccessItem {
  const SurahShortcut(this.surah);

  final int surah;

  @override
  String get id => 'surah:$surah';
}

/// Opens a surah at one verse.
final class VerseShortcut extends QuickAccessItem {
  const VerseShortcut(this.surah, this.ayah);

  final int surah;
  final int ayah;

  @override
  String get id => 'verse:$surah:$ayah';
}

/// Opens the 99 Names of Allah.
final class NamesShortcut extends QuickAccessItem {
  const NamesShortcut();

  @override
  String get id => 'names';
}
