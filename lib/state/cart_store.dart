import 'package:material_ui/material_ui.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

/// The cart is the app's shared state: the list screen adds to it, the cart
/// screen reads it, and both rebuild from one notifier.
class CartStore extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => List.unmodifiable(_items.values);
  int get lineCount => _items.length;
  int get totalQuantity =>
      _items.values.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      _items.values.fold(0.0, (sum, item) => sum + item.lineTotal);
  bool get isEmpty => _items.isEmpty;

  void add(Product product, {int quantity = 1}) {
    final current = _items[product.id];
    _items[product.id] = current == null
        ? CartItem(product: product, quantity: quantity)
        : current.withQuantity(current.quantity + quantity);
    notifyListeners();
  }

  void removeOne(int productId) {
    final current = _items[productId];
    if (current == null) return;
    if (current.quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = current.withQuantity(current.quantity - 1);
    }
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }
}
