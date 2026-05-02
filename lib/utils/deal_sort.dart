import '../models/deal.dart';

enum DealSort {
  discountPercentDesc('Discount percent'),
  discountAmountDesc('Discount amount'),
  priceAsc('Price low to high'),
  priceDesc('Price high to low'),
  nameAsc('Product name A-Z');

  const DealSort(this.label);

  final String label;
}

List<Deal> sortDeals(Iterable<Deal> deals, DealSort sort) {
  final sorted = deals.toList();
  switch (sort) {
    case DealSort.discountPercentDesc:
      sorted.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
    case DealSort.discountAmountDesc:
      sorted.sort((a, b) => b.discountAmount.compareTo(a.discountAmount));
    case DealSort.priceAsc:
      sorted.sort((a, b) => _price(a).compareTo(_price(b)));
    case DealSort.priceDesc:
      sorted.sort((a, b) => _price(b).compareTo(_price(a)));
    case DealSort.nameAsc:
      sorted.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
  }
  return sorted;
}

double _price(Deal deal) => deal.currentPrice ?? double.infinity;
