import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// Shared with the checkout screens: product id to quantity.
class Cart extends ChangeNotifier {
  final Map<String, int> _items = {};

  Map<String, int> get items => Map.unmodifiable(_items);

  int get count => _items.values.fold(0, (sum, q) => sum + q);

  /// Returns false if the product is sold out.
  bool add(Product product) {
    if (!product.isAvailable) return false;
    _items.update(product.id, (q) => q + 1, ifAbsent: () => 1);
    notifyListeners();
    return true;
  }

  /// Lowers the quantity by one and removes the line at zero.
  void decrease(String productId) {
    final quantity = _items[productId] ?? 0;
    if (quantity <= 1) {
      _items.remove(productId);
    } else {
      _items[productId] = quantity - 1;
    }
    notifyListeners();
  }

  void remove(String productId) {
    _items.remove(productId);
    notifyListeners();
  }
}
