import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/product_store.dart';
import '../services/order_submission_service.dart';
import '../widgets/style.dart';
import 'checkout_logic.dart';
import 'checkout_screen.dart';
import '../screens/preorder_date_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({
    super.key,
    required this.cart,
    required this.store,
    required this.orderType,
    this.requiredDate,
    this.submissionService = const UnconfiguredOrderSubmissionService(),
  });

  final Cart cart;
  final ProductStore store;

  /// 'immediate' or 'preorder'.
  final String orderType;
  final DateTime? requiredDate;
  final OrderSubmissionService submissionService;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final store = widget.store;
    return AppPage(
      title: 'My Cart',
      showBack: true,
      child: ListenableBuilder(
        listenable: Listenable.merge([cart, store]),
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (cart.count == 0) const Text('Your cart is empty.'),
            for (final entry in cart.items.entries)
              Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: line),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ListTile(
                  title: Text(store.byId(entry.key)?.name ?? 'Removed product'),
                  subtitle: Text(
                    store.byId(entry.key)?.isAvailable ?? false
                        ? 'RM${store.byId(entry.key)!.price.toStringAsFixed(2)}'
                        : 'Sold out, please remove',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Remove one',
                        icon: const Icon(Icons.remove),
                        onPressed: () => cart.decrease(entry.key),
                      ),
                      Text('${entry.value}'),
                      IconButton(
                        tooltip: 'Add one',
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          final product = store.byId(entry.key);
                          if (product != null) cart.add(product);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            const Divider(),
            Text(
              'Total: RM${cartTotal(cart, store).toStringAsFixed(2)}',
              style: heading(20),
            ),
            const SizedBox(height: 16),
            if (cart.count > 0 && unavailableItems(cart, store).isEmpty)
              PrimaryButton(
                'Checkout',
                onPressed: () => widget.orderType == 'preorder'
                    ? _openPreorderDate(context)
                    : _openCheckout(context),
              ),
          ],
        ),
      ),
    );
  }

  void _openPreorderDate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (dateContext) => PreorderDateScreen(
          store: widget.store,
          cart: widget.cart,
          onContinue: (requiredDate) =>
              _openCheckout(dateContext, requiredDate: requiredDate),
        ),
      ),
    );
  }

  void _openCheckout(BuildContext context, {DateTime? requiredDate}) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => CheckoutScreen(
          cart: widget.cart,
          store: widget.store,
          orderType: widget.orderType,
          requiredDate: requiredDate ?? widget.requiredDate,
          submissionService: widget.submissionService,
        ),
      ),
    );
  }
}
