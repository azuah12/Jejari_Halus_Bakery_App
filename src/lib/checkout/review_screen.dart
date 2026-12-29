import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/product_store.dart';
import '../models/order_draft.dart';
import '../models/product.dart';
import '../models/packaging.dart';
import '../services/order_submission_service.dart';
import '../widgets/product_tile.dart';
import '../widgets/style.dart';
import 'checkout_logic.dart';
import 'info_screens.dart';

/// Review and submit (UI-09), retaining Azuah's existing policy text.
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.draft,
    required this.cart,
    required this.store,
    this.submissionService = const UnconfiguredOrderSubmissionService(),
  });

  final OrderDraft draft;
  final Cart cart;
  final ProductStore store;
  final OrderSubmissionService submissionService;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _busy = false;
  String? _message;
  String? _packaging;

  String? _validateOrder() {
    final draft = widget.draft;
    if (widget.cart.count == 0) return 'Your cart is empty.';
    if (unavailableItems(widget.cart, widget.store).isNotEmpty) {
      return 'Remove unavailable products before submitting.';
    }
    if (validateName(draft.customerName) != null) {
      return 'Enter a valid customer name.';
    }
    if (validatePhone(draft.customerPhone) != null) {
      return 'Enter a valid customer phone number.';
    }
    if (draft.orderType != 'immediate' && draft.orderType != 'preorder') {
      return 'Choose a valid order type.';
    }
    if (draft.fulfilmentMethod != 'pickup' &&
        draft.fulfilmentMethod != 'delivery') {
      return 'Choose a valid fulfilment method.';
    }
    if (draft.orderType == 'immediate' && draft.fulfilmentMethod != 'pickup') {
      return 'Immediate orders are for shop pickup.';
    }
    if (draft.orderType == 'preorder' && draft.requiredDate == null) {
      return 'Choose the required preorder date.';
    }
    if (draft.fulfilmentMethod == 'delivery' &&
        (draft.deliveryAddress ?? '').trim().isEmpty) {
      return 'Enter the delivery address.';
    }
    final cartAmount = cartTotal(widget.cart, widget.store);
    if (!draft.totalAmount.isFinite ||
        draft.totalAmount <= 0 ||
        (draft.totalAmount * 100).round() != (cartAmount * 100).round()) {
      return 'The order total is invalid. Review your cart.';
    }
    if (draft.paymentMethod == 'QR Payment') {
      final receipt = draft.paymentReceipt;
      if (receipt == null || !receipt.isLocallyValid) {
        return 'Select a valid JPG or PNG receipt to continue with QR Payment.';
      }
    } else if (draft.paymentMethod != 'Cash on Delivery') {
      return 'Choose a valid payment method.';
    }
    if (_packaging == null) return 'Choose a packaging option.';
    return null;
  }

  Future<void> _submit() async {
    final validationError = _validateOrder();
    if (validationError != null) {
      setState(() => _message = validationError);
      return;
    }

    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      final confirmationItems = widget.cart.items.entries
          .map((entry) {
            final product = widget.store.byId(entry.key);

            return ConfirmationOrderItem(
              name: product?.name ?? 'Removed product',
              quantity: entry.value,
              unitPrice: product?.price ?? 0,
            );
          })
          .toList(growable: false);
      final reference = await widget.submissionService.submit(
        OrderSubmissionRequest(
          draft: widget.draft,
          itemQuantities: widget.cart.items,
          packaging: _packaging!,
        ),
      );
      for (final id in widget.cart.items.keys.toList()) {
        widget.cart.remove(id);
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ConfirmationScreen(
            reference: reference,
            draft: widget.draft,
            items: confirmationItems,
            submittedAt: DateTime.now(),
            trackingSource: widget.submissionService is OrderTrackingSource
                ? widget.submissionService as OrderTrackingSource
                : null,
          ),
        ),
        (route) => route.isFirst,
      );
    } on OrderSubmissionUnavailable catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = error.customerMessage;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message =
            'Order submission failed. Your cart and details are still here. '
            'Please check with the bakery before retrying.';
      });
    }
  }

  String get _orderTypeLabel =>
      widget.draft.orderType == 'preorder' ? 'Preorder' : 'Immediate Order';

  String get _fulfilmentLabel => widget.draft.fulfilmentMethod == 'delivery'
      ? 'Bakery Delivery'
      : 'Shop Pickup';

  String _formatSize(int bytes) => '${(bytes / 1000000).toStringAsFixed(2)} MB';

  Widget _productRow(Product? product, int quantity) {
    final lineTotal = product == null ? 0 : product.price * quantity;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          if (product == null)
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: pink,
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(Icons.cake_outlined, color: rose),
            )
          else
            ProductImage(product: product, width: 54, height: 54),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product?.name ?? 'Removed product',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'RM${product?.price.toStringAsFixed(2) ?? '0.00'} × $quantity',
                  style: const TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ),
          ),
          Text(
            'RM${lineTotal.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          color: darkText.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    final requiredDate = draft.requiredDate == null
        ? null
        : MaterialLocalizations.of(context).formatFullDate(draft.requiredDate!);

    return AppPage(
      title: 'One last little check',
      showBack: true,
      action: _busy
          ? const Center(child: CircularProgressIndicator())
          : PrimaryButton('Submit order', onPressed: _submit),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
        children: [
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF5ED),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '$_orderTypeLabel · $_fulfilmentLabel',
                    style: const TextStyle(
                      color: greenText,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                for (final entry in widget.cart.items.entries)
                  _productRow(widget.store.byId(entry.key), entry.value),
                const Divider(height: 18),
                _amountRow('Subtotal', cartTotal(widget.cart, widget.store)),
                const Divider(height: 18),
                _amountRow('Total', draft.totalAmount, isTotal: true),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.fulfilmentMethod == 'delivery'
                      ? 'Bakery Delivery'
                      : '$_orderTypeLabel · $_fulfilmentLabel',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (requiredDate != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    draft.fulfilmentMethod == 'pickup'
                        ? 'Required pickup date: $requiredDate'
                        : 'Required delivery date: $requiredDate',
                  ),
                ],
                if (draft.fulfilmentMethod == 'delivery' &&
                    draft.deliveryAddress != null) ...[
                  const SizedBox(height: 6),
                  Text(draft.deliveryAddress!),
                ],
                const Divider(height: 18),
                Text('${draft.customerName} · ${draft.customerPhone}'),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  draft.paymentMethod ?? 'Payment method not selected',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (draft.paymentMethod == 'QR Payment') ...[
                  const SizedBox(height: 6),
                  if (draft.paymentReceipt case final receipt?) ...[
                    Text(receipt.fileName),
                    Text(
                      '${receipt.fileType.toUpperCase()} · '
                      '${_formatSize(receipt.sizeBytes)} · Local only, not uploaded',
                      style: const TextStyle(fontSize: 11, color: muted),
                    ),
                  ] else
                    const Text('No receipt selected'),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Packaging',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final option in Packaging.all)
                      if (option != Packaging.ownContainer ||
                          draft.fulfilmentMethod == 'pickup')
                        ChoiceChip(
                          label: Text(option),
                          selected: _packaging == option,
                          onSelected: _busy
                              ? null
                              : (_) => setState(() => _packaging = option),
                        ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Made just for you. Please check carefully.',
                  style: heading(15),
                ),
                const SizedBox(height: 8),
                const Text(policyText),
              ],
            ),
          ),
          if (_message != null) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: pink,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(_message!),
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
            fontSize: isTotal ? 14 : 12,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.normal,
          ),
        ),
      ),
      Text(
        'RM${amount.toStringAsFixed(2)}',
        style: TextStyle(
          fontSize: isTotal ? 19 : 12,
          fontWeight: FontWeight.w700,
          color: isTotal ? rose : darkText,
        ),
      ),
    ],
  );
}
