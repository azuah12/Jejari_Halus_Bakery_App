import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'services/firebase_auth_service.dart';
import 'services/firestore_product_repository.dart';
import 'firebase_options.dart';
import 'data/cart.dart';
import 'data/product_store.dart';
import 'owner/owner_store.dart';
import 'services/in_memory_owner_order_submission_service.dart';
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
  final ownerStore = OwnerStore.sample(DateTime.now());
  final catalogueSyncService = ProductCatalogueSyncService(
    ownerStore: ownerStore,
    productStore: store,
  );
  final ownerOrderNotificationSyncService = OwnerOrderNotificationSyncService(
    ownerStore: ownerStore,
    notificationService: notificationService,
  );
  final submissionService = InMemoryOwnerOrderSubmissionService(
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
  final OwnerStore ownerStore;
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
  @override
  void dispose() {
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
        fontFamily: 'Roboto',
        scaffoldBackgroundColor: const Color(0xFFFFFAFA),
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
