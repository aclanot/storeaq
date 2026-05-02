import 'dart:convert';

import '../models/retailer.dart';
import '../models/store.dart';
import '../services/cache_service.dart';
import '../services/clearance_api_service.dart';

class StoreRepository {
  StoreRepository({
    required ClearanceApiService api,
    required CacheService cache,
  })  : _api = api,
        _cache = cache;

  static const _cacheTtl = Duration(hours: 24);

  final ClearanceApiService _api;
  final CacheService _cache;

  Future<List<Store>> getStores(
    Retailer retailer, {
    bool forceRefresh = false,
  }) async {
    final key = '${CacheService.cachePrefix}stores:${retailer.id}';
    var body = forceRefresh ? null : await _cache.getString(key, _cacheTtl);
    if (body == null) {
      body = await _api.fetchStoreList(retailer);
      await _cache.setString(key, body);
    }
    return parseStoresJson(body);
  }

  static List<Store> parseStoresJson(String body) {
    final decoded = jsonDecode(body);
    final list = _extractList(decoded);
    return list
        .whereType<Map>()
        .map((item) => Store.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  static List<dynamic> _extractList(Object? decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map) {
      for (final key in ['stores', 'data', 'results']) {
        final value = decoded[key];
        if (value is List) return value;
      }
    }
    return const [];
  }
}
