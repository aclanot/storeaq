import 'dart:convert';

import '../models/deal.dart';
import '../models/retailer.dart';
import '../services/cache_service.dart';
import '../services/clearance_api_service.dart';
import '../utils/store_id.dart';

class DealRepository {
  DealRepository({
    required ClearanceApiService api,
    required CacheService cache,
  })  : _api = api,
        _cache = cache;

  static const _cacheTtl = Duration(minutes: 5);

  final ClearanceApiService _api;
  final CacheService _cache;

  Future<List<Deal>> getDeals({
    required Retailer retailer,
    required String storeNumber,
    bool forceRefresh = false,
  }) async {
    final storeId = clearanceStoreId(retailer, storeNumber);
    final key = '${CacheService.cachePrefix}deals:${retailer.id}:$storeId';
    var body = forceRefresh ? null : await _cache.getString(key, _cacheTtl);
    if (body == null) {
      body = await _api.fetchDeals(retailer: retailer, storeId: storeId);
      await _cache.setString(key, body);
    }
    return parseDealsJson(body);
  }

  static List<Deal> parseDealsJson(String body) {
    final decoded = jsonDecode(body);
    final list = _extractList(decoded);
    return list
        .whereType<Map>()
        .map((item) => Deal.fromJson(Map<String, dynamic>.from(item)))
        .where((deal) => deal.title.isNotEmpty)
        .toList();
  }

  static List<dynamic> _extractList(Object? decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map) {
      for (final key in ['deals', 'items', 'products', 'data', 'results']) {
        final value = decoded[key];
        if (value is List) return value;
      }
    }
    return const [];
  }
}
