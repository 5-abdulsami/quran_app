import 'package:flutter/foundation.dart';

/// Where a dua comes from. Every hadith here is graded Sahih.
enum DuaSource {
  quran,
  bukhari,
  muslim,
  abudawud,
  tirmidhi,
  ibnmajah,
  nasaikubra,
  ibnhibban;

  /// Whether the source's own name already says its hadith are authentic.
  bool get isSahihByName =>
      this == bukhari || this == muslim || this == ibnhibban;
}

/// One citation: "Sahih Muslim 2723 b", "Quran 2:285-286".
@immutable
class DuaReference {
  const DuaReference(this.source, this.number);

  /// From "muslim:2723 b" or "quran:2:255".
  factory DuaReference.parse(String text) {
    final i = text.indexOf(':');
    return DuaReference(
      DuaSource.values.byName(text.substring(0, i)),
      text.substring(i + 1),
    );
  }

  final DuaSource source;

  /// As its collection numbers it; for the Quran a surah ("112"), a verse
  /// ("2:255") or a range ("2:285-286").
  final String number;

  /// The surah and first verse of a Quran reference.
  ({int surah, int? ayah})? get verse {
    if (source != DuaSource.quran) return null;
    final parts = number.split(RegExp('[:-]')).map(int.parse).toList();
    return (surah: parts[0], ayah: parts.length > 1 ? parts[1] : null);
  }

  /// The page where the wording and the grading can be checked.
  Uri get link => switch (source) {
    DuaSource.quran => Uri.parse(
      'https://quran.com/${number.replaceFirst(':', '/')}',
    ),
    DuaSource.nasaikubra => Uri.parse(
      'https://hadeethenc.com/en/browse/hadith/10950',
    ),
    DuaSource.ibnhibban => Uri.parse('https://sunnah.com/hisn:139'),
    _ => Uri.parse(
      'https://sunnah.com/${source.name}:${number.replaceAll(' ', '')}',
    ),
  };
}

/// A text in the app's three languages.
@immutable
class DuaText {
  const DuaText({required this.en, required this.ur, required this.ar});

  factory DuaText.fromJson(Map<String, dynamic> json) => DuaText(
    en: json['en'] as String,
    ur: json['ur'] as String,
    ar: json['ar'] as String,
  );

  final String en;
  final String ur;
  final String ar;

  String of(String languageCode) => switch (languageCode) {
    'ur' => ur,
    'ar' => ar,
    _ => en,
  };
}

/// One dua, with its translations and where it comes from.
@immutable
class Dua {
  const Dua({
    required this.id,
    required this.title,
    required this.arabic,
    required this.english,
    required this.urdu,
    required this.references,
    this.indopak,
    this.times,
    this.note,
  });

  factory Dua.fromJson(Map<String, dynamic> json) => Dua(
    id: json['id'] as String,
    title: DuaText.fromJson(json['title'] as Map<String, dynamic>),
    arabic: json['ar'] as String,
    english: json['en'] as String,
    urdu: json['ur'] as String,
    references: [
      for (final ref in (json['refs'] as List).cast<String>())
        DuaReference.parse(ref),
    ],
    indopak: json['indopak'] as String?,
    times: json['times'] as int?,
    note: json['note'] == null
        ? null
        : DuaText.fromJson(json['note'] as Map<String, dynamic>),
  );

  final String id;
  final DuaText title;
  final String arabic;
  final String english;
  final String urdu;
  final List<DuaReference> references;

  /// The Quran's words in the Indo-Pak text, which only the Indo-Pak font
  /// draws; [arabic] then holds the same words in the Uthmani text, which any
  /// app can show when they are copied or shared.
  final String? indopak;

  bool get isQuran => indopak != null;

  /// How many times it is said, when the hadith gives a number.
  final int? times;

  /// When and how it is said, after the hadith.
  final DuaText? note;
}

/// Duas for one part of the day or one need.
@immutable
class DuaCategory {
  const DuaCategory({
    required this.id,
    required this.title,
    required this.duas,
  });

  factory DuaCategory.fromJson(Map<String, dynamic> json) => DuaCategory(
    id: json['id'] as String,
    title: DuaText.fromJson(json['title'] as Map<String, dynamic>),
    duas: [
      for (final dua in (json['duas'] as List).cast<Map<String, dynamic>>())
        Dua.fromJson(dua),
    ],
  );

  final String id;
  final DuaText title;
  final List<Dua> duas;
}
