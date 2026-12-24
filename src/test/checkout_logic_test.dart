import 'package:flutter_test/flutter_test.dart';
import 'package:src/checkout/checkout_logic.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';

void main() {
  test('total uses catalogue price and quantity', () {
    final store = ProductStore.sample();
    final cart = Cart()
      ..add(store.byId('3')!)
      ..add(store.byId('3')!);
    expect(cartTotal(cart, store), 48);
    cart.decrease('3');
    expect(cartTotal(cart, store), 24);
  });

  test('a product that sells out is reported', () {
    final store = ProductStore.sample();
    final cart = Cart()..add(store.byId('1')!);
    store.save(store.byId('1')!.copyWith(isAvailable: false));
    expect(unavailableItems(cart, store), ['Strawberry Cloud Cake']);
  });

  test('name and phone are validated', () {
    expect(validateName('  '), isNotNull);
    expect(validatePhone(''), isNotNull);
    expect(validatePhone('012-345 6789'), isNull);
  });
}
