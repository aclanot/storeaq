import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/deal.dart';
import '../models/retailer.dart';
import '../models/saved_deal.dart';

class FavoritesRepository {
  FavoritesRepository(this._preferences);

  static const _key = 'favorites:v1';

  final SharedPreferences _preferences;

  Future<List<SavedDeal>> list() async {
    final encoded = _preferences.getStringList(_key) ?? const [];
    final favorites = <SavedDeal>[];
    for (final item in encoded) {
      try {
        favorites.add(
          SavedDeal.fromJson(
            Map<String, dynamic>.from(jsonDecode(item) as Map),
          ),
        );
      } catch (_) {
        continue;
      }
    }
    favorites.sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return favorites;
  }

  Future<Set<String>> keys() async {
    final favorites = await list();
    return favorites.map((favorite) => favorite.key).toSet();
  }

  Future<bool> isFavorite(Retailer retailer, Deal deal) async {
    final savedKeys = await keys();
    return savedKeys.contains(_favoriteKey(retailer, deal));
  }

  Future<void> toggle({
    required Retailer retailer,
    required String storeNumber,
    required Deal deal,
  }) async {
    if (await isFavorite(retailer, deal)) {
      await remove(retailer: retailer, deal: deal);
    } else {
      await add(retailer: retailer, storeNumber: storeNumber, deal: deal);
    }
  }

  Future<void> add({
    required Retailer retailer,
    required String storeNumber,
    required Deal deal,
  }) async {
    final favorites = await list();
    final key = _favoriteKey(retailer, deal);
    final withoutExisting =
        favorites.where((favorite) => favorite.key != key).toList();
    withoutExisting.insert(
      0,
      SavedDeal(
        retailerId: retailer.id,
        storeNumber: storeNumber,
        savedAt: DateTime.now(),
        deal: deal,
      ),
    );
    await _save(withoutExisting);
  }

  Future<void> remove({required Retailer retailer, required Deal deal}) async {
    final favorites = await list();
    await _save(
      favorites
          .where((favorite) => favorite.key != _favoriteKey(retailer, deal))
          .toList(),
    );
  }

  Future<void> _save(List<SavedDeal> favorites) async {
    await _preferences.setStringList(
      _key,
      favorites.map((favorite) => jsonEncode(favorite.toJson())).toList(),
    );
  }

  String _favoriteKey(Retailer retailer, Deal deal) =>
      '${retailer.id}:${deal.id}';
}
