import '../models/retailer.dart';

String clearanceStoreId(Retailer retailer, String storeNumber) {
  final trimmed = storeNumber.trim();
  if (!retailer.padStoreId) return trimmed;
  return trimmed.padLeft(4, '0');
}
