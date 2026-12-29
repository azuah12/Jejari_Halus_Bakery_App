import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/checkout/cart_screen.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';
import 'package:src/main.dart';
import 'package:src/owner/owner_store.dart';
import 'package:src/screens/catalogue_screen.dart';
import 'package:src/screens/find_my_treat_screen.dart';
import 'package:src/screens/notifications_screen.dart';
import 'package:src/services/notification_service.dart';
import 'package:src/services/in_memory_owner_order_submission_service.dart';
import 'package:src/services/product_catalogue_sync_service.dart';
import 'package:src/services/owner_order_notification_sync_service.dart';

import 'helpers/fake_auth_service.dart';

class _MemoryNotificationPreferences implements NotificationPreferences {
  final Map<String, String> _values = {};

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<bool> setString(String key, String value) async {
    _values[key] = value;
    return true;
  }
}

NotificationService _notificationService() => LocalNotificationService(
  preferences: _MemoryNotificationPreferences(),
  demoNotifications: const [],
);

InMemoryOwnerOrderSubmissionService _submissionService(
  OwnerStore ownerStore,
  ProductStore store,
) => InMemoryOwnerOrderSubmissionService(
  ownerStore: ownerStore,
  productStore: store,
);

ProductCatalogueSyncService _catalogueSyncService(
  OwnerStore ownerStore,
  ProductStore store,
) => ProductCatalogueSyncService(ownerStore: ownerStore, productStore: store);

