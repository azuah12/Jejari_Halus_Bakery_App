import 'dart:typed_data';

class Product {
  final String id;
  final String name;
  final double price;
  final bool isAvailable;

  /// Null means inventory is not tracked for this sample product.
  final int? stock;
  final String category;
  final String description;
  final String? imageAsset;
  final String? imageUrl;
  // Picked photo, kept in memory until Firebase Storage is set up.
  final Uint8List? imageBytes;

  const Product({
    required this.id,
    required this.name,
    required this.price,
    this.isAvailable = true,
    this.stock,
    this.category = 'Cakes',
    this.description = '',
    this.imageAsset,
    this.imageUrl,
    this.imageBytes,
  });

  Product copyWith({bool? isAvailable, int? stock}) => Product(
    id: id,
    name: name,
    price: price,
    isAvailable: isAvailable ?? this.isAvailable,
    stock: stock ?? this.stock,
    category: category,
    description: description,
    imageAsset: imageAsset,
    imageUrl: imageUrl,
    imageBytes: imageBytes,
  );
}
