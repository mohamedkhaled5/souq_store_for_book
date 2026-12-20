import 'package:flutter_test/flutter_test.dart';
import 'package:souq_store/models/product.dart';
import 'package:souq_store/state/cart_store.dart';

const bag = Product(id: 1, title: 'حقيبة', price: 100);
const shirt = Product(id: 2, title: 'قميص', price: 40);

void main() {
  late CartStore cart;

  setUp(() => cart = CartStore());

  test('starts empty with a zero total', () {
    expect(cart.isEmpty, isTrue);
    expect(cart.totalPrice, 0);
    expect(cart.totalQuantity, 0);
  });

  test('adding the same product twice raises its quantity, not the lines', () {
    cart.add(bag);
    cart.add(bag);

    expect(cart.lineCount, 1);
    expect(cart.totalQuantity, 2);
    expect(cart.totalPrice, 200);
  });

  test('two products make two lines and add their prices', () {
    cart.add(bag);
    cart.add(shirt, quantity: 2);

    expect(cart.lineCount, 2);
    expect(cart.totalPrice, 180);
  });

  test('removeOne lowers the quantity and drops the line at one', () {
    cart.add(bag, quantity: 2);

    cart.removeOne(bag.id);
    expect(cart.totalQuantity, 1);

    cart.removeOne(bag.id);
    expect(cart.isEmpty, isTrue);
  });

  test('removing a product that is not there changes nothing', () {
    cart.add(bag);
    cart.removeOne(999);

    expect(cart.totalQuantity, 1);
  });

  test('clear empties the cart and notifies once', () {
    cart.add(bag);
    var notifications = 0;
    cart.addListener(() => notifications++);

    cart.clear();
    cart.clear();

    expect(cart.isEmpty, isTrue);
    expect(notifications, 1);
  });
}
