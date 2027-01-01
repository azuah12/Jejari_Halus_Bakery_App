import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../data/product_store.dart';
import '../owner/owner_store.dart' as owner;
import 'order_submission_service.dart';

class FirestoreOrderRepository {
  FirestoreOrderRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  Future<String> submitCustomerOrder({
    required OrderSubmissionRequest request,
    required ProductStore productStore,
  }) async {
    // 1. Verify anonymous customer authentication.
    final user = _auth.currentUser;

    if (user == null || !user.isAnonymous) {
      throw StateError('A customer guest session is required.');
    }

    final draft = request.draft;

    // 2. Validate product quantities.
    if (request.itemQuantities.isEmpty ||
        request.itemQuantities.values.any((quantity) => quantity <= 0)) {
      throw StateError('The order must contain valid product quantities.');
    }

    // 3. Retrieve current products and calculate the order total.
    final items = <String, int>{};
    var calculatedTotal = 0.0;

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

      calculatedTotal += product.price * entry.value;
    }

    // 4. Validate customer and order details.
    if (draft.customerName.trim().isEmpty ||
        draft.customerPhone.trim().isEmpty) {
      throw StateError('Customer details are incomplete.');
    }

    if (draft.orderType != 'immediate' &&
        draft.orderType != 'preorder') {
      throw StateError('The order type is invalid.');
    }

    if (draft.fulfilmentMethod != 'pickup' &&
        draft.fulfilmentMethod != 'delivery') {
      throw StateError('The fulfilment method is invalid.');
    }

    if (draft.orderType == 'immediate' &&
        draft.fulfilmentMethod != 'pickup') {
      throw StateError('Immediate orders require shop pickup.');
    }

    if (draft.orderType == 'preorder' &&
        draft.requiredDate == null) {
      throw StateError('A preorder date is required.');
    }

    if (draft.fulfilmentMethod == 'delivery' &&
        (draft.deliveryAddress ?? '').trim().isEmpty) {
      throw StateError('The delivery address is required.');
    }

    if (!draft.totalAmount.isFinite ||
        draft.totalAmount <= 0 ||
        (draft.totalAmount * 100).round() !=
            (calculatedTotal * 100).round()) {
      throw StateError('The order total is invalid.');
    }

    // 5. Validate payment details.
    final paymentMethod = draft.paymentMethod;

    if (paymentMethod != 'QR Payment' &&
        paymentMethod != 'Cash on Delivery') {
      throw StateError('The payment method is invalid.');
    }

    if (paymentMethod == 'QR Payment' &&
        (draft.paymentReceipt == null ||
            !draft.paymentReceipt!.isLocallyValid)) {
      throw StateError('A valid payment receipt is required.');
    }

    if (request.packaging.trim().isEmpty) {
      throw StateError('Choose a packaging option.');
    }

    // 6. Generate the order reference.
    final orderDocument = _firestore.collection('orders').doc();
    final reference = 'JH-${orderDocument.id.toUpperCase()}';
    final submittedAt = DateTime.now();

    // 7. Save the order to Firestore.
    await orderDocument.set({
      'customerUid': user.uid,
      'reference': reference,
      'customer': draft.customerName.trim(),
      'phone': draft.customerPhone.trim(),
      'items': items,
      'total': draft.totalAmount,
      'requiredDate': Timestamp.fromDate(
        draft.requiredDate ?? submittedAt,
      ),
      'isPreorder': draft.orderType == 'preorder',
      'isDelivery': draft.fulfilmentMethod == 'delivery',
      'deliveryAddress': draft.fulfilmentMethod == 'delivery'
          ? draft.deliveryAddress!.trim()
          : null,
      'isQr': paymentMethod == 'QR Payment',
      'status': owner.Status.received,
      'receiptFileName': draft.paymentReceipt?.fileName ?? '',
      'paymentReference': '',
      'paidAmount': null,
      'receiptStatus': owner.ReceiptStatus.pending,
      'rejectionReason': '',
      'packaging': request.packaging,

      // The rules expect exactly one initial history event.
      'history': [
        {
          'status': owner.Status.received,
          'occurredAt': Timestamp.fromDate(submittedAt),
        },
      ],

      // Firestore server timestamps for top-level fields.
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return reference;
  }
}
