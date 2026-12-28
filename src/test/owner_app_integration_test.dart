import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';
import 'package:src/main.dart';
import 'package:src/owner/owner_home.dart';
import 'package:src/owner/owner_screens.dart';
import 'package:src/owner/owner_store.dart';
import 'package:src/screens/order_type_screen.dart';
import 'package:src/services/notification_service.dart';
import 'package:src/services/in_memory_owner_order_submission_service.dart';
import 'package:src/services/product_catalogue_sync_service.dart';
import 'package:src/services/owner_order_notification_sync_service.dart';
import 'helpers/fake_auth_service.dart';

class _MemoryNotificationPreferences implements NotificationPreferences {
  final Map<String, String> values = {};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<bool> setString(String key, String value) async {
    values[key] = value;
    return true;
  }
}

NotificationService _notificationService() => LocalNotificationService(
  preferences: _MemoryNotificationPreferences(),
  demoNotifications: const [],
);

CrumbTechApp _app(
  OwnerStore ownerStore, {
  FakeAuthService? authService,
}) {
  final store = ProductStore.sample();
  final notificationService = _notificationService();

  return CrumbTechApp(
    store: store,
    cart: Cart(),
    ownerStore: ownerStore,
    notificationService: notificationService,
    submissionService: InMemoryOwnerOrderSubmissionService(
      ownerStore: ownerStore,
      productStore: store,
    ),
    catalogueSyncService: ProductCatalogueSyncService(
      ownerStore: ownerStore,
      productStore: store,
    ),
    ownerOrderNotificationSyncService: OwnerOrderNotificationSyncService(
      ownerStore: ownerStore,
      notificationService: notificationService,
    ),
    authService: authService ?? FakeAuthService(),
  );
}

void _setPhoneViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(700, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<void> _openOwnerSignIn(
  WidgetTester tester,
  OwnerStore ownerStore, {
  FakeAuthService? authService,
}) async {
  _setPhoneViewport(tester);

  await tester.pumpWidget(
    _app(ownerStore, authService: authService),
  );

  await tester.ensureVisible(find.text('Bakery Owner? Sign In'));
  await tester.tap(find.text('Bakery Owner? Sign In'));
  await tester.pumpAndSettle();
}

Future<void> _signIn(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), 'owner@demo.local');
  await tester.enterText(find.byType(TextField).at(1), 'demo1234');
  await tester.tap(find.text('Sign In'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('owner sign-in link opens sign-in with the shared OwnerStore', (
    tester,
  ) async {
    final ownerStore = OwnerStore.sample(DateTime.now());
    await _openOwnerSignIn(tester, ownerStore);

    expect(find.byType(OwnerSignInScreen), findsOneWidget);
    expect(
      identical(
        tester.widget<OwnerSignInScreen>(
          find.byType(OwnerSignInScreen),
        ).store,
        ownerStore,
      ),
      isTrue,
    );
  });

  testWidgets('invalid owner credentials show the existing error', (
    tester,
  ) async {
    final ownerStore = OwnerStore.sample(DateTime.now());

    await _openOwnerSignIn(
      tester,
      ownerStore,
      authService: FakeAuthService(allowOwnerSignIn: false),
    );

    await tester.enterText(
      find.byType(TextField).at(0),
      'owner@demo.local',
    );
    await tester.enterText(
      find.byType(TextField).at(1),
      'incorrect',
    );

    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();

    expect(find.byType(OwnerSignInScreen), findsOneWidget);
    expect(
      find.text('Email or password is incorrect.'),
      findsOneWidget,
    );
  });

  testWidgets('valid demo credentials open OwnerHome with the same store', (
    tester,
  ) async {
    final ownerStore = OwnerStore.sample(DateTime.now());
    await _openOwnerSignIn(tester, ownerStore);
    await _signIn(tester);

    expect(find.byType(OwnerHome), findsOneWidget);
    expect(
      identical(
        tester.widget<OwnerHome>(find.byType(OwnerHome)).store,
        ownerStore,
      ),
      isTrue,
    );
    expect(find.text('Dashboard'), findsOneWidget);
  });

  testWidgets('OwnerHome dashboard tabs and More destinations are accessible', (
    tester,
  ) async {
    final ownerStore = OwnerStore.sample(DateTime.now());
    await _openOwnerSignIn(tester, ownerStore);
    await _signIn(tester);

    final navigation = find.byType(NavigationBar);
    for (final tab in ['Products', 'Orders', 'More', 'Dashboard']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(
        tester.widget<NavigationBar>(navigation).selectedIndex,
        ['Dashboard', 'Products', 'Orders', 'More'].indexOf(tab),
      );
    }

    await tester.tap(find.text('More').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Daily plan'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Plan for'), findsOneWidget);
    Navigator.of(tester.element(find.textContaining('Plan for'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Payment receipt review'));
    await tester.pumpAndSettle();
    expect(find.text('Payment Receipt Review'), findsOneWidget);
    Navigator.of(tester.element(find.text('Payment Receipt Review'))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Customer view of orders'));
    await tester.pumpAndSettle();
    expect(find.text('My orders'), findsOneWidget);
  });

  testWidgets(
    'sign out returns to OwnerSignIn and customer entry remains reachable',
    (tester) async {
      final ownerStore = OwnerStore.sample(DateTime.now());
      await _openOwnerSignIn(tester, ownerStore);
      await _signIn(tester);
      await tester.tap(find.text('More').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.byType(OwnerSignInScreen), findsOneWidget);
      expect(find.byType(OrderTypeScreen, skipOffstage: false), findsOneWidget);

      Navigator.of(tester.element(find.byType(OwnerSignInScreen))).pop();
      await tester.pumpAndSettle();
      expect(find.byType(OrderTypeScreen), findsOneWidget);
      expect(find.text('How shall we make your day?'), findsOneWidget);
    },
  );
}
