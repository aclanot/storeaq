String moneyLabel(double? value) {
  if (value == null) return 'Price unavailable';
  return '\$${value.toStringAsFixed(2)}';
}

String distanceLabel(double? distanceKm) {
  if (distanceKm == null) return 'Distance unavailable';
  if (distanceKm < 1) return '${(distanceKm * 1000).round()} m';
  return '${distanceKm.toStringAsFixed(1)} km';
}
