import 'package:flutter/material.dart';

import '../checkout/cart_screen.dart';
import '../data/cart.dart';
import '../data/product_store.dart';
import '../services/notification_service.dart';
import '../services/order_submission_service.dart';
import '../widgets/product_tile.dart';
import '../widgets/style.dart';
import 'find_my_treat_screen.dart';
import 'notifications_screen.dart';

const _filters = ['All treats', ...categories];

void _openCatalogue(
  BuildContext context,
  ProductStore store,
  Cart cart, [
  String orderType = 'immediate',
  NotificationService? notificationService,
  OrderSubmissionService submissionService =
      const UnconfiguredOrderSubmissionService(),
  int filter = 0,
]) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => CatalogueScreen(
        store: store,
        cart: cart,
        orderType: orderType,
        notificationService: notificationService,
        submissionService: submissionService,
        initialFilter: filter,
      ),
    ),
  );
}

Future<void> _openCustomerTab(
  BuildContext context, {
  required int selected,
  required int destination,
  required ProductStore store,
  required Cart cart,
  required String orderType,
  required NotificationService? notificationService,
  required OrderSubmissionService submissionService,
}) {
  return _navigateCustomerTab(
    Navigator.of(context),
    selected: selected,
    destination: destination,
    store: store,
    cart: cart,
    orderType: orderType,
    notificationService: notificationService,
    submissionService: submissionService,
  );
}

Future<void> _navigateCustomerTab(
  NavigatorState navigator, {
  required int selected,
  required int destination,
  required ProductStore store,
  required Cart cart,
  required String orderType,
  required NotificationService? notificationService,
  required OrderSubmissionService submissionService,
}) async {
  if (destination == selected) return;

  if (destination == 0) {
    navigator.popUntil((route) => route.isFirst);
    return;
  }

  var activeNotificationService = notificationService;

  if (destination == 3 && activeNotificationService == null) {
    activeNotificationService = await LocalNotificationService.create();
    if (!navigator.mounted) return;
  }

  final Widget screen = switch (destination) {
    1 => CatalogueScreen(
      store: store,
      cart: cart,
      orderType: orderType,
      notificationService: activeNotificationService,
      submissionService: submissionService,
    ),

    2 => CartScreen(
      cart: cart,
      store: store,
      orderType: orderType,
      submissionService: submissionService,
      nav: _customerBar(
        navigator.context,
        2,
        cart,
        (next) => _navigateCustomerTab(
          navigator,
          selected: 2,
          destination: next,
          store: store,
          cart: cart,
          orderType: orderType,
          notificationService: activeNotificationService,
          submissionService: submissionService,
        ),
      ),
      onEditProducts: () => _navigateCustomerTab(
        navigator,
        selected: 2,
        destination: 1,
        store: store,
        cart: cart,
        orderType: orderType,
        notificationService: activeNotificationService,
        submissionService: submissionService,
      ),
    ),

    3 => NotificationsScreen(
      service: activeNotificationService!,
      nav: _customerBar(
        navigator.context,
        3,
        cart,
        (next) => _navigateCustomerTab(
          navigator,
          selected: 3,
          destination: next,
          store: store,
          cart: cart,
          orderType: orderType,
          notificationService: activeNotificationService,
          submissionService: submissionService,
        ),
      ),
    ),

    _ => throw ArgumentError.value(destination, 'destination'),
  };

  navigator.pushAndRemoveUntil(
    MaterialPageRoute<void>(builder: (_) => screen),
    (route) => route.isFirst,
  );
}

Widget _customerBar(
  BuildContext context,
  int selected,
  Cart cart,
  ValueChanged<int> onTap,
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
    onTap: onTap,
  ),
);

/// UI-01 Customer Home
class HomeScreen extends StatelessWidget {
  final ProductStore store;
  final Cart cart;
  final String orderType;
  final NotificationService? notificationService;
  final OrderSubmissionService submissionService;
  final VoidCallback? onChangeOrderType;

  const HomeScreen({
    super.key,
    required this.store,
    required this.cart,
    this.orderType = 'immediate',
    this.notificationService,
    this.submissionService = const UnconfiguredOrderSubmissionService(),
    this.onChangeOrderType,
  });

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
        (destination) => _openCustomerTab(
          context,
          selected: 0,
          destination: destination,
          store: store,
          cart: cart,
          orderType: orderType,
          notificationService: notificationService,
          submissionService: submissionService,
        ),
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
              if (onChangeOrderType != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onChangeOrderType,
                    icon: const Icon(Icons.swap_horiz, size: 16),
                    label: const Text('Change order type'),
                    style: TextButton.styleFrom(
                      foregroundColor: rose,
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              TextField(
                readOnly: true,
                onTap: () => _openCatalogue(
                  context,
                  store,
                  cart,
                  orderType,
                  notificationService,
                  submissionService,
                ),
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
                onSelected: (i) => _openCatalogue(
                  context,
                  store,
                  cart,
                  orderType,
                  notificationService,
                  submissionService,
                  i,
                ),
              ),
              Row(
                children: [
                  Expanded(child: Text('Our Best Sellers', style: heading(20))),
                  TextButton(
                    onPressed: () => _openCatalogue(
                      context,
                      store,
                      cart,
                      orderType,
                      notificationService,
                      submissionService,
                    ),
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
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => FindMyTreatScreen(
                        store: store,
                        onBrowseCatalogue: () => _openCatalogue(
                          context,
                          store,
                          cart,
                          orderType,
                          notificationService,
                          submissionService,
                        ),
                      ),
                    ),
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

/// UI-02 Product Catalogue
class CatalogueScreen extends StatefulWidget {
  final ProductStore store;
  final Cart cart;
  final String orderType;
  final NotificationService? notificationService;
  final OrderSubmissionService submissionService;
  final int initialFilter;

  const CatalogueScreen({
    super.key,
    required this.store,
    required this.cart,
    this.orderType = 'immediate',
    this.notificationService,
    this.submissionService = const UnconfiguredOrderSubmissionService(),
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
      nav: _customerBar(
        context,
        1,
        widget.cart,
        (destination) => _openCustomerTab(
          context,
          selected: 1,
          destination: destination,
          store: widget.store,
          cart: widget.cart,
          orderType: widget.orderType,
          notificationService: widget.notificationService,
          submissionService: widget.submissionService,
        ),
      ),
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
