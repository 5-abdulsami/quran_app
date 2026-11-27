import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the device is on an unmetered connection, for "download over
/// Wi-Fi only". An interface, so tests decide the network.
abstract interface class NetworkStatus {
  /// True on Wi-Fi or Ethernet.
  Future<bool> isUnmetered();

  /// Fires whenever the connection changes.
  Stream<void> get changes;
}

class ConnectivityNetworkStatus implements NetworkStatus {
  final _connectivity = Connectivity();

  static bool _unmetered(List<ConnectivityResult> results) => results.any(
    (r) => r == ConnectivityResult.wifi || r == ConnectivityResult.ethernet,
  );

  @override
  Future<bool> isUnmetered() async {
    try {
      return _unmetered(await _connectivity.checkConnectivity());
    } on Object {
      // Unknown: never block a download the user asked for.
      return true;
    }
  }

  @override
  Stream<void> get changes => _connectivity.onConnectivityChanged;
}

final networkStatusProvider = Provider<NetworkStatus>(
  (ref) => ConnectivityNetworkStatus(),
);
