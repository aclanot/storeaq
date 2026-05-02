import 'package:shared_preferences/shared_preferences.dart';

import 'repositories/deal_repository.dart';
import 'repositories/favorites_repository.dart';
import 'repositories/settings_repository.dart';
import 'repositories/store_repository.dart';
import 'services/cache_service.dart';
import 'services/clearance_api_service.dart';
import 'services/location_service.dart';

class AppDependencies {
  AppDependencies({
    required this.cache,
    required this.stores,
    required this.deals,
    required this.favorites,
    required this.settings,
    required this.location,
  });

  final CacheService cache;
  final StoreRepository stores;
  final DealRepository deals;
  final FavoritesRepository favorites;
  final SettingsRepository settings;
  final LocationService location;

  factory AppDependencies.fromPreferences(SharedPreferences preferences) {
    final cache = CacheService(preferences);
    final api = ClearanceApiService();
    return AppDependencies(
      cache: cache,
      stores: StoreRepository(api: api, cache: cache),
      deals: DealRepository(api: api, cache: cache),
      favorites: FavoritesRepository(preferences),
      settings: SettingsRepository(preferences),
      location: LocationService(),
    );
  }
}
