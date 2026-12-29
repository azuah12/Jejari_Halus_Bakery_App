import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';
import 'package:src/checkout/review_screen.dart';
import 'package:src/checkout/info_screens.dart';
import 'package:src/models/order_draft.dart';
import 'package:src/models/payment_receipt.dart';
import 'package:src/owner/owner_home.dart';
import 'package:src/owner/owner_store.dart';
import 'package:src/services/in_memory_owner_order_submission_service.dart';
import 'package:src/services/order_submission_service.dart';

import 'helpers/fake_auth_service.dart';

void main() {
  group('InMemoryOwnerOrderSubmissionService', () {
    late ProductStore productStore;
    late OwnerStore ownerStore;
    late InMemoryOwnerOrderSubmissionService service;

    setUp(() {
      productStore = ProductStore.sample();
      ownerStore = OwnerStore([]);
      service = InMemoryOwnerOrderSubmissionService(
        ownerStore: ownerStore,
        productStore: productStore,
      );
    });

    test(
      'submits COD order with product names, quantities and received status',
      () async {
        var notifications = 0;
        ownerStore.addListener(() => notifications++);

        final reference = await service.submit(
          OrderSubmissionRequest(
            draft: const OrderDraft(
              customerName: 'Nadia Baker',
              customerPhone: '012-345 6789',
              orderType: 'immediate',
              fulfilmentMethod: 'pickup',
              totalAmount: 116,
              paymentMethod: 'Cash on Delivery',
            ),
            itemQuantities: const {'1': 1, '3': 2},
          ),
        );

        final order = ownerStore.orders.single;
        expect(order.reference, reference);
        expect(order.customer, 'Nadia Baker');
        expect(order.phone, '012-345 6789');
        expect(order.items, {
          'Strawberry Cloud Cake': 1,
          'Vanilla Cupcake Box (6)': 2,
        });
        expect(order.total, 116);
        expect(order.isPreorder, isFalse);
        expect(order.isDelivery, isFalse);
        expect(order.isQr, isFalse);
        expect(order.status, Status.received);
        expect(order.history, hasLength(1));
        expect(ownerStore.notifications, isEmpty);
        expect(notifications, 1);
      },
    );

    test(
      'submits QR preorder and preserves available local receipt metadata',
      () async {
        final requiredDate = DateTime(2030, 5, 12);
        const receipt = PaymentReceipt(
          path: '/local/receipt.PNG',
          fileName: 'receipt.PNG',
          mimeType: 'image/png',
          sizeBytes: 2048,
        );

        await service.submit(
          OrderSubmissionRequest(
            draft: OrderDraft(
              customerName: 'Nadia Baker',
              customerPhone: '012-345 6789',
              orderType: 'preorder',
              fulfilmentMethod: 'delivery',
              deliveryAddress: '12 Bakery Lane',
              requiredDate: requiredDate,
              totalAmount: 75,
              paymentMethod: 'QR Payment',
              paymentReceipt: receipt,
            ),
            itemQuantities: const {'2': 1},
          ),
        );

        final order = ownerStore.orders.single;
        expect(order.items, {'Chocolate Fudge Cake': 1});
        expect(order.requiredDate, requiredDate);
        expect(order.deliveryAddress, '12 Bakery Lane');
        expect(order.isPreorder, isTrue);
        expect(order.isDelivery, isTrue);
        expect(order.isQr, isTrue);
        expect(order.receiptFileName, 'receipt.PNG');
        expect(order.status, Status.received);
        expect(order.paymentReference, isEmpty);
      },
    );

    test('generates unique references for multiple orders', () async {
      final first = await service.submit(_request());
      final second = await service.submit(_request());

      expect(first, isNot(second));
      expect(
        ownerStore.orders.map((order) => order.reference).toSet(),
        hasLength(2),
      );
    });

    testWidgets('notifies an already open OwnerHome when an order arrives', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: OwnerHome(store: ownerStore, authService: FakeAuthService()),
        ),
      );
      expect(find.text('01'), findsNothing);

      await service.submit(_request());
      await tester.pump();
      expect(find.text('01'), findsOneWidget);

      await tester.tap(find.text('Orders').last);
      await tester.pumpAndSettle();
      expect(find.text(ownerStore.orders.single.reference), findsOneWidget);
    });

    testWidgets('failed submission keeps the cart and review details', (
      tester,
    ) async {
      final failingStore = _FailingOwnerStore();
      final failingService = InMemoryOwnerOrderSubmissionService(
        ownerStore: failingStore,
        productStore: productStore,
      );
      final cart = Cart()..add(productStore.products.first);
      await tester.pumpWidget(
        MaterialApp(
          home: ReviewScreen(
            draft: const OrderDraft(
              customerName: 'Nadia Baker',
              customerPhone: '012-345 6789',
              orderType: 'immediate',
              fulfilmentMethod: 'pickup',
              totalAmount: 68,
              paymentMethod: 'Cash on Delivery',
            ),
            cart: cart,
            store: productStore,
            submissionService: failingService,
          ),
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Minimal'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Minimal'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit order'));
      await tester.pumpAndSettle();

      expect(cart.count, 1);
      expect(find.text('Nadia Baker · 012-345 6789'), findsOneWidget);
      expect(find.byType(ReviewScreen), findsOneWidget);
      expect(find.byType(ConfirmationScreen), findsNothing);
    });
  });
}

OrderSubmissionRequest _request() => OrderSubmissionRequest(
  draft: const OrderDraft(
    customerName: 'Customer',
    customerPhone: '0123456789',
    orderType: 'immediate',
    fulfilmentMethod: 'pickup',
    totalAmount: 68,
    paymentMethod: 'Cash on Delivery',
  ),
  itemQuantities: const {'1': 1},
);

class _FailingOwnerStore extends OwnerStore {
  _FailingOwnerStore() : super([]);

  @override
  void addSubmittedOrder(Order order) => throw StateError('injected failure');
}
