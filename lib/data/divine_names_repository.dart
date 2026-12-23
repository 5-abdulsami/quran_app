import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models/divine_name.dart';

/// The licence of the list in [DivineNamesRepository].
const divineNamesLicence = 'assets/licenses/MIT-99-names.txt';

/// The 99 Names, bundled with the app (built by tool/names/build_names.py).
class DivineNamesRepository {
  DivineNamesRepository(this._bundle);

  static const _asset = 'assets/names/names.json';

  final AssetBundle _bundle;

  // The asset never changes while the app runs, so it is decoded once.
  late final Future<List<DivineName>> _names = _load();

  Future<List<DivineName>> all() => _names;

  Future<List<DivineName>> _load() async {
    final json = jsonDecode(await _bundle.loadString(_asset)) as List<Object?>;
    return [
      for (final (i, name) in json.cast<Map<String, dynamic>>().indexed)
        (
          number: i + 1,
          arabic: name['ar'] as String,
          latin: name['latin'] as String,
          english: name['en'] as String,
          urdu: name['ur'] as String,
        ),
    ];
  }
}
