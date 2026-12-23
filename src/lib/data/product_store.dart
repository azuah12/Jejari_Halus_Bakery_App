import 'package:flutter/foundation.dart';

import '../models/product.dart';

/// Temporary in-memory catalogue. Replace with Cloud Firestore later.
class ProductStore extends ChangeNotifier {
  ProductStore([List<Product>? initial]) : _products = [...?initial];

  factory ProductStore.sample() => ProductStore(const [
    Product(
      id: '1',
      name: 'Strawberry Cloud Cake',
      price: 68,
      category: 'Cakes',
      description: 'Vanilla chiffon, berries & whipped cream.',
      imageAsset: 'assets/images/strawberry.png',
    ),
    Product(
      id: '2',
      name: 'Chocolate Fudge Cake',
      price: 75,
      category: 'Cakes',
      description: 'Rich chocolate cake with fudge.',
      imageAsset: 'assets/images/chocolate.png',
    ),
    Product(
      id: '3',
      name: 'Vanilla Cupcake Box (6)',
      price: 24,
      category: 'Cupcakes',
      description: 'Six vanilla cupcakes.',
      imageAsset: 'assets/images/cupcakes.png',
    ),
    Product(
      id: '4',
      name: 'Macaron Box (6)',
      price: 30,
      category: 'Macarons',
      description: 'Six assorted macarons.',
      imageAsset: 'assets/images/macarons.png',
      isAvailable: false,
    ),
  ]);

  final List<Product> _products;

  List<Product> get products => List.unmodifiable(_products);

  Product? byId(String id) {
    for (final product in _products) {
      if (product.id == id) return product;
    }
    return null;
  }

  /// Adds a new product, or replaces the one with the same id.
  void save(Product product) {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index < 0) {
      _products.add(product);
    } else {
      _products[index] = product;
    }
    notifyListeners();
  }

  void delete(String id) {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
  }
}
