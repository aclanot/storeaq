import 'package:clearance_deals_canada/models/deal.dart';
import 'package:clearance_deals_canada/utils/deal_sort.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final deals = [
    const Deal(
      id: 'a',
      title: 'Widget',
      category: 'Tools',
      currentPrice: 20,
      originalPrice: 40,
      percentOff: null,
      stock: 1,
      url: '',
      image: '',
      aisle: '',
      sizes: [],
    ),
    const Deal(
      id: 'b',
      title: 'Adapter',
      category: 'Tech',
      currentPrice: 5,
      originalPrice: 50,
      percentOff: null,
      stock: 2,
      url: '',
      image: '',
      aisle: '',
      sizes: [],
    ),
    const Deal(
      id: 'c',
      title: 'Cable',
      category: 'Tech',
      currentPrice: 80,
      originalPrice: 100,
      percentOff: null,
      stock: 3,
      url: '',
      image: '',
      aisle: '',
      sizes: [],
    ),
  ];

  test('sorts by discount percent high to low', () {
    final sorted = sortDeals(deals, DealSort.discountPercentDesc);
    expect(sorted.map((deal) => deal.id), ['b', 'a', 'c']);
  });

  test('sorts by price low to high', () {
    final sorted = sortDeals(deals, DealSort.priceAsc);
    expect(sorted.map((deal) => deal.id), ['b', 'a', 'c']);
  });

  test('sorts by product name A-Z', () {
    final sorted = sortDeals(deals, DealSort.nameAsc);
    expect(sorted.map((deal) => deal.id), ['b', 'c', 'a']);
  });
}
