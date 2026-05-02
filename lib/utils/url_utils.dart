import '../models/retailer.dart';

String? absoluteRetailerUrl(String raw, Retailer retailer) {
  final value = raw.trim();
  if (value.isEmpty) return null;
  if (value.startsWith('//')) return 'https:$value';

  final uri = Uri.tryParse(value);
  if (uri != null && uri.hasScheme) return value;

  final base = retailer.baseUrl.endsWith('/')
      ? retailer.baseUrl.substring(0, retailer.baseUrl.length - 1)
      : retailer.baseUrl;
  if (value.startsWith('/')) return '$base$value';
  return '$base/$value';
}
