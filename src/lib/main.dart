import 'dart:async';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'services/firebase_auth_service.dart';
import 'services/firestore_product_repository.dart';
import 'firebase_options.dart';
import 'data/cart.dart';
import 'data/product_store.dart';
import 'owner/owner_store.dart' as owner;
import 'services/firestore_order_repository.dart';
import 'services/firestore_owner_order_submission_service.dart';
import 'services/notification_service.dart';
import 'services/owner_order_notification_sync_service.dart';
import 'services/order_submission_service.dart';
import 'services/product_catalogue_sync_service.dart';
import 'screens/order_type_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final authService = FirebaseAuthService();
  final productRepository = FirestoreProductRepository();

  final notificationService = await LocalNotificationService.create();
  final store = ProductStore.sample();
  final cart = Cart();
  final ownerStore = owner.OwnerStore.sample(DateTime.now());

  final catalogueSyncService = ProductCatalogueSyncService(
    ownerStore: ownerStore,
    productStore: store,
  );

  final ownerOrderNotificationSyncService = OwnerOrderNotificationSyncService(
    ownerStore: ownerStore,
    notificationService: notificationService,
  );

  final orderRepository = FirestoreOrderRepository();

  final submissionService = FirestoreOwnerOrderSubmissionService(
    repository: orderRepository,
    ownerStore: ownerStore,
    productStore: store,
  );

  runApp(
    CrumbTechApp(
      store: store,
      cart: cart,
      ownerStore: ownerStore,
      notificationService: notificationService,
      submissionService: submissionService,
      catalogueSyncService: catalogueSyncService,
      ownerOrderNotificationSyncService: ownerOrderNotificationSyncService,
      authService: authService,
      productRepository: productRepository,
    ),
  );
}

class CrumbTechApp extends StatefulWidget {
  const CrumbTechApp({
    super.key,
    required this.store,
    required this.cart,
    required this.ownerStore,
    required this.notificationService,
    required this.submissionService,
    this.catalogueSyncService,
    this.ownerOrderNotificationSyncService,
    required this.authService,
    this.productRepository,
  });

  final ProductStore store;
  final Cart cart;
  final owner.OwnerStore ownerStore;
  final NotificationService notificationService;
  final OrderSubmissionService submissionService;
  final ProductCatalogueSyncService? catalogueSyncService;
  final OwnerOrderNotificationSyncService? ownerOrderNotificationSyncService;
  final AuthService authService;
  final ProductRepository? productRepository;

  @override
  State<CrumbTechApp> createState() => _CrumbTechAppState();
}

class _CrumbTechAppState extends State<CrumbTechApp> {
  StreamSubscription<List<owner.Product>>? _productSubscription;

  @override
  void initState() {
    super.initState();

    // Listen for product changes from Firestore.
    final repository = widget.productRepository;

    if (repository != null) {
      _productSubscription = repository.watchProducts().listen(
        (products) {
          // Update the owner catalogue.
          // ProductCatalogueSyncService mirrors it to the customer store.
          widget.ownerStore.replaceCatalogue(products);
        },
        onError: (Object error, StackTrace stackTrace) {
          debugPrint('Firestore product listener error: $error');
        },
      );
    }
  }

  @override
  void dispose() {
    final subscription = _productSubscription;

    if (subscription != null) {
      unawaited(subscription.cancel());
    }

    widget.catalogueSyncService?.dispose();
    widget.ownerOrderNotificationSyncService?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Jejari Halus Bakery',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Inter',
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFC2385A)),
        scaffoldBackgroundColor: const Color(0xFFFFF9F8),
      ),
      home: OrderTypeScreen(
        store: widget.store,
        cart: widget.cart,
        ownerStore: widget.ownerStore,
        notificationService: widget.notificationService,
        submissionService: widget.submissionService,
        authService: widget.authService,
        productRepository: widget.productRepository,
      ),
    );
  }
}
