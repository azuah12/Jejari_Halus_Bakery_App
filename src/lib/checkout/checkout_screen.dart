import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/product_store.dart';
import '../models/order_draft.dart';
import '../screens/payment_methods_screen.dart';
import '../services/order_submission_service.dart';
import '../widgets/style.dart';
import 'checkout_logic.dart';
import 'review_screen.dart';

/// Guest details and fulfilment (FR-03, FR-04, FR-06).
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    required this.cart,
    required this.store,
    required this.orderType,
    this.requiredDate,
    this.submissionService = const UnconfiguredOrderSubmissionService(),
  });

  final Cart cart;
  final ProductStore store;
  final String orderType;
  final DateTime? requiredDate;
  final OrderSubmissionService submissionService;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _delivery = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  void _continue() {
    if (!_form.currentState!.validate()) return;
    final draft = OrderDraft(
      customerName: _name.text.trim(),
      customerPhone: _phone.text.trim(),
      orderType: widget.orderType,
      fulfilmentMethod: _delivery ? 'delivery' : 'pickup',
      deliveryAddress: _delivery ? _address.text.trim() : null,
      requiredDate: widget.requiredDate,
      totalAmount: cartTotal(widget.cart, widget.store),
    );
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (context) => PaymentMethodsScreen(
          orderDraft: draft,
          onContinue: ({required paymentMethod, receipt}) => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => ReviewScreen(
                draft: draft.withPayment(
                  paymentMethod: paymentMethod,
                  receipt: receipt,
                ),
                cart: widget.cart,
                store: widget.store,
                submissionService: widget.submissionService,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Your details',
      showBack: true,
      child: Form(
        key: _form,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                decoration: fieldStyle('Name', icon: Icons.person_outline),
                validator: validateName,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                decoration: fieldStyle(
                  'Phone number',
                  icon: Icons.phone_outlined,
                ),
                keyboardType: TextInputType.phone,
                validator: validatePhone,
              ),
              if (widget.orderType == 'preorder')
                SwitchListTile(
                  title: const Text('Bakery delivery'),
                  subtitle: const Text('Off means shop pickup'),
                  value: _delivery,
                  onChanged: (value) => setState(() => _delivery = value),
                )
              else
                const ListTile(title: Text('Shop pickup only')),
              if (_delivery)
                TextFormField(
                  controller: _address,
                  decoration: fieldStyle(
                    'Delivery address',
                    icon: Icons.home_outlined,
                  ),
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Enter the delivery address'
                      : null,
                ),
              const SizedBox(height: 16),
              PrimaryButton('Continue to payment', onPressed: _continue),
            ],
          ),
        ),
      ),
    );
  }
}
