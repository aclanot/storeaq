import '../models/retailer.dart';
import '../utils/url_utils.dart';

class Deal {
  const Deal({
    required this.id,
    required this.title,
    required this.category,
    required this.currentPrice,
    required this.originalPrice,
    required this.percentOff,
    required this.stock,
    required this.url,
    required this.image,
    required this.aisle,
    required this.sizes,
  });

  final String id;
  final String title;
  final String category;
  final double? currentPrice;
  final double? originalPrice;
  final double? percentOff;
  final int? stock;
  final String url;
  final String image;
  final String aisle;
  final List<String> sizes;

  factory Deal.fromJson(Map<String, dynamic> json) {
    final title = _string(json['title'] ?? json['name'] ?? json['productName']);
    final url = _string(json['url'] ?? json['productUrl'] ?? json['link']);
    final id = _string(json['id'] ?? json['sku'] ?? json['productId']);
    return Deal(
      id: id.isEmpty ? '$title|$url' : id,
      title: title,
      category: _string(json['category'] ?? json['department']),
      currentPrice: _money(json['currentPrice'] ?? json['price']),
      originalPrice: _money(json['originalPrice'] ?? json['regularPrice']),
      percentOff: _double(
        json['pct'] ?? json['percentOff'] ?? json['discount'],
      ),
      stock: _int(json['stock'] ?? json['quantity']),
      url: url,
      image: _string(json['image'] ?? json['imageUrl'] ?? json['img']),
      aisle: _string(json['aisle'] ?? json['location']),
      sizes: _sizes(json['sizes'] ?? json['size']),
    );
  }

  factory Deal.fromStoredJson(Map<String, dynamic> json) {
    return Deal.fromJson(json);
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'category': category,
      'currentPrice': currentPrice,
      'originalPrice': originalPrice,
      'pct': percentOff,
      'stock': stock,
      'url': url,
      'image': image,
      'aisle': aisle,
      'sizes': sizes,
    };
  }

  String? productUrl(Retailer retailer) => absoluteRetailerUrl(url, retailer);

  String? imageUrl(Retailer retailer) => absoluteRetailerUrl(image, retailer);

  double get discountAmount {
    final original = originalPrice;
    final current = currentPrice;
    if (original == null || current == null) return 0;
    return (original - current).clamp(0, double.infinity).toDouble();
  }

  double get discountPercent {
    if (percentOff != null) return percentOff!.clamp(0, 100).toDouble();
    final original = originalPrice;
    if (original == null || original <= 0) return 0;
    return (discountAmount / original * 100).clamp(0, 100).toDouble();
  }
}

String _string(Object? value) => value?.toString().trim() ?? '';

double? _double(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  final clean = value.toString().replaceAll('%', '').trim();
  return double.tryParse(clean);
}

double? _money(Object? value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  final clean = value.toString().replaceAll(RegExp(r'[^0-9.\-]'), '');
  return double.tryParse(clean);
}

int? _int(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString().replaceAll(RegExp(r'[^0-9\-]'), ''));
}

List<String> _sizes(Object? value) {
  if (value == null) return const [];
  if (value is List) {
    return value
        .map((item) => item.toString().trim())
        .where(_notEmpty)
        .toList();
  }
  return value
      .toString()
      .split(',')
      .map((item) => item.trim())
      .where(_notEmpty)
      .toList();
}

bool _notEmpty(String value) => value.isNotEmpty;
