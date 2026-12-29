import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/checkout/review_screen.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';
import 'package:src/models/order_draft.dart';
import 'package:src/models/payment_receipt.dart';
import 'package:src/screens/payment_methods_screen.dart';

void main() {
  group('payment receipt validation', () {
    test('accepts JPG, JPEG, and PNG extensions case-insensitively', () {
      for (final fileName in ['receipt.JPG', 'receipt.JPEG', 'receipt.PnG']) {
        expect(
          PaymentReceipt.validationError(
            fileName: fileName,
            mimeType: fileName.toLowerCase().endsWith('png')
                ? 'image/png'
                : 'image/jpeg',
            sizeBytes: 5000000,
          ),
          isNull,
        );
      }
    });

    test('rejects MIME types that do not match the extension', () {
      expect(
        PaymentReceipt.validationError(
          fileName: 'receipt.jpg',
          mimeType: 'image/png',
          sizeBytes: 100,
        ),
        isNotNull,
      );
      expect(
        PaymentReceipt.validationError(
          fileName: 'receipt.png',
          mimeType: 'image/jpeg',
          sizeBytes: 100,
        ),
        isNotNull,
      );
    });

    test('accepts an allowed extension when MIME type is unavailable', () {
      expect(
        PaymentReceipt.validationError(
          fileName: 'receipt.jpeg',
          sizeBytes: 100,
        ),
        isNull,
      );
    });

    test('accepts exactly 5,000,000 bytes and rejects one byte more', () {
      expect(PaymentReceipt.maxSizeBytes, 5000000);
      expect(
        PaymentReceipt.validationError(
          fileName: 'receipt.jpg',
          sizeBytes: 5000000,
        ),
        isNull,
      );
      expect(
        PaymentReceipt.validationError(
          fileName: 'receipt.jpg',
          sizeBytes: 5000001,
        ),
        contains('5 MB'),
      );
    });

    test('rejects unsupported types and files over 5 MB', () {
      expect(
        PaymentReceipt.validationError(fileName: 'receipt.pdf', sizeBytes: 100),
        contains('JPG and PNG'),
      );
      expect(
        PaymentReceipt.validationError(
          fileName: 'receipt.png',
          mimeType: 'image/png',
          sizeBytes: PaymentReceipt.maxSizeBytes + 1,
        ),
        contains('5 MB'),
      );
    });
  });

  group('payment method screen', () {
    OrderDraft draft({
      required String fulfilmentMethod,
      DateTime? requiredDate,
    }) => OrderDraft(
      customerName: 'Aina Lee',
      customerPhone: '012-345 6789',
      orderType: 'preorder',
      fulfilmentMethod: fulfilmentMethod,
      requiredDate: requiredDate,
      totalAmount: 68,
    );

    testWidgets('shows pickup date as a full date', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: PaymentMethodsScreen(
            orderDraft: draft(
              fulfilmentMethod: 'pickup',
              requiredDate: DateTime(2026, 10, 18),
            ),
            onContinue: ({required paymentMethod, receipt}) {},
          ),
        ),
      );

      expect(find.text('Pickup Date'), findsOneWidget);
      expect(find.text('Sunday, October 18, 2026'), findsOneWidget);
    });

    for (final fulfilment in ['pickup', 'delivery']) {
      final collection = fulfilment == 'pickup' ? 'pickup' : 'delivery';
      testWidgets('shows Cash on Delivery instructions for $fulfilment', (
        tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            home: PaymentMethodsScreen(
              orderDraft: draft(fulfilmentMethod: fulfilment),
              onContinue: ({required paymentMethod, receipt}) {},
            ),
          ),
        );
        await tester.tap(find.text('Cash on Delivery'));
        await tester.pump();

        expect(
          find.text(
            'Please prepare the exact amount. Payment will be collected upon $collection.',
          ),
          findsOneWidget,
        );
        expect(find.text('No receipt upload is required.'), findsOneWidget);

        await tester.tap(find.byIcon(Icons.help_outline));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Payment will be collected upon $collection.'),
          findsNWidgets(2),
        );
        expect(
          find.textContaining('No receipt upload is required.'),
          findsNWidgets(2),
        );
      });
    }

    testWidgets('disables Review Order while receipt picker is active', (
      tester,
    ) async {
      const channel = MethodChannel('plugins.flutter.io/image_picker');
      final pickerResult = Completer<Object?>();
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        (_) => pickerResult.future,
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          channel,
          null,
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          home: PaymentMethodsScreen(
            orderDraft: draft(fulfilmentMethod: 'pickup'),
            onContinue: ({required paymentMethod, receipt}) {},
          ),
        ),
      );
      await tester.ensureVisible(find.text('Choose Receipt'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose Receipt'));
      await tester.pump();

      ElevatedButton reviewButton() => tester.widget<ElevatedButton>(
        find.widgetWithText(ElevatedButton, 'Review Order'),
      );
      expect(reviewButton().onPressed, isNull);

      pickerResult.complete(null);
      await tester.pumpAndSettle();
      expect(reviewButton().onPressed, isNotNull);
    });
  });

  testWidgets('QR payment requires a locally valid receipt', (tester) async {
    var continued = false;
    final draft = OrderDraft(
      customerName: 'Aina Lee',
      customerPhone: '012-345 6789',
      orderType: 'immediate',
      fulfilmentMethod: 'pickup',
      totalAmount: 68,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: PaymentMethodsScreen(
          orderDraft: draft,
          onContinue: ({required paymentMethod, receipt}) {
            continued = true;
          },
        ),
      ),
    );
    await tester.tap(find.text('Review Order'));
    await tester.pump();

    expect(
      find.text('Please upload your payment receipt first.'),
      findsOneWidget,
    );
    expect(continued, isFalse);
  });

  testWidgets(
    'unconfigured submission says not submitted and preserves cart and details',
    (tester) async {
      final store = ProductStore.sample();
      final cart = Cart()..add(store.byId('1')!);
      final draft = OrderDraft(
        customerName: 'Aina Lee',
        customerPhone: '012-345 6789',
        orderType: 'immediate',
        fulfilmentMethod: 'pickup',
        totalAmount: 68.004,
        paymentMethod: 'Cash on Delivery',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: ReviewScreen(draft: draft, cart: cart, store: store),
        ),
      );
      const policy =
          'Submitted orders cannot be cancelled or modified through the app.';
      await chooseMinimal(tester);
      await tester.scrollUntilVisible(
        find.text(policy),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(policy), findsOneWidget);
      await tester.tap(find.text('Submit order'));
      await tester.pumpAndSettle();

      expect(find.textContaining('NOT been submitted'), findsOneWidget);
      expect(find.textContaining('order total is invalid'), findsNothing);
      expect(find.textContaining('Aina Lee'), findsOneWidget);
      expect(cart.count, 1);
      expect(find.text('Order received'), findsNothing);
    },
  );
}

Future<void> chooseMinimal(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Minimal'),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
  await tester.tap(find.text('Minimal'));
  await tester.pumpAndSettle();
}
