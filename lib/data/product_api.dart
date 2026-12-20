import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

/// Raised when the store API answers with a status the app cannot use.
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() =>
      'ApiException($message${statusCode == null ? '' : ', $statusCode'})';
}

/// Reads products from a JSON endpoint. The http client is injected so tests
/// can answer without a network, which is the whole point of chapter 21.
class ProductApi {
  ProductApi({required this.client, required this.baseUrl});

  final http.Client client;
  final String baseUrl;

  Future<List<Product>> fetchProducts() async {
    final uri = Uri.parse('$baseUrl/products');
    final response = await client.get(uri);

    if (response.statusCode != 200) {
      throw ApiException(
        'the store answered with an error',
        statusCode: response.statusCode,
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw ApiException('expected a list of products');
    }

    return decoded
        .cast<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList(growable: false);
  }
}
