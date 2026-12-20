/// A product as the store API returns it.
class Product {
  const Product({
    required this.id,
    required this.title,
    required this.price,
    this.imageUrl = '',
    this.category = '',
  });

  final int id;
  final String title;
  final double price;
  final String imageUrl;
  final String category;

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      imageUrl: (json['image'] as String?) ?? '',
      category: (json['category'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'price': price,
    'image': imageUrl,
    'category': category,
  };

  @override
  String toString() => 'Product($id, $title, $price)';
}
