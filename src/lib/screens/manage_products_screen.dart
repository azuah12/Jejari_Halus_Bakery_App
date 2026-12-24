import 'package:flutter/material.dart';

import '../data/product_store.dart';
import '../models/product.dart';
import '../widgets/product_tile.dart';
import '../widgets/style.dart';
import 'edit_product_screen.dart';

/// UI-16 Manage Products (owner only: open it after owner sign-in)
class ManageProductsScreen extends StatefulWidget {
  final ProductStore store;

  const ManageProductsScreen({super.key, required this.store});

  @override
  State<ManageProductsScreen> createState() => _ManageProductsScreenState();
}

class _ManageProductsScreenState extends State<ManageProductsScreen> {
  String _query = '';
  int _filter = 0;

  ProductStore get store => widget.store;

  void _openForm(BuildContext context, [Product? product]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => EditProductScreen(store: store, product: product),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${product.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) store.delete(product.id);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Manage Products',
      action: PrimaryButton(
        '+ Add Product',
        onPressed: () => _openForm(context),
      ),
      nav: BottomBar(
        selected: 1,
        items: const [
          (Icons.dashboard_outlined, 'Dashboard'),
          (Icons.cake_outlined, 'Products'),
          (Icons.assignment_outlined, 'Orders'),
          (Icons.menu, 'More'),
        ],
        onTap: (i) {
          if (i != 1) comingSoon(context);
        },
      ),
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final all = store.products;
          final available = all.where((p) => p.isAvailable).length;
          final shown = all.where(
            (p) =>
                p.name.toLowerCase().contains(_query.toLowerCase()) &&
                (_filter == 0 || p.isAvailable == (_filter == 1)),
          );
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            children: [
              const Text(
                'Search products',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              TextField(
                decoration: fieldStyle('Search by product name'),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 8),
              Chips(
                labels: [
                  'All (${all.length})',
                  'Available ($available)',
                  'Sold out (${all.length - available})',
                ],
                selected: _filter,
                onSelected: (i) => setState(() => _filter = i),
              ),
              const SizedBox(height: 8),
              if (shown.isEmpty) const Text('No products found'),
              for (final product in shown)
                Card(
                  color: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    side: const BorderSide(color: line),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(8, 6, 0, 6),
                    leading: ProductImage(
                      product: product,
                      width: 52,
                      height: 52,
                    ),
                    title: Text(
                      product.name,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'RM${product.price.toStringAsFixed(2)} · '
                      '${product.isAvailable ? 'Available' : 'Sold out'}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: 'Edit',
                          onPressed: () => _openForm(context, product),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Delete',
                          onPressed: () => _confirmDelete(context, product),
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
