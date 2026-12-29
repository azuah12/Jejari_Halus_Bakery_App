import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/checkout/cart_screen.dart';
import 'package:src/checkout/checkout_screen.dart';
import 'package:src/checkout/info_screens.dart';
import 'package:src/checkout/review_screen.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';
import 'package:src/owner/owner_store.dart';
import 'package:src/screens/catalogue_screen.dart';
import 'package:src/screens/payment_methods_screen.dart';
import 'package:src/screens/preorder_date_screen.dart';
import 'package:src/services/in_memory_owner_order_submission_service.dart';
import 'package:src/services/order_submission_service.dart';

class _SuccessfulOrderSubmission implements OrderSubmissionService {
  OrderSubmissionRequest? request;

  @override
  Future<String> submit(OrderSubmissionRequest request) async {
    this.request = request;
    return 'JH-FLOW-TEST';
  }
}

void _setPhoneViewport(
  WidgetTester tester, {
  double width = 390,
  double height = 844,
}) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('Catalogue add action updates shared Cart and Cart total', (
    tester,
  ) async {
    _setPhoneViewport(tester);
    final store = ProductStore.sample();
    final cart = Cart();
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(store: store, cart: cart),
      ),
    );

    await tester.tap(find.text('Catalogue').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add to cart').first);
    await tester.pumpAndSettle();
    expect(cart.count, 1);

    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Cart (1)'));
    await tester.pumpAndSettle();
    final cartScreen = tester.widget<CartScreen>(find.byType(CartScreen));
    expect(identical(cartScreen.cart, cart), isTrue);
    expect(identical(cartScreen.store, store), isTrue);
    expect(find.text('Strawberry Cloud Cake'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('RM68.00'), findsWidgets);
  });

  testWidgets('Immediate order opens Checkout directly from Cart', (
    tester,
  ) async {
    _setPhoneViewport(tester);
    final store = ProductStore.sample();
    final cart = Cart()..add(store.products.first);
    await tester.pumpWidget(
      MaterialApp(
        home: CartScreen(cart: cart, store: store, orderType: 'immediate'),
      ),
    );

    await tester.tap(find.text('Continue to Checkout'));
    await tester.pumpAndSettle();

    final checkout = tester.widget<CheckoutScreen>(find.byType(CheckoutScreen));
    expect(find.byType(PreorderDateScreen), findsNothing);
    expect(checkout.orderType, 'immediate');
    expect(checkout.requiredDate, isNull);
    expect(identical(checkout.store, store), isTrue);
    expect(identical(checkout.cart, cart), isTrue);
    expect(find.text('Shop pickup only'), findsOneWidget);
    expect(find.text('Bakery delivery'), findsNothing);
  });

  testWidgets('Preorder requires a valid date and passes it to Checkout', (
    tester,
  ) async {
    _setPhoneViewport(tester, width: 600, height: 1000);
    final store = ProductStore.sample();
    final cart = Cart()..add(store.products.first);
    await tester.pumpWidget(
      MaterialApp(
        home: CartScreen(cart: cart, store: store, orderType: 'preorder'),
      ),
    );

    await tester.tap(find.text('Continue to Checkout'));
    await tester.pumpAndSettle();
    final preorder = tester.widget<PreorderDateScreen>(
      find.byType(PreorderDateScreen),
    );
    expect(identical(preorder.store, store), isTrue);
    expect(identical(preorder.cart, cart), isTrue);

    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a date'), findsOneWidget);
    expect(find.byType(CheckoutScreen), findsNothing);

    final today = DateUtils.dateOnly(DateTime.now());
    final expectedDate = DateTime(today.year, today.month, today.day + 2);
    expect(
      isValidPreorderDate(
        expectedDate.subtract(const Duration(days: 1)),
        today,
      ),
      isFalse,
    );
    await tester.tap(find.text('Choose date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Continue'));
    await tester.pumpAndSettle();

    final checkout = tester.widget<CheckoutScreen>(find.byType(CheckoutScreen));
    expect(checkout.orderType, 'preorder');
    expect(checkout.requiredDate, expectedDate);
    expect(identical(checkout.store, store), isTrue);
    expect(identical(checkout.cart, cart), isTrue);

    await tester.enterText(find.byType(TextFormField).at(0), 'Test Customer');
    await tester.enterText(find.byType(TextFormField).at(1), '012-345 6789');
    await tester.tap(find.text('Continue to payment'));
    await tester.pumpAndSettle();
    final payment = tester.widget<PaymentMethodsScreen>(
      find.byType(PaymentMethodsScreen),
    );
    expect(payment.orderDraft.orderType, 'preorder');
    expect(payment.orderDraft.requiredDate, expectedDate);
    expect(payment.orderDraft.fulfilmentMethod, 'pickup');
  });

  testWidgets('Checkout, Payment, Review and successful Confirmation connect', (
    tester,
  ) async {
    _setPhoneViewport(tester, width: 600, height: 1000);
    final store = ProductStore.sample();
    final cart = Cart()..add(store.products.first);
    final submission = _SuccessfulOrderSubmission();
    await tester.pumpWidget(
      MaterialApp(
        home: CartScreen(
          cart: cart,
          store: store,
          orderType: 'immediate',
          submissionService: submission,
        ),
      ),
    );

    await tester.tap(find.text('Continue to Checkout'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Test Customer');
    await tester.enterText(find.byType(TextFormField).at(1), '012-345 6789');
    await tester.tap(find.text('Continue to payment'));
    await tester.pumpAndSettle();

    final payment = tester.widget<PaymentMethodsScreen>(
      find.byType(PaymentMethodsScreen),
    );
    expect(payment.orderDraft.orderType, 'immediate');
    expect(payment.orderDraft.fulfilmentMethod, 'pickup');
    expect(payment.orderDraft.requiredDate, isNull);
    await tester.tap(find.text('Cash on Delivery').first);
    await tester.tap(find.text('Review Order'));
    await tester.pumpAndSettle();

    final review = tester.widget<ReviewScreen>(find.byType(ReviewScreen));
    expect(review.draft.paymentMethod, 'Cash on Delivery');
    expect(review.draft.customerName, 'Test Customer');
    expect(identical(review.cart, cart), isTrue);
    expect(identical(review.store, store), isTrue);
    await chooseMinimal(tester);
    await tester.tap(find.text('Submit order'));
    await tester.pumpAndSettle();

    expect(find.byType(ConfirmationScreen), findsOneWidget);
    expect(find.text('JH-FLOW-TEST'), findsOneWidget);
    expect(submission.request?.draft.orderType, 'immediate');
    expect(cart.count, 0);
  });

  testWidgets('real in-memory submission creates an OwnerStore order', (
    tester,
  ) async {
    _setPhoneViewport(tester, width: 600, height: 1000);
    final store = ProductStore.sample();
    final cart = Cart()..add(store.products.first);
    final ownerStore = OwnerStore.sample(DateTime.now());
    final existingCount = ownerStore.orders.length;
    final submission = InMemoryOwnerOrderSubmissionService(
      ownerStore: ownerStore,
      productStore: store,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: CartScreen(
          cart: cart,
          store: store,
          orderType: 'immediate',
          submissionService: submission,
        ),
      ),
    );

    await tester.tap(find.text('Continue to Checkout'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'Test Customer');
    await tester.enterText(find.byType(TextFormField).at(1), '012-345 6789');
    await tester.tap(find.text('Continue to payment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cash on Delivery').first);
    await tester.tap(find.text('Review Order'));
    await tester.pumpAndSettle();
    await chooseMinimal(tester);
    await tester.tap(find.text('Submit order'));
    await tester.pumpAndSettle();

    expect(ownerStore.orders, hasLength(existingCount + 1));
    final order = ownerStore.orders.first;
    expect(order.customer, 'Test Customer');
    expect(order.items, {'Strawberry Cloud Cake': 1});
    expect(order.isQr, isFalse);
    expect(order.status, Status.received);
    expect(find.text(order.reference), findsOneWidget);
    expect(find.byType(ConfirmationScreen), findsOneWidget);
    expect(cart.count, 0);
  });
}

Future<void> chooseMinimal(WidgetTester tester) async {
  await tester.scrollUntilVisible(
    find.text('Minimal'),
    200,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(find.text('Minimal'));
  await tester.pumpAndSettle();
}
