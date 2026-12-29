import '../data/product_store.dart';
import '../owner/owner_store.dart' as owner;
import 'order_submission_service.dart';

import 'package:flutter/foundation.dart';

/// In-memory bridge from customer checkout to the existing owner dashboard.
/// Orders added here are not saved remotely or across application restarts.
class InMemoryOwnerOrderSubmissionService
    implements OrderSubmissionService, OrderTrackingSource {
  InMemoryOwnerOrderSubmissionService({
    required this.ownerStore,
    required this.productStore,
  });

  final owner.OwnerStore ownerStore;
  final ProductStore productStore;
  int _referenceSequence = 0;

  @override
  Listenable get trackingListenable => ownerStore;

  @override
  OrderTrackingSnapshot? trackingFor(String reference) {
    final matchingOrders = ownerStore.orders.where(
      (order) => order.reference == reference,
    );

    if (matchingOrders.isEmpty) return null;

    final order = matchingOrders.first;

    return OrderTrackingSnapshot(
      currentStatus: order.status,
      events: order.history
          .map(
            (event) =>
                OrderTrackingEvent(status: event.label, occurredAt: event.time),
          )
          .toList(),
      rejectionReason: order.rejectionReason.isEmpty
          ? null
          : order.rejectionReason,
    );
  }

  @override
  Future<String> submit(OrderSubmissionRequest request) {
    final draft = request.draft;
    if (request.itemQuantities.isEmpty ||
        request.itemQuantities.values.any((quantity) => quantity <= 0)) {
      throw StateError('The order must contain valid product quantities.');
    }

    final items = <String, int>{};
    for (final entry in request.itemQuantities.entries) {
      final product = productStore.byId(entry.key);
      if (product == null || !product.isAvailable) {
        throw StateError('A selected product is no longer available.');
      }
      items.update(
        product.name,
        (quantity) => quantity + entry.value,
        ifAbsent: () => entry.value,
      );
    }

    final paymentMethod = draft.paymentMethod;
    if (paymentMethod != 'QR Payment' && paymentMethod != 'Cash on Delivery') {
      throw StateError('The order payment method is invalid.');
    }
    if (!draft.totalAmount.isFinite || draft.totalAmount <= 0) {
      throw StateError('The order total is invalid.');
    }

    final reference = _newReference();
    final submittedOrder = owner.Order(
      reference: reference,
      customer: draft.customerName,
      phone: draft.customerPhone,
      items: items,
      total: draft.totalAmount,
      requiredDate: draft.requiredDate ?? DateTime.now(),
      isPreorder: draft.orderType == 'preorder',
      isDelivery: draft.fulfilmentMethod == 'delivery',
      deliveryAddress: draft.deliveryAddress,
      isQr: paymentMethod == 'QR Payment',
      status: owner.Status.received,
      // Keep the local filename for the owner-side receipt review model. The
      // receipt itself is not uploaded or represented as remotely verified.
      receiptFileName: draft.paymentReceipt?.fileName ?? '',
      paymentReference: '',
      packaging: request.packaging,
    );

    ownerStore.addSubmittedOrder(submittedOrder);
    return Future.value(reference);
  }

  String _newReference() {
    final base = DateTime.now().microsecondsSinceEpoch;
    var reference = 'JH-$base';
    while (ownerStore.orders.any((order) => order.reference == reference)) {
      _referenceSequence++;
      reference = 'JH-$base-$_referenceSequence';
    }
    return reference;
  }
}
