import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'owner_store.dart';
import 'owner_ui.dart';
import '../services/order_decision_service.dart';

const _small = TextStyle(fontSize: 11, color: muted);
const _bold = TextStyle(fontWeight: FontWeight.w700);

/// Order Details: customer, items, receipt and status history.
class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({
    super.key,
    required this.store,
    required this.order,
    required this.decisionService,
  });

  final OwnerStore store;
  final Order order;
  final OrderDecisionService decisionService;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => OwnerPage(
        title: 'Order Details',
        bottom: _bottom(context),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [Text(order.reference), statusPill(order.status)],
          ),
          const SizedBox(height: 8),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.person_outline, color: rose),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text('${order.customer} · Guest', style: _bold),
                    ),
                  ],
                ),
                Text(order.phone, style: _small),
                Text(
                  '${orderKind(order)} · ${dateLabel(order.requiredDate)} · '
                  '${timeLabel(order.requiredDate)}',
                  style: _small,
                ),
                Text('Packaging: ${order.packaging}', style: _small),
              ],
            ),
          ),
          SoftCard(
            child: Column(
              children: [
                for (final item in order.items.entries) _itemRow(item),
                const Divider(color: line),
                _amount('Subtotal', order.total, _small),
                _amount(
                  'Total',
                  order.total,
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
          if (order.isQr)
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'QR receipt · ${money(order.paidAmount ?? order.total)}',
                    style: _bold,
                  ),
                  Text(order.receiptStatus, style: _small),
                  const SizedBox(height: 8),
                  ReceiptRow(
                    order: order,
                    onTap: () => openScreen(
                      context,
                      PaymentReceiptReviewScreen(store: store, order: order),
                    ),
                  ),
                ],
              ),
            ),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Status history', style: _bold),
                const SizedBox(height: 6),
                for (var i = 0; i < order.history.length; i++)
                  Text(
                    '${dateLabel(order.history[i].time)} · '
                    '${timeLabel(order.history[i].time)}   '
                    '${order.history[i].label}'
                    '${i == order.history.length - 1 ? ' — current' : ''}',
                    style: _small,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget? _bottom(BuildContext context) {
    if (order.status == Status.received) {
      return ListenableBuilder(
        listenable: decisionService,
        builder: (context, _) => primaryButton(
          decisionService.isSaving(order) ? 'Saving...' : 'Accept Order',
          decisionService.isSaving(order)
              ? null
              : () async {
                  final result = await decisionService.accept(order);
                  if (result != OrderDecisionResult.saved && context.mounted) {
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(content: Text(_decisionMessage(result))),
                      );
                  }
                },
        ),
      );
    }
    if (order.status == Status.awaitingPayment) {
      return primaryButton(
        'Review Payment Receipt',
        () => openScreen(
          context,
          PaymentReceiptReviewScreen(store: store, order: order),
        ),
      );
    }
    if (store.nextStatus(order) == null) return null;
    return primaryButton(
      'Update Order Status',
      () => openScreen(
        context,
        OrderStatusUpdateScreen(store: store, order: order),
      ),
    );
  }

  Widget _itemRow(MapEntry<String, int> item) {
    final price = store.priceOf(item.key);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: blush,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.cake_outlined, color: rose, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.key, style: const TextStyle(fontSize: 12)),
                Text('${money(price)} × ${item.value}', style: _small),
              ],
            ),
          ),
          Text(money(price * item.value)),
        ],
      ),
    );
  }

  Widget _amount(String label, double value, TextStyle style) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(label),
      Text(money(value), style: style),
    ],
  );
}

String _decisionMessage(OrderDecisionResult result) => switch (result) {
  OrderDecisionResult.saveFailed =>
    'Could not save this decision. The order is unchanged. Please retry.',
  OrderDecisionResult.alreadySaving => 'This order decision is already saving.',
  OrderDecisionResult.notAllowed => 'This order has already been decided.',
  OrderDecisionResult.saved => '',
};

/// Order Status Update: pick the next step and confirm it.
class OrderStatusUpdateScreen extends StatelessWidget {
  const OrderStatusUpdateScreen({
    super.key,
    required this.store,
    required this.order,
  });

