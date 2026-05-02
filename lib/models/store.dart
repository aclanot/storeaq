class Store {
  const Store({
    required this.storeNumber,
    required this.name,
    required this.city,
    required this.province,
    required this.postalCode,
    required this.address1,
    required this.address2,
    required this.latitude,
    required this.longitude,
    required this.telephone,
  });

  final String storeNumber;
  final String name;
  final String city;
  final String province;
  final String postalCode;
  final String address1;
  final String address2;
  final double? latitude;
  final double? longitude;
  final String telephone;

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      storeNumber: _string(json['storeNumber'] ?? json['id']),
      name: _string(json['storeName'] ?? json['name']),
      city: _string(json['storeCityName'] ?? json['city']),
      province: _string(json['storeProvince'] ?? json['province']),
      postalCode: _string(json['storePostalCode'] ?? json['postalCode']),
      address1: _string(json['storeAddress1'] ?? json['address1']),
      address2: _string(json['storeAddress2'] ?? json['address2']),
      latitude: _double(json['storeLatitude'] ?? json['latitude']),
      longitude: _double(json['storeLongitude'] ?? json['longitude']),
      telephone: _string(json['storeTelephone'] ?? json['telephone']),
    );
  }

  String get title => name.isEmpty ? 'Store $storeNumber' : name;

  String get locationLabel {
    final parts = [city, province].where((value) => value.isNotEmpty);
    return parts.join(', ');
  }

  String get address {
    final parts = [
      address1,
      address2,
      city,
      province,
      postalCode,
    ].where((value) => value.isNotEmpty);
    return parts.join(', ');
  }

  bool matches(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return [
      title,
      city,
      province,
      postalCode,
      address1,
      address2,
      storeNumber,
    ].any((value) => value.toLowerCase().contains(normalized));
  }
}

String _string(Object? value) => value?.toString().trim() ?? '';

double? _double(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString().trim());
}
