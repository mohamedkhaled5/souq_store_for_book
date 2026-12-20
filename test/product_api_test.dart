import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:souq_store/data/product_api.dart';

ProductApi apiReturning(String body, {int status = 200}) {
  final client = MockClient((request) async {
    expect(request.url.toString(), 'https://shop.example/api/products');
    return http.Response(
      body,
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  return ProductApi(client: client, baseUrl: 'https://shop.example/api');
}

void main() {
  test('reads a list of products', () async {
    final body = jsonEncode([
      {'id': 1, 'title': 'حقيبة', 'price': 120.5, 'category': 'bags'},
      {'id': 2, 'title': 'قميص', 'price': 80, 'image': 'a.png'},
    ]);

    final products = await apiReturning(body).fetchProducts();

    expect(products, hasLength(2));
    expect(products.first.title, 'حقيبة');
    expect(products.first.price, 120.5);
    expect(products.last.imageUrl, 'a.png');
  });

  test('a server error becomes an ApiException with its status', () async {
    final api = apiReturning('{"error":"down"}', status: 503);

    expect(
      () => api.fetchProducts(),
      throwsA(
        isA<ApiException>().having((e) => e.statusCode, 'statusCode', 503),
      ),
    );
  });

  test('a body that is not a list becomes an ApiException', () async {
    final api = apiReturning('{"products":[]}');

    expect(() => api.fetchProducts(), throwsA(isA<ApiException>()));
  });

  test('a broken json body throws instead of returning half a list', () async {
    final api = apiReturning('not json at all');

    expect(() => api.fetchProducts(), throwsA(anything));
  });
}
