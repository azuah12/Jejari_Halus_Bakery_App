import 'package:flutter_test/flutter_test.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';
import 'package:src/models/product.dart';
import 'package:src/screens/preorder_date_screen.dart';

void main() {
  test('sold-out products cannot be added to the cart', () {
    final cart = Cart();
    const soldOut = Product(id: '1', name: 'A', price: 5, isAvailable: false);

    expect(cart.add(soldOut), isFalse);
    expect(cart.count, 0);
  });

  test('saving an existing id edits the product', () {
    final store = ProductStore();
    store.save(const Product(id: '1', name: 'A', price: 4));
    store.save(const Product(id: '1', name: 'A', price: 5));

    expect(store.products.single.price, 5);
    store.delete('1');
    expect(store.products, isEmpty);
  });

  test('preorder needs at least 2 days notice', () {
    final today = DateTime(2026, 11, 14, 23, 30);

    expect(isValidPreorderDate(DateTime(2026, 11, 15), today), isFalse);
    expect(isValidPreorderDate(DateTime(2026, 11, 16), today), isTrue);
  });
}
