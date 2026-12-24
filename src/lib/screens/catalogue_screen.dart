import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/product_store.dart';
import '../widgets/product_tile.dart';
import '../widgets/style.dart';

const _filters = ['All treats', ...categories];

void _openCatalogue(
  BuildContext context,
  ProductStore store,
  Cart cart, [
  int filter = 0,
]) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) =>
          CatalogueScreen(store: store, cart: cart, initialFilter: filter),
    ),
  );
}

Widget _customerBar(
  BuildContext context,
  int selected,
  Cart cart,
  ValueChanged<int> onOpen,
) => ListenableBuilder(
  listenable: cart,
  builder: (context, _) => BottomBar(
    selected: selected,
    items: [
      (Icons.home_outlined, 'Home'),
      (Icons.cake_outlined, 'Catalogue'),
      (
        Icons.shopping_bag_outlined,
        cart.count == 0 ? 'My Cart' : 'My Cart (${cart.count})',
      ),
      (Icons.notifications_none, 'Notifications'),
    ],
    onTap: (i) {
      if (i == selected) return;
      i < 2 ? onOpen(i) : comingSoon(context);
    },
  ),
);

/// UI-01 Customer Home
class HomeScreen extends StatelessWidget {
  final ProductStore store;
  final Cart cart;

  const HomeScreen({super.key, required this.store, required this.cart});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Sweeten Your Day',
      showHelp: true,
      leading: const Icon(Icons.cake_outlined),
      nav: _customerBar(
        context,
        0,
        cart,
        (_) => _openCatalogue(context, store, cart),
      ),
      child: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final available = store.products.where((p) => p.isAvailable).toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              Row(
                children: [
                  Expanded(child: Text('jejari halus', style: heading(26))),
                  const Text('Hello, lovely!', style: TextStyle(fontSize: 12)),
                ],
              ),
              const Text(
                'BAKERY • MIRI, SARAWAK',
                style: TextStyle(fontSize: 9),
              ),
              const SizedBox(height: 10),
              TextField(
                readOnly: true,
                onTap: () => _openCatalogue(context, store, cart),
                decoration: fieldStyle(
                  'Find a little happiness...',
                  icon: Icons.search,
                ),
              ),
              const SizedBox(height: 10),
              if (available.isEmpty)
                const Text('No products available today')
              else
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: pink,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'MADE WITH LOVE',
                              style: TextStyle(fontSize: 9),
                            ),
                            const SizedBox(height: 8),
                            Text('A Little Treat for You', style: heading(22)),
                            const SizedBox(height: 8),
                            Text(
                              available.first.name,
                              style: const TextStyle(fontSize: 11),
                            ),
                            Text(
                              'RM${available.first.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ProductImage(
                        product: available.first,
                        width: 150,
                        height: 143,
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Chips(
                labels: _filters,
                selected: 0,
                onSelected: (i) => _openCatalogue(context, store, cart, i),
              ),
              Row(
                children: [
                  Expanded(child: Text('Our Best Sellers', style: heading(20))),
                  TextButton(
                    onPressed: () => _openCatalogue(context, store, cart),
                    child: const Text('See all'),
                  ),
                ],
              ),
              ProductGrid(products: available.take(2).toList(), cart: cart),
              Material(
                color: const Color(0xFFEAF5ED),
                borderRadius: BorderRadius.circular(14),
                child: ListTile(
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: const Text('Something Special?'),
                  subtitle: const Text(
                    'Find Your Perfect Cake with our AI concept',
                  ),
                  onTap: () => comingSoon(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// UI-02 Product Catalogue
class CatalogueScreen extends StatefulWidget {
  final ProductStore store;
  final Cart cart;
  final int initialFilter;

  const CatalogueScreen({
    super.key,
    required this.store,
    required this.cart,
    this.initialFilter = 0,
  });

  @override
  State<CatalogueScreen> createState() => _CatalogueScreenState();
}

class _CatalogueScreenState extends State<CatalogueScreen> {
  String _query = '';
  late int _filter = widget.initialFilter;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Find Your Perfect Cake',
      showHelp: true,
      nav: _customerBar(context, 1, widget.cart, (_) => Navigator.pop(context)),
      child: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) {
          final matches = widget.store.products
              .where(
                (p) =>
                    p.name.toLowerCase().contains(_query.toLowerCase()) &&
                    (_filter == 0 || p.category == _filters[_filter]),
              )
              .toList();
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              const Text(
                'A little joy, freshly made in Miri.',
                style: TextStyle(fontSize: 12, color: muted),
              ),
              const SizedBox(height: 8),
              const Text(
                'Search the catalogue',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              TextField(
                decoration: fieldStyle('Search cakes, cupcakes & more'),
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: 8),
              Chips(
                labels: _filters,
                selected: _filter,
                onSelected: (i) => setState(() => _filter = i),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Made with Love',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    '${matches.length} sweet favourites',
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              if (matches.isEmpty) const Text('No products found'),
              ProductGrid(products: matches, cart: widget.cart),
            ],
          );
        },
      ),
    );
  }
}
