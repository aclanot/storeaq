import 'deal.dart';
import 'retailer.dart';

class SavedDeal {
  const SavedDeal({
    required this.retailerId,
    required this.storeNumber,
    required this.savedAt,
    required this.deal,
  });

  final String retailerId;
  final String storeNumber;
  final DateTime savedAt;
  final Deal deal;

  Retailer get retailer => Retailer.byId(retailerId);

  String get key => '$retailerId:${deal.id}';

  factory SavedDeal.fromJson(Map<String, dynamic> json) {
    return SavedDeal(
      retailerId: json['retailerId']?.toString() ?? Retailer.supported.first.id,
      storeNumber: json['storeNumber']?.toString() ?? '',
      savedAt: DateTime.tryParse(json['savedAt']?.toString() ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      deal: Deal.fromStoredJson(Map<String, dynamic>.from(json['deal'] as Map)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'retailerId': retailerId,
      'storeNumber': storeNumber,
      'savedAt': savedAt.toIso8601String(),
      'deal': deal.toJson(),
    };
  }
}
