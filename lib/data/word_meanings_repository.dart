import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:meta/meta.dart';

/// One word of a verse with its Urdu meaning.
@immutable
class WordMeaning {
  const WordMeaning({required this.arabic, required this.meaning});

  /// The word in Uthmani script.
  final String arabic;

  /// Its Urdu meaning. Empty for the few words whose meaning the source gives
  /// with a neighbouring word (مِن in مِنۢ بَعْدِ, for one).
  final String meaning;
}

/// The Urdu word-by-word meanings (Quran.com), bundled as one JSON file per
/// surah under assets/wbw/ur/ (tool/fetch_word_meanings.dart). A surah is
/// read the first time one of its verses is asked for, and a few are kept.
class WordMeaningsRepository {
  WordMeaningsRepository(this._bundle);

  final AssetBundle _bundle;
  final _surahs = <int, Future<Map<int, List<WordMeaning>>>>{};

  static const _kept = 6;

  /// The words of [surah]:[ayah], in reading order; empty if unknown.
  Future<List<WordMeaning>> verse(int surah, int ayah) async =>
      (await _surah(surah))[ayah] ?? const [];

  Future<Map<int, List<WordMeaning>>> _surah(int surah) {
    final loaded = _surahs.remove(surah);
    if (loaded != null) return _surahs[surah] = loaded;
    if (_surahs.length >= _kept) _surahs.remove(_surahs.keys.first);
    return _surahs[surah] = _load(surah);
  }

  Future<Map<int, List<WordMeaning>>> _load(int surah) async {
    if (surah < 1 || surah > 114) return const {};
    final json =
        jsonDecode(
              await _bundle.loadString(
                'assets/wbw/ur/${surah.toString().padLeft(3, '0')}.json',
                cache: false,
              ),
            )
            as Map<String, dynamic>;
    return {
      for (final MapEntry(:key, :value) in json.entries)
        int.parse(key): [
          for (final word in value as List)
            WordMeaning(
              arabic: (word as List)[0] as String,
              meaning: word[1] as String,
            ),
        ],
    };
  }
}
