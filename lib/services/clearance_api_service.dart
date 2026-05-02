import 'dart:async';

import 'package:http/http.dart' as http;

import '../models/retailer.dart';

class ClearanceApiService {
  ClearanceApiService({http.Client? client})
      : _client = client ?? http.Client();

  static const _baseApiUrl = 'https://clearancecheck.ca/api/clearance';

  final http.Client _client;

  Future<String> fetchStoreList(Retailer retailer) {
    return _get(Uri.parse(retailer.storeListUrl));
  }

  Future<String> fetchDeals({
    required Retailer retailer,
    required String storeId,
  }) {
    final uri = Uri.parse(
      _baseApiUrl,
    ).replace(queryParameters: {'retailer': retailer.id, 'store': storeId});
    return _get(uri);
  }

  Future<String> _get(Uri uri) async {
    // TODO: Replace unofficial endpoint usage with an approved API if available.
    final response = await _client.get(
      uri,
      headers: {
        'Accept': 'application/json',
        'User-Agent': 'Clearance Deals Canada/1.0 respectful mobile client',
      },
    ).timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ClearanceApiException(
        'Request failed (${response.statusCode}) for ${uri.host}',
      );
    }
    return response.body;
  }
}

class ClearanceApiException implements Exception {
  ClearanceApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
