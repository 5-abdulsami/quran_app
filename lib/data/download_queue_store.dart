import 'package:shared_preferences/shared_preferences.dart';

import '../domain/audio_download_target.dart';

/// Remembers recitation downloads not yet finished, so the next launch can
/// resume them after the app was closed or killed.
class DownloadQueueStore {
  DownloadQueueStore(this._prefs);

  final SharedPreferences _prefs;

  static const _key = 'audio.downloads.pending';

  List<DownloadTarget> load() => [
    for (final id in _prefs.getStringList(_key) ?? const <String>[])
      ?DownloadTarget.parse(id),
  ];

  Future<void> save(List<DownloadTarget> pending) => pending.isEmpty
      ? _prefs.remove(_key)
      : _prefs.setStringList(_key, [for (final t in pending) t.id]);
}
