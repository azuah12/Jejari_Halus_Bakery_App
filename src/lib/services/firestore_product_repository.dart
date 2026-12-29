import 'package:cloud_firestore/cloud_firestore.dart';

import '../owner/owner_store.dart' as owner;

/// Maximum product image size: 450 KB.
const int maxProductImageBytes = 450 * 1024;

/// Contract for product data operations.
abstract interface class ProductRepository {
  Future<List<owner.Product>> fetchProducts();

  Stream<List<owner.Product>> watchProducts();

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

  /// Retrieves products and their image bytes from Firestore.
  @override
  Future<List<owner.Product>> fetchProducts() async {
    final snapshot = await _products.get();
    return _mapProducts(snapshot);
  }

  /// Listens for product additions, edits and deletions in Firestore.
  @override
  Stream<List<owner.Product>> watchProducts() {
    return _products.snapshots().map(_mapProducts);
  }

  /// Converts Firestore documents into owner products.
  List<owner.Product> _mapProducts(
    QuerySnapshot<Map<String, dynamic>> snapshot,
  ) {
    final products = snapshot.docs.map((document) {
      final data = document.data();

      final name = data['name'];
      final price = data['price'];
      final storedImage = data['imageBytes'];

      if (name is! String || price is! num) {
        throw FormatException(
          'Invalid product data in document ${document.id}.',
        );
      }

      if (storedImage != null && storedImage is! Blob) {
        throw FormatException(
          'Invalid product image in document ${document.id}.',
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
        image: storedImage is Blob ? storedImage.bytes : null,
      );
    }).toList();

    products.sort((a, b) => a.name.compareTo(b.name));

    return products;
  }

  /// Saves a new product or updates an existing product.
  @override
  Future<void> saveProduct(owner.Product product) async {
    await _products.doc(product.id).set(
      _productData(product),
      SetOptions(merge: true),
    );
  }

  /// Deletes a product from Firestore.
  @override
  Future<void> deleteProduct(String productId) async {
    await _products.doc(productId).delete();
  }

  /// Inserts initial products only when the collection is empty.
  @override
  Future<void> seedIfEmpty(
    List<owner.Product> initialProducts,
  ) async {
    final existing = await _products.limit(1).get();

    if (existing.docs.isNotEmpty || initialProducts.isEmpty) {
      return;
    }

    final batch = _firestore.batch();

    for (final product in initialProducts) {
      batch.set(
        _products.doc(product.id),
        _productData(product),
      );
    }

    await batch.commit();
  }

  /// Converts an owner product into Firestore document data.
  Map<String, dynamic> _productData(owner.Product product) {
    final imageBytes = product.image;

    if (imageBytes != null &&
        imageBytes.lengthInBytes > maxProductImageBytes) {
      throw ArgumentError(
        'Product images must be 450 KB or smaller.',
      );
    }

    final data = <String, dynamic>{
      'name': product.name,
      'price': product.price,
      'description': product.description,
      'category': product.category,
      'stock': product.stock,
      'isAvailable': product.isAvailable,
      'imageName': product.imageName,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    // Store actual image bytes as a Firestore Blob.
    if (imageBytes != null) {
      data['imageBytes'] = Blob(imageBytes);
    }

    return data;
  }
}