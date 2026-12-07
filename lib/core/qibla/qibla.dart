// The direction and distance to the Kaaba from any point. Pure Dart.

import 'dart:math' as math;

/// The Kaaba, Makkah.
const kaabaLatitude = 21.422487;
const kaabaLongitude = 39.826206;

double _radians(double degrees) => degrees * math.pi / 180;

/// The initial great-circle bearing from ([latitude], [longitude]) to the
/// Kaaba, in degrees clockwise from true north (0..360).
double qiblaBearing(double latitude, double longitude) {
  final phi = _radians(latitude);
  final phiK = _radians(kaabaLatitude);
  final deltaLambda = _radians(kaabaLongitude - longitude);
  final y = math.sin(deltaLambda);
  final x =
      math.cos(phi) * math.tan(phiK) - math.sin(phi) * math.cos(deltaLambda);
  final bearing = math.atan2(y, x) * 180 / math.pi;
  return (bearing + 360) % 360;
}

/// The great-circle distance to the Kaaba, in kilometres.
double distanceToKaabaKm(double latitude, double longitude) {
  const earthRadiusKm = 6371.0;
  final dPhi = _radians(kaabaLatitude - latitude);
  final dLambda = _radians(kaabaLongitude - longitude);
  final a =
      math.pow(math.sin(dPhi / 2), 2) +
      math.cos(_radians(latitude)) *
          math.cos(_radians(kaabaLatitude)) *
          math.pow(math.sin(dLambda / 2), 2);
  return 2 * earthRadiusKm * math.asin(math.sqrt(a));
}

/// The signed turn, in degrees (-180..180), from [heading] to [target]:
/// positive is clockwise (turn right).
double turnTowards(double heading, double target) =>
    ((target - heading + 540) % 360) - 180;
