import 'package:flutter/material.dart';

import 'owner_home.dart';
import 'owner_ui.dart';
import 'owner_store.dart';

const _demoEmail = 'owner@demo.local';
const _demoPassword = 'demo1234';

class OwnerSignInScreen extends StatefulWidget {
  const OwnerSignInScreen({super.key, required this.store});
  final OwnerStore store;
  @override
  State<OwnerSignInScreen> createState() => _OwnerSignInScreenState();
}

class _OwnerSignInScreenState extends State<OwnerSignInScreen> {
  final _email = TextEditingController(text: 'owner@jejarihalus.example');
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
            _email.text.trim() != 'owner@jejarihalus.example' ||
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
                hintText: 'owner@jejarihalus.example',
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
            primaryButton('Sign In', _signIn),
            Center(
              child: TextButton.icon(
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.arrow_back, size: 17),
                label: const Text('Back to customer start'),
                style: TextButton.styleFrom(foregroundColor: rose),
              ),
            ),
          ],
        ),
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
    appBar: AppBar(
      backgroundColor: cream,
      surfaceTintColor: cream,
      iconTheme: const IconThemeData(color: ink),
      title: const Text(
        'Daily plan',
        style: TextStyle(
          color: rose,
          fontFamily: 'Nunito',
          fontSize: 21,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
    body: ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SoftCard(
            color: blush,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Plan what to bake',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 5),
                Text(
                  'Set a target for each product. Accepted orders show demand; “left to plan” is planned quantity minus accepted quantity. Use this as a guide to avoid making more than needed.',
                ),
              ],
            ),
          ),
          primaryButton('Plan for ${dateLabel(_day)}', _pickDate),
          for (final product in widget.store.products)
            Builder(
              key: ValueKey('$product-${_day.toIso8601String()}'),
              builder: (context) {
                final planned = widget.store.planned(product, _day);
                final accepted = widget.store.accepted(product, _day);
                return SoftCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        key: ValueKey(
                          'plan-$product-${_day.toIso8601String()}',
                        ),
                        initialValue: planned == 0 ? '' : '$planned',
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Planned quantity',
                          helperText:
                              'Enter how many units you intend to make.',
                          filled: true,
                          fillColor: cream,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(color: line),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(color: line),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(12)),
                            borderSide: BorderSide(color: rose),
                          ),
                        ),
                        onChanged: (value) => widget.store.setPlanned(
                          product,
                          _day,
                          int.tryParse(value) ?? 0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          Chip(
                            backgroundColor: blush,
                            side: const BorderSide(color: line),
                            label: Text('Accepted orders: $accepted'),
                          ),
                          Chip(
                            backgroundColor: blush,
                            side: const BorderSide(color: line),
                            label: Text('Left to plan: ${planned - accepted}'),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          const SizedBox(height: 20),
          const Text('Packaging this week'),
          for (final e in widget.store.weeklyPackaging(DateTime.now()).entries)
            Text('${e.key}: ${e.value}'),
        ],
      ),
    ),
  );
}
