import 'dart:math';

double haversineDistanceKm(
  double latitude1,
  double longitude1,
  double latitude2,
  double longitude2,
) {
  const earthRadiusKm = 6371.0088;
  final dLat = _radians(latitude2 - latitude1);
  final dLon = _radians(longitude2 - longitude1);
  final lat1 = _radians(latitude1);
  final lat2 = _radians(latitude2);

  final a =
      pow(sin(dLat / 2), 2) + cos(lat1) * cos(lat2) * pow(sin(dLon / 2), 2);
  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return earthRadiusKm * c;
}

double _radians(double degrees) => degrees * pi / 180;
