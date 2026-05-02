import 'package:clearance_deals_canada/utils/distance.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('calculates Haversine distance between Toronto and Montreal', () {
    final distance = haversineDistanceKm(43.6532, -79.3832, 45.5017, -73.5673);

    expect(distance, closeTo(503, 5));
  });

  test('same point is zero distance', () {
    expect(haversineDistanceKm(51.0447, -114.0719, 51.0447, -114.0719), 0);
  });
}
