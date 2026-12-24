import 'package:flutter/material.dart';

import 'order_screens.dart';
import 'owner_screens.dart';
import 'owner_store.dart';
import 'owner_ui.dart';
import 'product_form_screen.dart';

class OwnerHome extends StatefulWidget {
  const OwnerHome({super.key, required this.store});
  final OwnerStore store;
  @override
  State<OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends State<OwnerHome> {
  int _tab = 0;
  int _orderTab = 0;
  void _showOrders(int tab) => setState(() {
    _tab = 2;
    _orderTab = tab;
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    body: SafeArea(
      child: ListenableBuilder(
        listenable: widget.store,
        builder: (context, _) => IndexedStack(
          index: _tab,
          children: [
            _Dashboard(store: widget.store, showOrders: _showOrders),
            _Products(store: widget.store),
            _Orders(
              store: widget.store,
              tab: _orderTab,
              onTab: (v) => setState(() => _orderTab = v),
            ),
            _More(store: widget.store),
          ],
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      height: 66,
      backgroundColor: Colors.white,
      indicatorColor: blush,
      selectedIndex: _tab,
      onDestinationSelected: (v) => setState(() => _tab = v),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.grid_view_rounded),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.cake_outlined),
          label: 'Products',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          label: 'Orders',
        ),
        NavigationDestination(icon: Icon(Icons.menu_rounded), label: 'More'),
      ],
    ),
  );
}

class _Dashboard extends StatelessWidget {
  const _Dashboard({required this.store, required this.showOrders});
  final OwnerStore store;
  final ValueChanged<int> showOrders;

