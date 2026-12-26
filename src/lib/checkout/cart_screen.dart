import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/product_store.dart';
import '../services/order_submission_service.dart';
import '../widgets/product_tile.dart';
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
    this.nav,
    this.onEditProducts,
  });

  final Cart cart;
  final ProductStore store;
  final String orderType;
  final DateTime? requiredDate;
  final OrderSubmissionService submissionService;
  final Widget? nav;
  final VoidCallback? onEditProducts;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final cart = widget.cart;
    final store = widget.store;

    return ListenableBuilder(
      listenable: Listenable.merge([cart, store]),
      builder: (context, _) {
        final unavailable = unavailableItems(cart, store);

        return AppPage(
          title: 'How shall we make your day?',
          showHelp: true,
          nav: widget.nav,

          // Fixed checkout area above the navigation bar.
          action: cart.count == 0
              ? null
              : unavailable.isEmpty
              ? PrimaryButton(
                  'Continue to Checkout',
                  onPressed: () {
                    if (widget.orderType == 'preorder') {
                      _openPreorderDate(context);
                    } else {
                      _openCheckout(context);
                    }
                  },
                )
              : Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    'Please remove unavailable products before checkout.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.red.shade700, fontSize: 12),
                  ),
                ),

          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            children: [
              // Order type information.
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEAF5ED),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      widget.orderType == 'preorder'
                          ? 'Advance Preorder'
                          : 'Immediate Order',
                      style: const TextStyle(
                        color: greenText,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (widget.requiredDate != null)
                    Text(
                      MaterialLocalizations.of(context)
                          .formatMediumDate(widget.requiredDate!),
                      style: const TextStyle(fontSize: 10, color: muted),
                    ),
                ],
              ),

              const SizedBox(height: 10),

              if (cart.count == 0)
                _emptyCart()
              else ...[
                // Product cards.
                for (final entry in cart.items.entries)
                  _productCard(context, entry.key, entry.value),

                const SizedBox(height: 2),

                // Order summary.
                _summaryCard(cart, store),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _emptyCart() => Container(
    padding: const EdgeInsets.symmetric(vertical: 55, horizontal: 20),
    alignment: Alignment.center,
    child: Column(
      children: [
        const Icon(Icons.shopping_bag_outlined, size: 45, color: muted),
        const SizedBox(height: 12),
        Text('Your cart is empty', style: heading(17)),
        const SizedBox(height: 5),
        const Text(
          'Add some sweet treats to get started.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _productCard(BuildContext context, String productId, int quantity) {
    final product = widget.store.byId(productId);
    final unavailable = product == null || !product.isAvailable;
    final price = product?.price ?? 0;
    final lineTotal = price * quantity;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: line),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(alpha: 0.035),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(13),
                child: product == null
                    ? Container(
                        width: 58,
                        height: 58,
                        color: pink,
                        child: const Icon(Icons.cake_outlined, color: rose),
                      )
                    : ProductImage(product: product, width: 58, height: 58),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product?.name ?? 'Removed product',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'RM${price.toStringAsFixed(2)} × $quantity',
                      style: const TextStyle(fontSize: 10, color: muted),
                    ),
                    if (unavailable)
                      const Text(
                        'Currently unavailable',
                        style: TextStyle(fontSize: 10, color: Colors.red),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'RM${lineTotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          Row(
            children: [
              // Quantity selector.
              Container(
                decoration: BoxDecoration(
                  color: background,
                  border: Border.all(color: line),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _quantityButton(
                      icon: Icons.remove,
                      tooltip: 'Decrease quantity',
                      onPressed: () => widget.cart.decrease(productId),
                    ),
                    SizedBox(
                      width: 27,
                      child: Text(
                        '$quantity',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    _quantityButton(
                      icon: Icons.add,
                      tooltip: 'Increase quantity',
                      onPressed: unavailable
                          ? null
                          : () => widget.cart.add(product),
                    ),
                  ],
                ),
              ),

              const Spacer(),

              TextButton(
                onPressed:
                    widget.onEditProducts ??
                    () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Use Catalogue to browse more products.'),
                      ),
                    ),
                style: TextButton.styleFrom(
                  foregroundColor: rose,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Edit', style: TextStyle(fontSize: 10)),
              ),
              Text('·', style: TextStyle(color: muted)),
              TextButton(
                onPressed: () => widget.cart.remove(productId),
                style: TextButton.styleFrom(
                  foregroundColor: rose,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('Remove', style: TextStyle(fontSize: 10)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) => SizedBox(
    width: 31,
    height: 30,
    child: IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      color: darkText,
      disabledColor: muted.withValues(alpha: 0.4),
    ),
  );

  Widget _summaryCard(Cart cart, ProductStore store) {
    final total = cartTotal(cart, store);

    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: line),
        boxShadow: [
          BoxShadow(
            color: darkText.withValues(alpha: 0.035),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          _amountRow('Subtotal', total),
          const SizedBox(height: 9),
          _amountRow('Total', total, isTotal: true),

          if (widget.orderType == 'preorder') ...[
            const SizedBox(height: 8),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Delivery, if eligible, is calculated next.',
                style: TextStyle(fontSize: 9, color: muted),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _amountRow(String label, double amount, {bool isTotal = false}) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 13 : 11,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.normal,
            color: isTotal ? darkText : muted,
          ),
        ),
      ),
      Text(
        'RM${amount.toStringAsFixed(2)}',
        style: TextStyle(
          fontSize: isTotal ? 17 : 11,
          fontWeight: FontWeight.w800,
          color: isTotal ? darkText : muted,
        ),
      ),
    ],
  );

  void _openPreorderDate(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (dateContext) => PreorderDateScreen(
          store: widget.store,
          cart: widget.cart,
          onContinue: (requiredDate) {
            _openCheckout(dateContext, requiredDate: requiredDate);
          },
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
