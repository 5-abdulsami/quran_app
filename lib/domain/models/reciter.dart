import 'package:meta/meta.dart';

/// What the player recites for each verse.
enum RecitationMode {
  /// The Arabic recitation only.
  arabic,

  /// The Urdu translation only.
  urdu,

  /// Each verse in Arabic, then its Urdu translation.
  arabicThenUrdu;

  bool get includesArabic => this != urdu;
  bool get includesUrdu => this != arabic;
}

/// A recitation on EveryAyah.com: one MP3 per verse, named SSSAAA.mp3 under
/// [folder]. Verse files never include the basmalah; it is 001001.mp3.
@immutable
class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    required this.folder,
    required this.language,
    required this.bytesPerChar,
  });

  /// Stable id, stored in settings and used as the download folder name.
  final String id;

  /// Display name (a proper name, not localized).
  final String name;

  /// Path under https://everyayah.com/data/.
  final String folder;

  /// 'ar' for a recitation, 'ur' for an Urdu translation.
  final String language;

  /// Average MP3 bytes per character of the verse's Uthmani text, measured
  /// on a sample of EveryAyah files. Used only to estimate download sizes.
  final double bytesPerChar;
}

/// The recitations the app offers, the default first. Each was checked to
/// have every verse. A reciter removed from here falls back to the default
/// for anyone who chose it (arabicById), and its downloads are deleted on the
/// next launch (RecitationAudioStore.removeUnknownReciters).
abstract final class Reciters {
  static const arabic = [
    Reciter(
      id: 'dosari',
      name: 'Yasser Al-Dosari',
      folder: 'Yasser_Ad-Dussary_128kbps',
      language: 'ar',
      bytesPerChar: 2210,
    ),
    Reciter(
      id: 'muaiqly',
      name: 'Maher Al-Muaiqly',
      folder: 'MaherAlMuaiqly128kbps',
      language: 'ar',
      bytesPerChar: 1714,
    ),
    Reciter(
      id: 'husary',
      name: 'Mahmoud Khalil Al-Husary',
      folder: 'Husary_128kbps',
      language: 'ar',
      bytesPerChar: 3433,
    ),
    Reciter(
      id: 'minshawi',
      name: 'Mohamed Siddiq Al-Minshawi',
      folder: 'Minshawy_Murattal_128kbps',
      language: 'ar',
      bytesPerChar: 2371,
    ),
    Reciter(
      id: 'abdulbasit',
      name: 'Abdul Basit Abdul Samad',
      folder: 'Abdul_Basit_Murattal_192kbps',
      language: 'ar',
      bytesPerChar: 3757,
    ),
    Reciter(
      id: 'sudais',
      name: 'Abdur-Rahman As-Sudais',
      folder: 'Abdurrahmaan_As-Sudais_192kbps',
      language: 'ar',
      bytesPerChar: 2528,
    ),
    Reciter(
      id: 'shuraim',
      name: 'Saud Ash-Shuraim',
      folder: 'Saood_ash-Shuraym_128kbps',
      language: 'ar',
      bytesPerChar: 1473,
    ),
  ];

  static const urdu = [
    Reciter(
      id: 'ur.shamshad',
      name: 'Shamshad Ali Khan',
      folder: 'translations/urdu_shamshad_ali_khan_46kbps',
      language: 'ur',
      bytesPerChar: 675,
    ),
  ];

  static const defaultArabicId = 'dosari';
  static const defaultUrduId = 'ur.shamshad';

  /// The Arabic reciter with [id], or the default for an unknown id.
  static Reciter arabicById(String id) =>
      arabic.firstWhere((r) => r.id == id, orElse: () => arabic.first);

  /// The Urdu reciter with [id], or the default for an unknown id.
  static Reciter urduById(String id) =>
      urdu.firstWhere((r) => r.id == id, orElse: () => urdu.first);
}
