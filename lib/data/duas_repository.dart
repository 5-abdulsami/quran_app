import 'dart:convert';

import 'package:flutter/services.dart';

import '../domain/models/dua.dart';

/// The duas, bundled with the app (built by tool/duas/build_duas.py).
class DuasRepository {
  DuasRepository(this._bundle);

  static const _asset = 'assets/duas/duas.json';

  final AssetBundle _bundle;

  // The asset never changes while the app runs, so it is decoded once.
  late final Future<List<DuaCategory>> _categories = _load();

  Future<List<DuaCategory>> categories() => _categories;

  Future<List<DuaCategory>> _load() async {
    final json = jsonDecode(await _bundle.loadString(_asset)) as List<Object?>;
    return [
      for (final category in json.cast<Map<String, dynamic>>())
        DuaCategory.fromJson(category),
    ];
  }
}