Future<void> _openHome(
  WidgetTester tester, {
  required ProductStore store,
  required Cart cart,
  String orderType = 'immediate',
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final ownerStore = OwnerStore.sample(DateTime.now());
  final notificationService = _notificationService();
  await tester.pumpWidget(
    CrumbTechApp(
      store: store,
      cart: cart,
      ownerStore: ownerStore,
      notificationService: notificationService,
      submissionService: _submissionService(ownerStore, store),
      catalogueSyncService: _catalogueSyncService(ownerStore, store),
      ownerOrderNotificationSyncService: OwnerOrderNotificationSyncService(
        ownerStore: ownerStore,
        notificationService: notificationService,
      ),
      authService: FakeAuthService(),
    ),
  );
  if (orderType == 'preorder') {
    await tester.ensureVisible(find.text('Advance Preorder'));
    await tester.tap(find.text('Advance Preorder'));
  }
  await tester.ensureVisible(find.text('Continue'));
  await tester.tap(find.text('Continue'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('CrumbTech displays the order type selection screen', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final ownerStore = OwnerStore.sample(DateTime.now());
    final store = ProductStore.sample();
    final notificationService = _notificationService();
    await tester.pumpWidget(
      CrumbTechApp(
        store: store,
        cart: Cart(),
        ownerStore: ownerStore,
        notificationService: notificationService,
        submissionService: _submissionService(ownerStore, store),
        catalogueSyncService: _catalogueSyncService(ownerStore, store),
        ownerOrderNotificationSyncService: OwnerOrderNotificationSyncService(
          ownerStore: ownerStore,
          notificationService: notificationService,
        ),
        authService: FakeAuthService(),
      ),
    );

    expect(find.text('How shall we make your day?'), findsOneWidget);
    expect(find.text('Immediate Order'), findsOneWidget);
    expect(find.text('Advance Preorder'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('Immediate Order continues to Home with shared store and cart', (
    WidgetTester tester,
  ) async {
    final store = ProductStore.sample();
    final cart = Cart();
    cart.add(store.products.first);

    await _openHome(tester, store: store, cart: cart);

    final home = tester.widget<HomeScreen>(find.byType(HomeScreen));
    expect(home.orderType, 'immediate');
    expect(identical(home.store, store), isTrue);
    expect(identical(home.cart, cart), isTrue);
  });

  testWidgets('Advance Preorder continues to Home with selected order type', (
    WidgetTester tester,
  ) async {
    final store = ProductStore.sample();
    final cart = Cart();

    await _openHome(tester, store: store, cart: cart, orderType: 'preorder');

    final home = tester.widget<HomeScreen>(find.byType(HomeScreen));
    expect(home.orderType, 'preorder');
    expect(identical(home.store, store), isTrue);
    expect(identical(home.cart, cart), isTrue);
  });

  testWidgets('Home bottom navigation opens Catalogue with shared data', (
    WidgetTester tester,
  ) async {
    final store = ProductStore.sample();
    final cart = Cart();
    await _openHome(tester, store: store, cart: cart, orderType: 'preorder');

    await tester.tap(find.text('Catalogue').last);
    await tester.pumpAndSettle();

    final catalogue = tester.widget<CatalogueScreen>(
      find.byType(CatalogueScreen),
    );
    expect(identical(catalogue.store, store), isTrue);
    expect(identical(catalogue.cart, cart), isTrue);
    expect(catalogue.orderType, 'preorder');
  });

  testWidgets('Home search, category chips and See all open Catalogue', (
    WidgetTester tester,
  ) async {
    final store = ProductStore.sample();
    final cart = Cart();
    await _openHome(tester, store: store, cart: cart, orderType: 'preorder');

    await tester.tap(find.byType(TextField).first);
    await tester.pumpAndSettle();
    expect(find.byType(CatalogueScreen), findsOneWidget);
    expect(
      tester.widget<CatalogueScreen>(find.byType(CatalogueScreen)).orderType,
      'preorder',
    );
    Navigator.of(tester.element(find.byType(CatalogueScreen))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Cakes').first,
      180,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('Cakes').first);
    await tester.pumpAndSettle();
    expect(find.byType(CatalogueScreen), findsOneWidget);
    expect(
      tester
          .widget<CatalogueScreen>(find.byType(CatalogueScreen))
          .initialFilter,
      1,
    );
    Navigator.of(tester.element(find.byType(CatalogueScreen))).pop();
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('See all'),
      180,
      scrollable: find
          .descendant(
            of: find.byType(HomeScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(find.text('See all'));
    await tester.pumpAndSettle();
    expect(find.byType(CatalogueScreen), findsOneWidget);
    expect(
      tester.widget<CatalogueScreen>(find.byType(CatalogueScreen)).orderType,
      'preorder',
    );
  });

  testWidgets('Home opens Cart with the shared cart, store and order type', (
    WidgetTester tester,
  ) async {
    final store = ProductStore.sample();
    final cart = Cart()..add(store.products.first);
    await _openHome(tester, store: store, cart: cart, orderType: 'preorder');

    await tester.tap(find.text('My Cart (1)'));
    await tester.pumpAndSettle();

    final cartScreen = tester.widget<CartScreen>(find.byType(CartScreen));
    expect(identical(cartScreen.store, store), isTrue);
    expect(identical(cartScreen.cart, cart), isTrue);
    expect(cartScreen.orderType, 'preorder');
    expect(find.text('Strawberry Cloud Cake'), findsOneWidget);
  });

  testWidgets(
    'Something Special opens Find My Treat and browses shared catalogue',
    (WidgetTester tester) async {
      final store = ProductStore.sample();
      final cart = Cart();
      await _openHome(tester, store: store, cart: cart, orderType: 'preorder');

      final specialTile = find.widgetWithText(ListTile, 'Something Special?');
      await tester.scrollUntilVisible(
        specialTile,
        180,
        scrollable: find
            .descendant(
              of: find.byType(HomeScreen),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.ensureVisible(specialTile);
      await tester.pumpAndSettle();
      await tester.tap(specialTile);
      await tester.pumpAndSettle();
      final findTreat = tester.widget<FindMyTreatScreen>(
        find.byType(FindMyTreatScreen),
      );
      expect(identical(findTreat.store, store), isTrue);

      await tester.tap(find.text('Birthday'));
      await tester.enterText(find.byType(TextField).at(0), '70');
      await tester.enterText(find.byType(TextField).at(1), 'berries and cream');
      await tester.tap(find.widgetWithText(FilledButton, 'Find My Treat'));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Browse the full catalogue'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Browse the full catalogue'));
      await tester.pumpAndSettle();

      final catalogue = tester.widget<CatalogueScreen>(
        find.byType(CatalogueScreen),
      );
      expect(identical(catalogue.store, store), isTrue);
      expect(identical(catalogue.cart, cart), isTrue);
      expect(catalogue.orderType, 'preorder');
    },
  );

  testWidgets(
    'Home and Catalogue open Notifications using the shared service',
    (WidgetTester tester) async {
      final store = ProductStore.sample();
      final cart = Cart();
      final service = _notificationService();
      final ownerStore = OwnerStore.sample(DateTime.now());
      await tester.pumpWidget(
        CrumbTechApp(
          store: store,
          cart: cart,
          ownerStore: ownerStore,
          notificationService: service,
          submissionService: _submissionService(ownerStore, store),
          catalogueSyncService: _catalogueSyncService(ownerStore, store),
          ownerOrderNotificationSyncService: OwnerOrderNotificationSyncService(
            ownerStore: ownerStore,
            notificationService: service,
          ),
          authService: FakeAuthService(),
        ),
      );
      await tester.ensureVisible(find.text('Continue'));
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);
      expect(
        identical(
          tester
              .widget<NotificationsScreen>(find.byType(NotificationsScreen))
              .service,
          service,
        ),
        isTrue,
      );

      Navigator.of(tester.element(find.byType(NotificationsScreen))).pop();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Catalogue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Notifications'));
      await tester.pumpAndSettle();
      expect(find.byType(NotificationsScreen), findsOneWidget);
    },
  );

  testWidgets(
    'Catalogue tabs return Home and open Cart without stacking tabs',
    (WidgetTester tester) async {
      final store = ProductStore.sample();
      final cart = Cart();
      await _openHome(tester, store: store, cart: cart, orderType: 'preorder');
      await tester.tap(find.text('Catalogue'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(CatalogueScreen), findsNothing);

      await tester.tap(find.text('Catalogue'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Cart'));
      await tester.pumpAndSettle();
      final cartScreen = tester.widget<CartScreen>(find.byType(CartScreen));
      expect(cartScreen.orderType, 'preorder');

      await tester.tap(find.text('Home').last);
      await tester.pumpAndSettle();

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(CatalogueScreen), findsNothing);
      expect(find.byType(CartScreen), findsNothing);
    },
  );
}
