import 'package:flutter_test/flutter_test.dart';
import 'package:souq_store/models/product.dart';

void main() {
  test('fromJson reads numbers that arrive as int or double', () {
    final whole = Product.fromJson({'id': 7, 'title': 'x', 'price': 50});
    final fractional = Product.fromJson({
      'id': 8,
      'title': 'y',
      'price': 50.25,
    });

    expect(whole.price, 50.0);
    expect(fractional.price, 50.25);
  });

  test('missing optional fields fall back instead of throwing', () {
    final product = Product.fromJson({'id': 9, 'title': 'z', 'price': 1});

    expect(product.imageUrl, '');
    expect(product.category, '');
  });

  test('a round trip through json keeps the product', () {
    const original = Product(
      id: 3,
      title: 'ساعة',
      price: 250,
      imageUrl: 'w.png',
      category: 'watches',
    );

    final restored = Product.fromJson(original.toJson());

    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.price, original.price);
    expect(restored.imageUrl, original.imageUrl);
  });
}
