import 'dart:typed_data';

class Product {
  final String id;
  final String name;
  final double price;
  final bool isAvailable;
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
    this.category = 'Cakes',
    this.description = '',
    this.imageAsset,
    this.imageUrl,
    this.imageBytes,
  });

  Product copyWith({bool? isAvailable}) => Product(
    id: id,
    name: name,
    price: price,
    isAvailable: isAvailable ?? this.isAvailable,
    category: category,
    description: description,
    imageAsset: imageAsset,
    imageUrl: imageUrl,
    imageBytes: imageBytes,
  );
}
