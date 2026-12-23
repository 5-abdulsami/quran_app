import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/place.dart';

/// Keeps where the reader is (to the city), on the device only: for the
/// Qibla and for Fajr.
class PlaceStore {
  PlaceStore(this._prefs);

  final SharedPreferences _prefs;

  // Named for the Qibla, which came first.
  static const _latKey = 'qibla.latitude';
  static const _lngKey = 'qibla.longitude';

  Place? load() {
    final lat = _prefs.getDouble(_latKey);
    final lng = _prefs.getDouble(_lngKey);
    return lat == null || lng == null ? null : (lat: lat, lng: lng);
  }

  Future<void> save(Place place) async {
    await _prefs.setDouble(_latKey, place.lat);
    await _prefs.setDouble(_lngKey, place.lng);
  }
}
