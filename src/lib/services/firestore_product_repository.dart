import 'package:cloud_firestore/cloud_firestore.dart';

import '../owner/owner_store.dart' as owner;

/// Contract for product data operations.
abstract interface class ProductRepository {
  Future<List<owner.Product>> fetchProducts();

  Future<void> saveProduct(owner.Product product);

  Future<void> deleteProduct(String productId);

  Future<void> seedIfEmpty(List<owner.Product> initialProducts);
}

/// Cloud Firestore implementation of ProductRepository.
class FirestoreProductRepository implements ProductRepository {
  FirestoreProductRepository({
    FirebaseFirestore? firestore,
  }) : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _products =>
      _firestore.collection('products');

  /// Retrieves all products from Firestore.
  @override
  Future<List<owner.Product>> fetchProducts() async {
    final snapshot = await _products.get();

    final products = snapshot.docs.map((document) {
      final data = document.data();

      final name = data['name'];
      final price = data['price'];

      if (name is! String || price is! num) {
        throw FormatException(
          'Invalid product data in document ${document.id}.',
        );
      }

      return owner.Product(
        name,
        price.toDouble(),
        id: document.id,
        description: data['description'] as String? ?? '',
        category: data['category'] as String? ?? 'Cakes',
        stock: (data['stock'] as num?)?.toInt() ?? 0,
        isAvailable: data['isAvailable'] as bool? ?? true,
        imageName: data['imageName'] as String?,
      );
    }).toList();

    products.sort((a, b) => a.name.compareTo(b.name));

    return products;
  }

  /// Saves a new product or updates an existing product.
  @override
  Future<void> saveProduct(owner.Product product) async {
    await _products.doc(product.id).set(
      {
        'name': product.name,
        'price': product.price,
        'description': product.description,
        'category': product.category,
        'stock': product.stock,
        'isAvailable': product.isAvailable,
        'imageName': product.imageName,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Deletes a product from Firestore.
  @override
  Future<void> deleteProduct(String productId) async {
    await _products.doc(productId).delete();
  }

  /// Inserts initial products only when the collection is empty.
  ///
  /// Call this after successful owner authentication.
  @override
  Future<void> seedIfEmpty(List<owner.Product> initialProducts) async {
    final existing = await _products.limit(1).get();

    if (existing.docs.isNotEmpty || initialProducts.isEmpty) {
      return;
    }

    final batch = _firestore.batch();

    for (final product in initialProducts) {
      batch.set(
        _products.doc(product.id),
        {
          'name': product.name,
          'price': product.price,
          'description': product.description,
          'category': product.category,
          'stock': product.stock,
          'isAvailable': product.isAvailable,
          'imageName': product.imageName,
          'updatedAt': FieldValue.serverTimestamp(),
        },
      );
    }

    await batch.commit();
  }
}