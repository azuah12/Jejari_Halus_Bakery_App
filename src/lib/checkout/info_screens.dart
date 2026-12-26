import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/order_draft.dart';
import '../services/order_submission_service.dart';
import '../widgets/style.dart';
import 'checkout_logic.dart';

class ConfirmationOrderItem {
  const ConfirmationOrderItem({
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  final String name;
  final int quantity;
  final double unitPrice;

  double get lineTotal => quantity * unitPrice;
}

/// Combined Order Confirmation and Tracking screen (FR-03 + FR-10).
class ConfirmationScreen extends StatelessWidget {
  const ConfirmationScreen({
    super.key,
    required this.reference,
    required this.draft,
    required this.items,
    required this.submittedAt,
    this.trackingSource,
  });

  final String reference;
  final OrderDraft draft;
  final List<ConfirmationOrderItem> items;
  final DateTime submittedAt;
  final OrderTrackingSource? trackingSource;

  String get _fulfilmentLabel =>
      draft.fulfilmentMethod == 'delivery' ? 'Bakery Delivery' : 'Shop Pickup';

  String get _orderTypeLabel =>
      draft.orderType == 'preorder' ? 'Advance Preorder' : 'Immediate Order';

  @override
  Widget build(BuildContext context) {
    final source = trackingSource;

    final Widget content = source == null
        ? _buildContent(context, null)
        : ListenableBuilder(
            listenable: source.trackingListenable,
            builder: (context, _) =>
                _buildContent(context, source.trackingFor(reference)),
          );

    return AppPage(
      title: 'Order Confirmation',
      action: PrimaryButton(
        'Back to Home',
        onPressed: () {
          Navigator.of(context).popUntil((route) => route.isFirst);
        },
      ),
      child: content,
    );
  }

  Widget _buildContent(BuildContext context, OrderTrackingSnapshot? snapshot) {
    final effectiveSnapshot =
        snapshot ??
        OrderTrackingSnapshot(
          currentStatus: 'Order Received',
          events: [
            OrderTrackingEvent(
              status: 'Order Received',
              occurredAt: submittedAt,
            ),
          ],
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      children: [
        Text('Thank you, lovely!', style: heading(24)),
        const SizedBox(height: 4),
        const Text(
          'Your sweet order is now with our bakery.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 14),

        _statusCard(effectiveSnapshot),
        const SizedBox(height: 12),

        _referenceCard(context),
        const SizedBox(height: 12),

        _orderDetailsCard(context),
        const SizedBox(height: 12),

        _itemsCard(),
        const SizedBox(height: 12),

        _trackingCard(effectiveSnapshot),
      ],
    );
  }

  Widget _card({required Widget child}) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: line),
      boxShadow: [
        BoxShadow(
          color: darkText.withValues(alpha: 0.04),
          blurRadius: 10,
          offset: const Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );

  Widget _statusCard(OrderTrackingSnapshot snapshot) {
    final rejected = snapshot.currentStatus == 'Rejected';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: pink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            rejected ? Icons.cancel_outlined : Icons.check_circle,
            color: rose,
            size: 45,
          ),
          const SizedBox(height: 8),
          Text(
            rejected ? 'Order Update' : 'Order Received!',
            style: heading(19),
          ),
          const SizedBox(height: 5),
          Text(
            rejected
                ? 'The bakery has rejected this order.'
                : 'Your order has been submitted successfully.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: darkText),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              snapshot.currentStatus,
              style: const TextStyle(
                color: rose,
                fontWeight: FontWeight.w800,
                fontSize: 11,
              ),
            ),
          ),
          if (rejected && (snapshot.rejectionReason ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Reason: ${snapshot.rejectionReason}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, color: darkText),
            ),
          ],
        ],
      ),
    );
  }

  Widget _referenceCard(BuildContext context) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'YOUR ORDER REFERENCE',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.5,
              color: muted,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(child: Text(reference, style: heading(19))),
              IconButton(
                tooltip: 'Copy order reference',
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: reference));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Order reference copied')),
                  );
                },
                icon: const Icon(Icons.copy_outlined, color: rose),
              ),
            ],
          ),
          const Text(
            'Keep this reference for your order enquiries.',
            style: TextStyle(fontSize: 11, color: muted),
          ),
        ],
      ),
    );
  }

  Widget _orderDetailsCard(BuildContext context) {
    final date = draft.requiredDate ?? submittedAt;
    final formattedDate = MaterialLocalizations.of(context)
        .formatMediumDate(date);
    final isPreorder = draft.orderType == 'preorder';

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order details', style: heading(16)),
          const SizedBox(height: 13),
          _detailRow('Customer', draft.customerName),
          _detailRow('Contact', draft.customerPhone),
          _detailRow('Order type', _orderTypeLabel),
          _detailRow('Fulfilment', _fulfilmentLabel),
          _detailRow(
            isPreorder ? 'Required date' : 'Order date',
            formattedDate,
          ),
          if (draft.fulfilmentMethod == 'delivery' &&
              (draft.deliveryAddress ?? '').isNotEmpty)
            _detailRow('Delivery address', draft.deliveryAddress!),
          _detailRow('Payment', draft.paymentMethod ?? 'Not selected'),
        ],
      ),
    );
  }

  Widget _itemsCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your order', style: heading(16)),
          const SizedBox(height: 10),
          for (final item in items) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'RM${item.unitPrice.toStringAsFixed(2)} × ${item.quantity}',
                        style: const TextStyle(fontSize: 11, color: muted),
                      ),
                    ],
                  ),
                ),
                Text(
                  'RM${item.lineTotal.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          const Divider(color: line),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total paid / payable',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                'RM${draft.totalAmount.toStringAsFixed(2)}',
                style: heading(19),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _trackingCard(OrderTrackingSnapshot snapshot) {
    final statuses = snapshot.currentStatus == 'Rejected'
        ? ['Order Received', 'Rejected']
        : <String>[
            'Order Received',
            if (draft.paymentMethod == 'QR Payment')
              'Awaiting Payment Confirmation',
            'Order Confirmed',
            'Preparing Order',
            draft.fulfilmentMethod == 'delivery'
                ? 'Out for Delivery'
                : 'Ready for Pickup',
            'Completed',
          ];

    if (!statuses.contains(snapshot.currentStatus)) {
      statuses.insert(1, snapshot.currentStatus);
    }

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Order tracking', style: heading(17)),
          const SizedBox(height: 5),
          const Text(
            'Follow your order as it is prepared with love.',
            style: TextStyle(fontSize: 11, color: muted),
          ),
          const SizedBox(height: 17),
          for (var i = 0; i < statuses.length; i++)
            _TrackingStep(
              status: statuses[i],
              isCurrent: statuses[i] == snapshot.currentStatus,
              isCompleted:
                  snapshot.events.any((event) => event.status == statuses[i]) &&
                  statuses[i] != snapshot.currentStatus,
              isLast: i == statuses.length - 1,
              event: _eventFor(snapshot, statuses[i]),
            ),
        ],
      ),
    );
  }

  OrderTrackingEvent? _eventFor(OrderTrackingSnapshot snapshot, String status) {
    for (final event in snapshot.events) {
      if (event.status == status) return event;
    }
    return null;
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: const TextStyle(fontSize: 11, color: muted),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

class _TrackingStep extends StatelessWidget {
  const _TrackingStep({
    required this.status,
    required this.isCurrent,
    required this.isCompleted,
    required this.isLast,
    required this.event,
  });

  final String status;
  final bool isCurrent;
  final bool isCompleted;
  final bool isLast;
  final OrderTrackingEvent? event;

  @override
  Widget build(BuildContext context) {
    final color = isCurrent
        ? rose
        : isCompleted
        ? greenText
        : muted;

    String? timeLabel;
    if (event != null) {
      final date = MaterialLocalizations.of(context)
          .formatMediumDate(event!.occurredAt);
      final time = TimeOfDay.fromDateTime(event!.occurredAt).format(context);
      timeLabel = '$date · $time';
    } else if (isCurrent) {
      timeLabel = 'Current status';
    } else {
      timeLabel = 'Pending';
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              width: 25,
              height: 25,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isCompleted
                    ? const Color(0xFFEAF5ED)
                    : isCurrent
                    ? pink
                    : Colors.white,
                border: Border.all(color: color, width: 1.4),
              ),
              child: Icon(
                isCompleted
                    ? Icons.check
                    : isCurrent
                    ? Icons.circle
                    : Icons.circle_outlined,
                size: isCurrent ? 10 : 15,
                color: color,
              ),
            ),
            if (!isLast)
              Container(
                height: 29,
                width: 2,
                color: isCompleted ? green : line,
              ),
          ],
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 3, bottom: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isCurrent || isCompleted
                        ? FontWeight.w800
                        : FontWeight.w500,
                    color: color,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  timeLabel,
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
              ],
            ),
          ),
        ),
        if (isCurrent)
          const Text(
            'CURRENT',
            style: TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: rose,
            ),
          ),
      ],
    );
  }
}

/// Help and policy (UI-13).
class HelpPolicyScreen extends StatelessWidget {
  const HelpPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const AppPage(
      title: 'Help and Policy',
      showBack: true,
      child: Padding(padding: EdgeInsets.all(20), child: Text(policyText)),
    );
  }
}
