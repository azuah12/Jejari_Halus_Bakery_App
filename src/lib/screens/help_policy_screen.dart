import 'package:flutter/material.dart';

const _rose = Color(0xFFC2385A);
const _pink = Color(0xFFFFE6EB);
const _green = Color(0xFFEAF5ED);
const _background = Color(0xFFFFF9F8);
const _darkText = Color(0xFF654A50);
const _muted = Color(0xFF806D70);
const _line = Color(0xFFF0D9DE);

class HelpPolicyScreen extends StatelessWidget {
  const HelpPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 20, 14),
                  child: Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(Icons.chevron_left, color: _darkText),
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'JEJARI HALUS · GUEST / 13',
                              style: TextStyle(
                                fontSize: 9,
                                color: _muted,
                                letterSpacing: 0.4,
                              ),
                            ),
                            SizedBox(height: 3),
                            Text(
                              'Here to help, with love',
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: _rose,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                    children: [
                      // Introductory message
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: _pink,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'A happy order starts here.',
                              style: const TextStyle(
                                fontFamily: 'Nunito',
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: _rose,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Guest ordering, thoughtful bakes and a few simple policies.',
                              style: TextStyle(
                                fontSize: 12,
                                color: _darkText,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Policies
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _line),
                        ),
                        child: const Column(
                          children: [
                            _PolicyItem(
                              icon: Icons.lock_outline,
                              title: 'Submitted means final',
                              description: 'Customers cannot cancel or modify submitted orders in the app. Acknowledgement is required before submission.',
                            ),
                            SizedBox(height: 17),
                            _PolicyItem(
                              icon: Icons.event_available_outlined,
                              title: 'Preorder at least 2 days ahead',
                              description: 'Larger quantities and event bakes need at least two days before fulfilment. Owner acceptance is required.',
                            ),
                            SizedBox(height: 17),
                            _PolicyItem(
                              icon: Icons.storefront_outlined,
                              title: 'Pickup or eligible bakery delivery',
                              description: 'Immediate: currently available items, shop pickup only. Delivery: eligible advance preorders only, by the bakery.',
                            ),
                            SizedBox(height: 17),
                            _PolicyItem(
                              icon: Icons.receipt_long_outlined,
                              title: 'Receipts are reviewed manually',
                              description: 'For QR payment, upload a clear receipt. The owner reviews it; uploading does not verify payment or bank funds.',
                            ),
                            SizedBox(height: 17),
                            _PolicyItem(
                              icon: Icons.payments_outlined,
                              title: 'Cash on delivery',
                              description: 'Available only for eligible delivery preorders. There is no online payment gateway or third-party delivery.',
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Bakery contact information
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: _green,
                          borderRadius: BorderRadius.circular(19),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Jejari Halus Bakery · Miri, Sarawak',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: _darkText,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Sample contact: 012-345 6789\n'
                              'hello@jejarihalus.example\n'
                              'Sample hours: Tue–Sun, 9 am–6 pm',
                              style: TextStyle(
                                fontSize: 11,
                                height: 1.5,
                                color: _darkText,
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
        ),
      ),
    );
  }
}

class _PolicyItem extends StatelessWidget {
  const _PolicyItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 31, child: Icon(icon, color: _rose, size: 21)),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: _darkText,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                description,
                style: const TextStyle(
                  fontSize: 11,
                  height: 1.4,
                  color: _muted,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
