import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../data/place_store.dart';
import '../../domain/models/place.dart';
import '../../providers.dart';

/// Why the place could not be found.
enum PlaceProblem {
  /// Location is turned off on the phone.
  serviceOff,
  denied,

  /// Denied for good: only the system settings can allow it now.
  deniedForever,
  failed,
}

/// Finds where the phone is. An interface so tests need no plugin.
abstract interface class PlaceLocator {
  /// The place, or why not. Asks for permission when it may.
  Future<(Place?, PlaceProblem?)> locate();

  /// The system settings that would fix [problem].
  Future<void> openSettingsFor(PlaceProblem problem);
}

/// [PlaceLocator] on geolocator. City accuracy is plenty.
class GeolocatorPlaceLocator implements PlaceLocator {
  const GeolocatorPlaceLocator();

  @override
  Future<(Place?, PlaceProblem?)> locate() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return (null, PlaceProblem.serviceOff);
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        return (null, PlaceProblem.denied);
      }
      if (permission == LocationPermission.deniedForever) {
        return (null, PlaceProblem.deniedForever);
      }
      final position =
          await Geolocator.getLastKnownPosition() ??
          await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
              timeLimit: Duration(seconds: 20),
            ),
          );
      return ((lat: position.latitude, lng: position.longitude), null);
    } on Object {
      return (null, PlaceProblem.failed);
    }
  }

  @override
  Future<void> openSettingsFor(PlaceProblem problem) async {
    problem == PlaceProblem.serviceOff
        ? await Geolocator.openLocationSettings()
        : await Geolocator.openAppSettings();
  }
}

final placeLocatorProvider = Provider<PlaceLocator>(
  (ref) => const GeolocatorPlaceLocator(),
);

final placeStoreProvider = Provider<PlaceStore>(
  (ref) => PlaceStore(ref.watch(sharedPreferencesProvider)),
);

/// The last place found, or null before the first.
class PlaceNotifier extends Notifier<Place?> {
  @override
  Place? build() => ref.watch(placeStoreProvider).load();

  /// Finds the place again and keeps it. Null when it worked; when it did
  /// not, the last place stays.
  Future<PlaceProblem?> locate() async {
    final (place, problem) = await ref.read(placeLocatorProvider).locate();
    if (place != null && ref.mounted) {
      state = place;
      await ref.read(placeStoreProvider).save(place);
    }
    return problem;
  }
}

final placeProvider = NotifierProvider<PlaceNotifier, Place?>(
  PlaceNotifier.new,
);
