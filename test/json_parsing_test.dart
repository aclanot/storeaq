import 'package:clearance_deals_canada/models/deal.dart';
import 'package:clearance_deals_canada/models/store.dart';
import 'package:clearance_deals_canada/repositories/deal_repository.dart';
import 'package:clearance_deals_canada/repositories/store_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses store JSON with missing fields safely', () {
    final store = Store.fromJson({
      'storeNumber': 2,
      'storeName': 'Downtown',
      'storeCityName': 'Toronto',
      'storeLatitude': '43.65',
      'storeLongitude': '-79.38',
    });

    expect(store.storeNumber, '2');
    expect(store.city, 'Toronto');
    expect(store.latitude, 43.65);
    expect(store.address, 'Toronto');
  });

  test('parses deal JSON with money strings and sizes', () {
    final deal = Deal.fromJson({
      'id': 'sku-1',
      'title': 'Clearance Item',
      'category': 'Tools',
      'currentPrice': r'$9.99',
      'originalPrice': r'$19.99',
      'pct': '50%',
      'stock': '4',
      'sizes': 'S, M, L',
    });

    expect(deal.currentPrice, 9.99);
    expect(deal.originalPrice, 19.99);
    expect(deal.discountPercent, 50);
    expect(deal.stock, 4);
    expect(deal.sizes, ['S', 'M', 'L']);
  });

  test('extracts list responses from API wrapper objects', () {
    final stores = StoreRepository.parseStoresJson('''
      {"stores":[{"storeNumber":"272","storeName":"West"}]}
    ''');
    final deals = DealRepository.parseDealsJson('''
      {"deals":[{"id":"1","title":"Thing","currentPrice":2}]}
    ''');

    expect(stores.single.storeNumber, '272');
    expect(deals.single.title, 'Thing');
  });
}