  final OwnerStore store;
  final Order order;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final next = store.nextStatus(order);
        return OwnerPage(
          title: 'Order Status Update',
          children: [
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.reference, style: _bold),
                  Text('${order.customer} · ${money(order.total)}'),
                  Text('${orderKind(order)} order'),
                  Text(
                    '${dateLabel(order.requiredDate)} · '
                    '${timeLabel(order.requiredDate)}',
                  ),
                  const SizedBox(height: 6),
                  statusPill(order.status),
                ],
              ),
            ),
            if (next == null)
              const Text('This order has no further steps.')
            else ...[
              const PageTitle('Choose the next step'),
              SoftCard(
                color: mintLight,
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_outline),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(next, style: _bold),
                          Text(
                            'Valid next status for this '
                            '${orderKind(order).toLowerCase()} order.',
                            style: _small,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SoftCard(
                color: blush,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CONFIRM UPDATE', style: _small),
                    const Text(
                      'Send a sweet update?',
                      style: TextStyle(
                        color: rose,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Change ${order.reference} from ${order.status} '
                      'to $next?',
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Saving will send an in-app status notification to the '
                      'guest linked to this order reference.',
                      style: _small,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Go Back'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: primaryButton('Confirm & Save', () {
                            store.advance(order);
                            Navigator.pop(context);
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Payment Receipt Review. Without [order] it lists receipts to review.
class PaymentReceiptReviewScreen extends StatelessWidget {
  const PaymentReceiptReviewScreen({
    super.key,
    required this.store,
    this.order,
  });

  final OwnerStore store;
  final Order? order;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final item = order;
        if (item == null) return _list(context);
        final pending = item.receiptStatus == ReceiptStatus.pending;
        final ready = pending && item.status == Status.awaitingPayment;
        return OwnerPage(
          title: 'Payment Receipt Review',
          bottom: Column(
            children: [
              TextButton(
                onPressed: ready ? () => store.requestReplacement(item) : null,
                child: const Text('Request Replacement Receipt →'),
              ),
              primaryButton(
                'Mark Receipt Reviewed',
                ready
                    ? () {
                        store.verifyReceipt(item);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Receipt reviewed. Order confirmed.'),
                          ),
                        );
                      }
                    : null,
              ),
            ],
          ),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(item.reference, style: _bold),
                statusPill(item.receiptStatus),
              ],
            ),
            Text(
              '${item.customer} · QR payment · '
              'Amount due ${money(item.total)}',
              style: _small,
            ),
            const SizedBox(height: 10),
            _preview(item),
            if (item.status == Status.received)
              const Text(
                'Accept the order first, then review the receipt.',
                style: _small,
              ),
            if (item.receiptStatus == ReceiptStatus.replacement)
              const Text(
                'Waiting for the customer to upload a new receipt.',
                style: _small,
              ),
          ],
        );
      },
    );
  }

  Widget _preview(Order item) {
    final image = item.receiptImage;
    return SoftCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_outlined, color: rose, size: 30),
          const SizedBox(height: 6),
          const Text('SAMPLE RECEIPT · NOT A BANK RECORD', style: _small),
          const SizedBox(height: 8),
          Text(
            money(item.paidAmount ?? item.total),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          const Divider(color: line),
          const Text('Illustrative QR payment receipt', style: _small),
          Text('Reference: ${item.paymentReference}', style: _small),
          Text('Uploaded: ${item.receiptFileName}', style: _small),
          if (image != null) Image.memory(image, height: 220),
        ],
      ),
    );
  }

  Widget _list(BuildContext context) {
    final waiting = store.receiptsToReview;
    return OwnerPage(
      title: 'Payment Receipt Review',
      children: [
        if (waiting.isEmpty)
          const Text('No payment receipts waiting for review.'),
        for (final item in waiting)
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${item.reference} · ${item.customer}', style: _bold),
                const SizedBox(height: 6),
                ReceiptRow(
                  order: item,
                  onTap: () => openScreen(
                    context,
                    PaymentReceiptReviewScreen(store: store, order: item),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Customer view: status, messages and replacement receipt upload.
class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.store});

  final OwnerStore store;

  Future<void> _upload(Order order) async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 75,
    );
    if (file == null) return;
    store.submitReplacement(order, file.name, await file.readAsBytes());
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => OwnerPage(
        title: 'My orders',
        children: [
          for (final message in store.notifications)
            SoftCard(color: blush, child: Text(message)),
          for (final order in store.orders)
            SoftCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(order.reference, style: _bold),
                  Text(order.status),
                  if (order.receiptStatus == ReceiptStatus.replacement) ...[
                    const Text(
                      'The bakery needs a new payment receipt.',
                      style: TextStyle(color: rose),
                    ),
                    const SizedBox(height: 8),
                    primaryButton(
                      'Upload replacement receipt',
                      () => _upload(order),
                    ),
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}
