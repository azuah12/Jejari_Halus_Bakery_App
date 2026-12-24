import 'package:flutter/material.dart';

import 'owner_home.dart';
import 'owner_store.dart';

const _demoEmail = 'owner@demo.local';
const _demoPassword = 'demo1234';

void _open(BuildContext context, Widget screen) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

Widget _primaryButton(String label, VoidCallback onPressed) => SizedBox(
  width: double.infinity,
  height: 46,
  child: FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: mint,
      foregroundColor: ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    child: Text(
      label,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
    ),
  ),
);

class OwnerSignInScreen extends StatefulWidget {
  const OwnerSignInScreen({super.key, required this.store});
  final OwnerStore store;
  @override
  State<OwnerSignInScreen> createState() => _OwnerSignInScreenState();
}

class _OwnerSignInScreenState extends State<OwnerSignInScreen> {
  final _email = TextEditingController(text: 'owner@jejarhalus.example');
  final _password = TextEditingController(text: 'demo1234');
  bool _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _signIn() {
    // Demo credentials for this UI prototype. Replace with Firebase Authentication.
    if (_email.text.trim() != _demoEmail &&
            _email.text.trim() != 'owner@jejarhalus.example' ||
        _password.text != _demoPassword) {
      setState(() => _error = 'Please check your email and password.');
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => OwnerHome(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 18, bottom: 17),
              child: Text(
                'Owner Sign-In',
                style: TextStyle(
                  color: rose,
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: blush,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'jejari halus',
                    style: TextStyle(
                      color: rose,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(13),
                    child: Container(
                      height: 105,
                      width: double.infinity,
                      color: const Color(0xFFF3D5DC),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFFF4E7E4),
                                  Color(0xFFE9C6C9),
                                  Color(0xFFF7E8E3),
                                ],
                              ),
                            ),
                          ),
                          Center(
                            child: Wrap(
                              spacing: 9,
                              children: [
                                for (var i = 0; i < 5; i++)
                                  Container(
                                    width: 39,
                                    height: 39,
                                    decoration: BoxDecoration(
                                      color: i.isEven
                                          ? const Color(0xFFFFF9F0)
                                          : const Color(0xFFF6D5D9),
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 3,
                                      ),
                                      boxShadow: const [
                                        BoxShadow(
                                          color: Color(0x228C5260),
                                          blurRadius: 5,
                                          offset: Offset(1, 2),
                                        ),
                                      ],
                                    ),
                                    child: const Icon(
                                      Icons.cake,
                                      color: Color(0xFFC98794),
                                      size: 20,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Behind every sweet\nmoment.',
                    style: TextStyle(
                      color: rose,
                      fontSize: 21,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 7),
                  const Text(
                    'Welcome back to your bakery studio.',
                    style: TextStyle(color: Color(0xFF796B70), fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Owner email *',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 5),
            TextField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(
                hintText: 'owner@jejarhalus.example',
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 13,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: line),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Password *',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
                ),
                TextButton(
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  child: Text(
                    _hidePassword ? 'Show' : 'Hide',
                    style: const TextStyle(color: muted, fontSize: 10),
                  ),
                ),
              ],
            ),
            TextField(
              controller: _password,
              obscureText: _hidePassword,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 13,
                ),
                suffixIcon: IconButton(
                  onPressed: () =>
                      setState(() => _hidePassword = !_hidePassword),
                  icon: Icon(
                    _hidePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                    color: muted,
                  ),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: line),
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Colors.red, fontSize: 11),
                ),
              ),
            const Spacer(),
            _primaryButton('Sign In', _signIn),
          ],
        ),
      ),
    ),
  );
}

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({
    super.key,
    required this.store,
    required this.order,
  });
  final OwnerStore store;
  final Order order;

  Future<void> _updateStatus(BuildContext context) async {
    final next = store.nextStatus(order);
    if (next == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Send a sweet update?',
          style: TextStyle(color: rose, fontWeight: FontWeight.w800),
        ),
        content: Text(
          'Change the order status from “${order.status}” to “$next”? The customer will see the updated status.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Go Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Confirm & Save'),
          ),
        ],
      ),
    );
    if (confirm == true) store.advance(order);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(
      backgroundColor: cream,
      surfaceTintColor: cream,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_ios_new, size: 17),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Order Details',
        style: TextStyle(
          color: rose,
          fontSize: 17,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    body: ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final next = store.nextStatus(order);
        return Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 3, 14, 15),
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.reference,
                        style: const TextStyle(fontSize: 10, color: ink),
                      ),
                      statusPill(order.status),
                    ],
                  ),
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              color: rose,
                              size: 19,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                '${order.customer} · Guest',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          order.phone,
                          style: const TextStyle(fontSize: 9, color: muted),
                        ),
                        Text(
                          '${orderKind(order)} · ${dateLabel(order.requiredDate)}',
                          style: const TextStyle(fontSize: 9, color: muted),
                        ),
                      ],
                    ),
                  ),
                  SoftCard(
                    child: Column(
                      children: [
                        for (final item in order.items.entries)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  decoration: BoxDecoration(
                                    color: blush,
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  child: const Icon(
                                    Icons.cake_outlined,
                                    color: rose,
                                    size: 19,
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.key,
                                        style: const TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        '${money((item.key.contains('Strawberry')
                                            ? 68
                                            : item.key.contains('Vanilla')
                                            ? 24
                                            : 75).toDouble())} × ${item.value}',
                                        style: const TextStyle(
                                          fontSize: 8,
                                          color: muted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  money(
                                    ((item.key.contains('Strawberry')
                                                ? 68
                                                : item.key.contains('Vanilla')
                                                ? 24
                                                : 75) *
                                            item.value)
                                        .toDouble(),
                                  ),
                                  style: const TextStyle(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const Divider(color: line),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Subtotal',
                              style: TextStyle(fontSize: 9, color: muted),
                            ),
                            Text(
                              money(order.total),
                              style: const TextStyle(fontSize: 9),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              money(order.total),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (order.isQr)
                    SoftCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'QR receipt · RM192.00',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: cream,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Row(
                              children: [
                                Icon(
                                  Icons.insert_drive_file_outlined,
                                  color: muted,
                                ),
                                SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'receipt_192.jpg',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        'Sample · QR payment receipt',
                                        style: TextStyle(
                                          fontSize: 8,
                                          color: muted,
                                        ),
                                      ),
                                      Text(
                                        'Review receipt ↗',
                                        style: TextStyle(
                                          fontSize: 8,
                                          color: rose,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(Icons.check, color: muted, size: 17),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  SoftCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Status history',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        for (final label in [
                          Status.received,
                          if (order.isQr) Status.awaitingPayment,
                          Status.confirmed,
                          if (order.status == Status.preparing ||
                              order.status == Status.readyForPickup ||
                              order.status == Status.outForDelivery ||
                              order.status == Status.completed)
                            Status.preparing,
                          if (order.status == Status.readyForPickup ||
                              order.status == Status.outForDelivery ||
                              order.status == Status.completed)
                            order.isDelivery
                                ? Status.outForDelivery
                                : Status.readyForPickup,
                          if (order.status == Status.completed)
                            Status.completed,
                        ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 5),
                            child: Row(
                              children: [
                                const Icon(Icons.circle, size: 6, color: rose),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    label,
                                    style: const TextStyle(
                                      fontSize: 8,
                                      color: muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (next != null ||
                order.status == Status.received ||
                order.status == Status.awaitingPayment)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: _primaryButton(
                  order.status == Status.received
                      ? 'Accept Order'
                      : order.status == Status.awaitingPayment
                      ? 'Confirm Payment'
                      : 'Update Order Status',
                  () {
                    if (order.status == Status.received)
                      store.accept(order);
                    else if (order.status == Status.awaitingPayment)
                      store.verifyReceipt(order);
                    else
                      _updateStatus(context);
                  },
                ),
              ),
          ],
        );
      },
    ),
  );
}

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key, required this.store});
  final OwnerStore store;
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(title: const Text('My orders')),
    body: ListenableBuilder(
      listenable: store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final order in store.orders)
            SoftCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(order.reference),
                subtitle: Text(order.status),
                trailing: const Icon(Icons.chevron_right),
              ),
            ),
        ],
      ),
    ),
  );
}

class DailyPlanScreen extends StatefulWidget {
  const DailyPlanScreen({super.key, required this.store});
  final OwnerStore store;
  @override
  State<DailyPlanScreen> createState() => _DailyPlanScreenState();
}

class _DailyPlanScreenState extends State<DailyPlanScreen> {
  DateTime _day = DateTime.now();
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(2026),
      lastDate: DateTime(2030),
    );
    if (picked != null) setState(() => _day = picked);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: cream,
    appBar: AppBar(title: const Text('Daily plan')),
    body: ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _primaryButton('Plan for ${dateLabel(_day)}', _pickDate),
          for (final product in widget.store.products)
            Padding(
              key: ValueKey('$product-${_day.toIso8601String()}'),
              padding: const EdgeInsets.only(top: 14),
              child: TextFormField(
                initialValue: widget.store.planned(product, _day) == 0
                    ? ''
                    : '${widget.store.planned(product, _day)}',
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Planned: $product',
                  helperText:
                      'Accepted: ${widget.store.accepted(product, _day)} · Left: ${widget.store.planned(product, _day) - widget.store.accepted(product, _day)}',
                ),
                onChanged: (v) => widget.store.setPlanned(
                  product,
                  _day,
                  int.tryParse(v) ?? 0,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
