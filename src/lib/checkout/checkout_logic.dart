import '../data/cart.dart';
import '../data/product_store.dart';

const policyText =
    'Submitted orders cannot be cancelled or modified through the app.';

double cartTotal(Cart cart, ProductStore store) => cart.items.entries.fold(
  0,
  (sum, e) => sum + (store.byId(e.key)?.price ?? 0) * e.value,
);

/// Names of products in the cart that can no longer be ordered (BR-03).
List<String> unavailableItems(Cart cart, ProductStore store) => [
  for (final id in cart.items.keys)
    if (!(store.byId(id)?.isAvailable ?? false))
      store.byId(id)?.name ?? 'A removed product',
];

String? validateName(String? value) =>
    (value ?? '').trim().isEmpty ? 'Enter your name' : null;

String? validatePhone(String? value) {
  final digits = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
  return RegExp(r'^(\+?60|0)\d{8,10}$').hasMatch(digits)
      ? null
      : 'Enter a valid phone number';
}

/// TEMPORARY: returns a fake reference and saves nothing.
/// Replace with an availability re-check and a Firestore write.
Future<String> placeOrder() async =>
    'JH-TEST-${DateTime.now().millisecondsSinceEpoch % 100000}';
