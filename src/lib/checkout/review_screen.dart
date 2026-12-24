import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/product_store.dart';
import '../models/order_draft.dart';
import '../widgets/style.dart';
import 'checkout_logic.dart';
import 'info_screens.dart';

/// Review and submit (UI-09) with the policy above the button (FR-12).
class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.draft,
    required this.cart,
    required this.store,
    required this.paymentMethod,
    this.receiptName,
  });

  final OrderDraft draft;
  final Cart cart;
  final ProductStore store;
  final String paymentMethod;
  final String? receiptName;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _busy = false;

  Future<void> _submit() async {
    final soldOut = unavailableItems(widget.cart, widget.store);
    if (soldOut.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sold out: ${soldOut.join(', ')}')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final reference = await placeOrder();
      for (final id in widget.cart.items.keys.toList()) {
        widget.cart.remove(id);
      }
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute<void>(
          builder: (_) => ConfirmationScreen(reference: reference),
        ),
        (route) => route.isFirst,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order not sent. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.draft;
    return AppPage(
      title: 'Review order',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final e in widget.cart.items.entries)
            Text('${e.value} x ${widget.store.byId(e.key)?.name}'),
          const Divider(),
          Text('${draft.customerName}, ${draft.customerPhone}'),
          Text('Fulfilment: ${draft.fulfilmentMethod}'),
          if (draft.deliveryAddress != null) Text(draft.deliveryAddress!),
          Text('Payment: ${widget.paymentMethod}'),
          if (widget.receiptName != null)
            Text('Receipt: ${widget.receiptName}'),
          Text(
            'Total: RM${draft.totalAmount.toStringAsFixed(2)}',
            style: heading(20),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: pink,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Text(policyText),
          ),
          const SizedBox(height: 8),
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else
            PrimaryButton('Submit order', onPressed: _submit),
        ],
      ),
    );
  }
}
