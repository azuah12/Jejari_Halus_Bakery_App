import 'package:flutter/material.dart';

import 'owner_store.dart';

const rose = Color(0xFFC2385A);
const blush = Color(0xFFFFE6EB);
const cream = Color(0xFFFFF9F8);
const mint = Color(0xFF98CCAA);
const mintLight = Color(0xFFE7F4EA);
const ink = Color(0xFF493B40);
const muted = Color(0xFF806D70);
const line = Color(0xFFF0D9DE);

void openScreen(BuildContext context, Widget screen) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

String money(double value) => 'RM${value.toStringAsFixed(2)}';

String dateLabel(DateTime d) {
  const months = 'Jan Feb Mar Apr May Jun Jul Aug Sep Oct Nov Dec';
  return '${d.day} ${months.split(' ')[d.month - 1]} ${d.year}';
}

String timeLabel(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final minute = d.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${d.hour < 12 ? 'am' : 'pm'}';
}

String orderKind(Order o) =>
    '${o.isPreorder ? 'Preorder' : 'Immediate'} '
    '${o.isDelivery ? 'Delivery' : 'Pickup'}';

bool isAccepted(Order o) =>
    o.status != Status.received &&
    o.status != Status.rejected &&
    o.status != Status.completed;

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.onTap,
    this.color,
    this.padding = const EdgeInsets.all(12),
  });

  final Widget child;
  final VoidCallback? onTap;
  final Color? color;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Card(
    elevation: 0,
    color: color ?? Colors.white,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(17),
      side: const BorderSide(color: line),
    ),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 15),
    child: Text(
      text,
      style: const TextStyle(
        color: rose,
        fontFamily: 'Nunito',
        fontSize: 21,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

/// Screen with a back arrow, a rose title and an optional bottom area.
class OwnerPage extends StatelessWidget {
  const OwnerPage({
    super.key,
    required this.title,
    required this.children,
    this.bottom,
  });

  final String title;
  final List<Widget> children;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    final footer = bottom;
    return Scaffold(
      backgroundColor: cream,
      appBar: AppBar(
        backgroundColor: cream,
        surfaceTintColor: cream,
        iconTheme: const IconThemeData(color: ink),
        title: Text(
          title,
          style: const TextStyle(
            color: rose,
            fontFamily: 'Nunito',
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
                children: children,
              ),
            ),
            if (footer != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                child: footer,
              ),
          ],
        ),
      ),
    );
  }
}

/// The big green button used at the bottom of the screens.
Widget primaryButton(String label, VoidCallback? onPressed) => SizedBox(
  width: double.infinity,
  height: 50,
  child: FilledButton(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: mint,
      foregroundColor: ink,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
  ),
);

Widget statusPill(String status) {
  final green =
      status == Status.confirmed ||
      status == Status.preparing ||
      status == Status.readyForPickup ||
      status == Status.completed ||
      status == ReceiptStatus.approved;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: green ? mintLight : blush,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      style: TextStyle(
        color: green ? const Color(0xFF477B58) : rose,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

Widget filterChip(String label, bool selected, VoidCallback onTap) =>
    ChoiceChip(
      label: Text(
        label,
        style: TextStyle(fontSize: 11, color: selected ? rose : muted),
      ),
      selected: selected,
      showCheckmark: false,
      selectedColor: blush,
      backgroundColor: Colors.white,
      shape: StadiumBorder(side: BorderSide(color: selected ? rose : line)),
      onSelected: (_) => onTap(),
    );

/// Receipt file line with a "Review receipt" link.
class ReceiptRow extends StatelessWidget {
  const ReceiptRow({super.key, required this.order, required this.onTap});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.description_outlined, color: ink),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.receiptFileName,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Sample · ${money(order.paidAmount ?? order.total)}',
                  style: const TextStyle(fontSize: 10, color: muted),
                ),
                const Text(
                  'Review receipt ↗',
                  style: TextStyle(fontSize: 10, color: rose),
                ),
              ],
            ),
          ),
          if (order.receiptStatus == ReceiptStatus.approved)
            const Icon(Icons.check, size: 18),
        ],
      ),
    ),
  );
}
