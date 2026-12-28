import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../models/product.dart';
import 'style.dart';

class ProductImage extends StatelessWidget {
  final Product product;
  final double? width;
  final double? height;

  const ProductImage({
    super.key,
    required this.product,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: pink,
      child: const Icon(Icons.cake_outlined, color: rose),
    );
    final ImageProvider? source = product.imageBytes != null
        ? MemoryImage(product.imageBytes!)
        : product.imageAsset != null
        ? AssetImage(product.imageAsset!)
        : product.imageUrl != null
        ? NetworkImage(product.imageUrl!)
        : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: source == null
          ? placeholder
          : Image(
              image: source,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => placeholder,
            ),
    );
  }
}

/// Two product cards per row, as in the design.
class ProductGrid extends StatelessWidget {
  final List<Product> products;
  final Cart cart;

  const ProductGrid({super.key, required this.products, required this.cart});

  Widget _card(BuildContext context, Product product) {
    final available = product.isAvailable && (product.stock ?? 1) > 0;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1.42,
            child: ProductImage(product: product, width: double.infinity),
          ),
          const SizedBox(height: 8),
          Text(
            product.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'RM${product.price.toStringAsFixed(2)}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: available ? 'Add to cart' : 'Sold out',
                color: darkText,
                icon: Icon(
                  available
                      ? Icons.add_circle_outline
                      : Icons.remove_circle_outline,
                ),
                onPressed: available
                    ? () {
                        cart.add(product);
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              content: Text('${product.name} added to cart'),
                            ),
                          );
                      }
                    : null,
              ),
            ],
          ),
          Text(
            !available
                ? 'Sold out today'
                : product.stock != null && product.stock! <= 5
                ? 'Only ${product.stock} left today'
                : 'Available today',
            style: TextStyle(
              fontSize: 10,
              color: available ? greenText : muted,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < products.length; i += 2)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _card(context, products[i])),
              const SizedBox(width: 10),
              Expanded(
                child: i + 1 < products.length
                    ? _card(context, products[i + 1])
                    : const SizedBox(),
              ),
            ],
          ),
        ),
    ],
  );
}
