import 'package:flutter/foundation.dart';

import '../data/product_store.dart';
import '../owner/owner_store.dart' as owner;
import 'firestore_order_repository.dart';
import 'order_submission_service.dart';

class FirestoreOwnerOrderSubmissionService
    implements OrderSubmissionService, OrderTrackingSource {
  FirestoreOwnerOrderSubmissionService({
    required this.repository,
    required this.ownerStore,
    required this.productStore,
  });

  final FirestoreOrderRepository repository;
  final owner.OwnerStore ownerStore;
  final ProductStore productStore;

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
            (event) => OrderTrackingEvent(
              status: event.label,
              occurredAt: event.time,
            ),
          )
          .toList(),
      rejectionReason: order.rejectionReason.isEmpty
          ? null
          : order.rejectionReason,
    );
  }

  @override
  Future<String> submit(OrderSubmissionRequest request) async {
    final draft = request.draft;

    // Prepare the local owner order items.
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

    final submittedAt = DateTime.now();

    // Save to Firestore first.
    final reference = await repository.submitCustomerOrder(
      request: request,
      productStore: productStore,
    );

    // Only update the local owner dashboard after Firestore succeeds.
    final submittedOrder = owner.Order(
      reference: reference,
      customer: draft.customerName,
      phone: draft.customerPhone,
      items: items,
      total: draft.totalAmount,
      requiredDate: draft.requiredDate ?? submittedAt,
      isPreorder: draft.orderType == 'preorder',
      isDelivery: draft.fulfilmentMethod == 'delivery',
      deliveryAddress: draft.deliveryAddress,
      isQr: draft.paymentMethod == 'QR Payment',
      status: owner.Status.received,
      receiptFileName: draft.paymentReceipt?.fileName ?? '',
      paymentReference: '',
      paidAmount: null,
      receiptStatus: owner.ReceiptStatus.pending,
      packaging: request.packaging,
      createdAt: submittedAt,
    );

    ownerStore.addSubmittedOrder(submittedOrder);

    return reference;
  }
}
