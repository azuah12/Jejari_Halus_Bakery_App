import 'package:flutter/material.dart';

import '../services/firebase_auth_service.dart';

import '../data/cart.dart';
import '../data/product_store.dart';
import '../owner/owner_screens.dart';
import '../owner/owner_store.dart';
import '../services/notification_service.dart';
import '../services/order_submission_service.dart';
import '../services/firestore_product_repository.dart';
import 'catalogue_screen.dart';
import '../widgets/order_type_card.dart';
import 'help_policy_screen.dart';

class OrderTypeScreen extends StatefulWidget {
  const OrderTypeScreen({
    super.key,
    required this.store,
    required this.cart,
    required this.ownerStore,
    required this.notificationService,
    required this.submissionService,
    required this.authService,
    this.productRepository,
  });

  final ProductStore store;
  final Cart cart;
  final OwnerStore ownerStore;
  final NotificationService notificationService;
  final OrderSubmissionService submissionService;
  final AuthService authService;
  final ProductRepository? productRepository;

  @override
  State<OrderTypeScreen> createState() => _OrderTypeScreenState();
}

class _OrderTypeScreenState extends State<OrderTypeScreen> {
  static const Color background = Color(0xFFFFFAFA);
  static const Color rose = Color(0xFFD7375A);
  static const Color muted = Color(0xFF806D70);
  static const Color green = Color(0xFF98CEAA);

  // Immediate Order is selected by default.
  String selectedOrderType = 'immediate';
  bool _isContinuing = false;

  void selectOrderType(String type) {
    setState(() {
      selectedOrderType = type;
    });
  }

  Future<void> continueOrder() async {
    if (_isContinuing) return;

    setState(() {
      _isContinuing = true;
    });

    try {
      // Authenticate the customer anonymously.
      await widget.authService.signInGuest();

      if (!mounted) return;

      final navigator = Navigator.of(context);

      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => HomeScreen(
            store: widget.store,
            cart: widget.cart,
            orderType: selectedOrderType,
            notificationService: widget.notificationService,
            submissionService: widget.submissionService,
            onChangeOrderType: () => navigator.pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => OrderTypeScreen(
                  store: widget.store,
                  cart: widget.cart,
                  ownerStore: widget.ownerStore,
                  notificationService: widget.notificationService,
                  submissionService: widget.submissionService,
                  authService: widget.authService,
                  productRepository: widget.productRepository,
                ),
              ),
            ),
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isContinuing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Unable to start a guest session. '
            'Please check your internet connection and try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,

      // STEP 5: Responsive mobile layout
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: SizedBox(
              width: double.infinity,
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 10),

                      // Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'JEJARI HALUS · GUEST / 05',
                            style: TextStyle(
                              color: muted,
                              fontSize: 9,
                              letterSpacing: 0.5,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Help',
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute<void>(
                                  builder: (_) => const HelpPolicyScreen(),
                                ),
                              );
                            },
                            icon: const Icon(Icons.help_outline, color: rose),
                          ),
                        ],
                      ),

                      // Heading
                      const Text(
                        'How shall we make your day?',
                        style: TextStyle(
                          color: rose,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      const Text(
                        'Choose the right kind of sweet moment.',
                        style: TextStyle(color: muted, fontSize: 13),
                      ),

                      const SizedBox(height: 10),

                      // Immediate Order Card
                      OrderTypeCard(
                        title: 'Immediate Order',
                        description: 'For a little treat, a little sooner.',
                        icon: Icons.shopping_bag_outlined,
                        isSelected: selectedOrderType == 'immediate',
                        details: const [
                          'Currently available products only',
                          'Shop pickup only — no delivery',
                          'Select your pickup time at checkout',
                        ],
                        onTap: () {
                          selectOrderType('immediate');
                        },
                      ),

                      const SizedBox(height: 10),

                      // Advance Preorder Card
                      OrderTypeCard(
                        title: 'Advance Preorder',
                        description: 'Something special, planned with love.',
                        icon: Icons.calendar_month_outlined,
                        badge: 'Plan ahead',
                        isSelected: selectedOrderType == 'preorder',
                        details: const [
                          'Larger quantities, birthdays and events',
                          'Fulfilment at least TWO DAYS ahead',
                          'Shop pickup or eligible bakery delivery',
                        ],
                        footer: 'Earliest fulfilment: 2 days after ordering',
                        onTap: () {
                          selectOrderType('preorder');
                        },
                      ),

                      const SizedBox(height: 20),

                      // Continue Button
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _isContinuing ? null : continueOrder,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: green,
                            foregroundColor: const Color(0xFF654A50),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _isContinuing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Text(
                                  'Continue',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),

                      TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => OwnerSignInScreen(
                              store: widget.ownerStore,
                              authService: widget.authService,
                              productRepository: widget.productRepository,
                            ),
                          ),
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: muted,
                          textStyle: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        child: const Text('Bakery Owner? Sign In'),
                      ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