  @override
  Widget build(BuildContext context) {
    final orders = store.orders;
    final pending = orders.where((o) => o.status == Status.received).length;
    final accepted = orders.where(isAccepted).length;
    final preorders = orders.where((o) => o.isPreorder).length;
    final receipts = store.receiptsToReview.length;
    Widget stat(IconData icon, int count, String label, VoidCallback onTap) =>
        Expanded(
          child: SoftCard(
            onTap: onTap,
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon, color: rose, size: 20),
                    Text(
                      count.toString().padLeft(2, '0'),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'View queue  →',
                  style: TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      children: [
        const PageTitle('Your bakery, at a glance'),
        Text(
          'Good morning, owner · ${dateLabel(DateTime.now())}',
          style: const TextStyle(color: muted, fontSize: 11),
        ),
        const SizedBox(height: 9),
        SoftCard(
          color: blush,
          padding: const EdgeInsets.all(15),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Made with Love',
                style: TextStyle(
                  color: rose,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                'A sweet day starts with a little organisation.',
                style: TextStyle(fontSize: 11, color: ink),
              ),
            ],
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            stat(
              Icons.pending_actions_outlined,
              pending,
              'Pending orders',
              () => showOrders(0),
            ),
            const SizedBox(width: 8),
            stat(
              Icons.check_circle_outline,
              accepted,
              'Accepted orders',
              () => showOrders(2),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            stat(
              Icons.calendar_month_outlined,
              preorders,
              'Upcoming preorders',
              () => showOrders(1),
            ),
            const SizedBox(width: 8),
            stat(
              Icons.receipt_long_outlined,
              receipts,
              'Receipts to review',
              () =>
                  openScreen(context, PaymentReceiptReviewScreen(store: store)),
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const PageTitle('Recent orders'),
            TextButton(
              onPressed: () => showOrders(0),
              child: const Text(
                'View all  →',
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ),
          ],
        ),
        for (final order in orders.take(3))
          SoftCard(
            onTap: () => openScreen(
              context,
              OrderDetailsScreen(store: store, order: order),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.reference,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                    statusPill(order.status),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '${order.customer} · ${orderKind(order)} · ${money(order.total)}',
                  style: const TextStyle(fontSize: 10),
                ),
                const SizedBox(height: 4),
                Text(
                  '${dateLabel(order.requiredDate)} · ${order.isQr ? 'QR receipt awaiting review' : 'Order received'}',
                  style: const TextStyle(fontSize: 9, color: muted),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Products extends StatefulWidget {
  const _Products({required this.store});
  final OwnerStore store;
  @override
  State<_Products> createState() => _ProductsState();
}

class _ProductsState extends State<_Products> {
  String _search = '';
  String _filter = 'All';
  final _searchController = TextEditingController();
  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _edit(Product? product) => openScreen(
    context,
    ProductFormScreen(store: widget.store, product: product),
  );

  Future<void> _delete(Product product) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text('Delete ${product.name}?'),
        content: const Text(
          'This product will be removed from your catalogue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) widget.store.deleteProduct(product);
  }

  @override
  Widget build(BuildContext context) {
    final all = widget.store.catalogue;
    final available = all.where((p) => p.isAvailable).length;
    final shown = all
        .where(
          (p) =>
              p.name.toLowerCase().contains(_search.toLowerCase()) &&
              (_filter == 'All' || p.isAvailable == (_filter == 'Available')),
        )
        .toList();
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            children: [
              const PageTitle('Manage Products'),
              const Text(
                'Search products',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 5),
              TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search by product name',
                  prefixIcon: const Icon(Icons.search, size: 19),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: line),
                  ),
                ),
                onChanged: (v) => setState(() => _search = v),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 5,
                children: [
                  filterChip(
                    'All (${all.length})',
                    _filter == 'All',
                    () => setState(() => _filter = 'All'),
                  ),
                  filterChip(
                    'Available ($available)',
                    _filter == 'Available',
                    () => setState(() => _filter = 'Available'),
                  ),
                  filterChip(
                    'Sold out (${all.length - available})',
                    _filter == 'Sold out',
                    () => setState(() => _filter = 'Sold out'),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              for (final product in shown)
                SoftCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 9,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: blush,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.cake_outlined,
                          color: rose,
                          size: 25,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${money(product.price)} · ${product.isAvailable ? 'Available' : 'Sold out'} · Stock: ${product.stock}',
                              style: const TextStyle(fontSize: 9, color: muted),
                            ),
                            if (product.description.isNotEmpty)
                              Text(
                                product.description,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 8,
                                  color: muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Edit ${product.name}',
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        onPressed: () => _edit(product),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        tooltip: 'Delete ${product.name}',
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () => _delete(product),
                      ),
                    ],
                  ),
                ),
              if (shown.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(25),
                  child: Center(
                    child: Text(
                      'No products found.',
                      style: TextStyle(color: muted),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: FilledButton(
              onPressed: () => _edit(null),
              style: FilledButton.styleFrom(
                backgroundColor: mint,
                foregroundColor: ink,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(13),
                ),
              ),
              child: const Text(
                '+ Add Product',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Orders extends StatelessWidget {
  const _Orders({required this.store, required this.tab, required this.onTab});
  final OwnerStore store;
  final int tab;
  final ValueChanged<int> onTab;
  @override
  Widget build(BuildContext context) {
    final groups = [
      store.orders.where((o) => o.status == Status.received).toList(),
      store.orders
          .where(
            (o) =>
                o.isPreorder &&
                o.status != Status.rejected &&
                o.status != Status.completed,
          )
          .toList(),
      store.orders.where(isAccepted).toList(),
      store.rejectedOrders,
    ];
    const names = ['Incoming', 'Preorders', 'Accepted', 'Rejected'];
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
      children: [
        const PageTitle('Order Management'),
        Wrap(
          spacing: 5,
          children: [
            for (var i = 0; i < names.length; i++)
              filterChip(
                '${names[i]} (${groups[i].length})',
                tab == i,
                () => onTab(i),
              ),
          ],
        ),
        const SizedBox(height: 9),
        if (groups[tab].isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 35),
            child: Center(
              child: Text(
                'No orders here yet.',
                style: TextStyle(color: muted),
              ),
            ),
          ),
        for (final order in groups[tab]) _OrderCard(store: store, order: order),
      ],
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.store, required this.order});
  final OwnerStore store;
  final Order order;
  Widget _action(String label, Color color, VoidCallback onPressed) => Expanded(
    child: SizedBox(
      height: 37,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: ink,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(11),
          ),
        ),
        child: Text(label, style: const TextStyle(fontSize: 10)),
      ),
    ),
  );
  Future<void> _confirmReject(
    BuildContext context,
    OwnerStore store,
    Order order,
  ) async {
    final reason = TextEditingController();
    final yes = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        backgroundColor: cream,
        title: const Text(
          'Reject this order?',
          style: TextStyle(color: rose, fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Are you sure you want to reject ${order.reference}?'),
            const SizedBox(height: 10),
            TextField(
              controller: reason,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                hintText: 'e.g. Unable to fulfil this order',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Keep Order'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: rose),
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Confirm Reject'),
          ),
        ],
      ),
    );
    if (yes == true) store.reject(order, reason: reason.text);
    reason.dispose();
  }

  @override
  Widget build(BuildContext context) => SoftCard(
    onTap: () =>
        openScreen(context, OrderDetailsScreen(store: store, order: order)),
    padding: const EdgeInsets.all(11),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              order.reference,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
            ),
            statusPill(order.status),
          ],
        ),
        const SizedBox(height: 7),
        Text(
          '${order.customer} · ${order.phone}',
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 3),
        Text(
          '${orderKind(order)} · ${dateLabel(order.requiredDate)}',
          style: const TextStyle(fontSize: 9, color: muted),
        ),
        const SizedBox(height: 7),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '${order.itemCount} items · ${order.isQr ? 'QR receipt to review' : 'Payment on collection'}',
              style: const TextStyle(fontSize: 9, color: muted),
            ),
            Text(
              money(order.total),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
          ],
        ),
        if (order.isQr && order.status == Status.received)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: ReceiptRow(
              order: order,
              onTap: () => openScreen(
                context,
                PaymentReceiptReviewScreen(store: store, order: order),
              ),
            ),
          ),
        if (order.status == Status.received)
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Row(
              children: [
                _action('Accept Order', mint, () => store.accept(order)),
                const SizedBox(width: 8),
                _action(
                  'Reject Order',
                  blush,
                  () => _confirmReject(context, store, order),
                ),
              ],
            ),
          ),
        if (order.status == Status.rejected && order.rejectionReason.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 7),
            child: Text(
              'Reason: ${order.rejectionReason}',
              style: const TextStyle(fontSize: 9, color: rose),
            ),
          ),
        if (order.status != Status.received)
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: primaryButton(
              'View Order Details',
              () => openScreen(
                context,
                OrderDetailsScreen(store: store, order: order),
              ),
            ),
          ),
      ],
    ),
  );
}

class _More extends StatelessWidget {
  const _More({required this.store});
  final OwnerStore store;
  @override
  Widget build(BuildContext context) {
    Widget item(IconData icon, String label, VoidCallback onTap) => SoftCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: rose),
          const SizedBox(width: 12),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
          ),
          const Spacer(),
          const Icon(Icons.chevron_right, color: muted),
        ],
      ),
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const PageTitle('More'),
        item(
          Icons.calendar_month_outlined,
          'Daily plan',
          () => openScreen(context, DailyPlanScreen(store: store)),
        ),
        item(
          Icons.receipt_long_outlined,
          'Payment receipt review',
          () => openScreen(context, PaymentReceiptReviewScreen(store: store)),
        ),
        item(
          Icons.receipt_long_outlined,
          'Customer view of orders',
          () => openScreen(context, TrackingScreen(store: store)),
        ),
        item(
          Icons.logout,
          'Sign out',
          () => Navigator.pushReplacement(
            context,
            MaterialPageRoute<void>(
              builder: (_) => OwnerSignInScreen(store: store),
            ),
          ),
        ),
      ],
    );
  }
}
