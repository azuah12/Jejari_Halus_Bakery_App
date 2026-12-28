import 'package:flutter/material.dart';

import '../data/cart.dart';
import '../data/product_store.dart';
import '../widgets/style.dart';

const preorderNoticeError = 'Preorders need at least 2 days’ notice';

/// BR-01: compares calendar days only, ignoring the time of day.
bool isValidPreorderDate(DateTime required, DateTime today) {
  final from = DateTime.utc(today.year, today.month, today.day);
  final to = DateTime.utc(required.year, required.month, required.day);
  return to.difference(from).inDays >= 2;
}

/// FR-05: pick the required date, then continue to pickup or delivery.
class PreorderDateScreen extends StatefulWidget {
  final ProductStore store;
  final Cart cart;
  final void Function(DateTime requiredDate) onContinue;

  const PreorderDateScreen({
    super.key,
    required this.store,
    required this.cart,
    required this.onContinue,
  });

  @override
  State<PreorderDateScreen> createState() => _PreorderDateScreenState();
}

class _PreorderDateScreenState extends State<PreorderDateScreen> {
  DateTime? _date;
  String? _error;

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final earliest = DateTime(today.year, today.month, today.day + 2);
    final picked = await showDatePicker(
      context: context,
      initialDate: _date != null && !_date!.isBefore(earliest)
          ? _date
          : earliest,
      firstDate: earliest,
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _error = null;
    });
  }

  void _continue() {
    String? error;
    final soldOut = widget.cart.items.keys.any(
      (id) => !(widget.store.byId(id)?.isAvailable ?? false),
    );
    if (widget.cart.count == 0) {
      error = 'Add a product to your cart first';
    } else if (soldOut) {
      error = 'Remove sold-out items from your cart';
    } else if (_date == null) {
      error = 'Choose a date';
    } else if (!isValidPreorderDate(_date!, DateTime.now())) {
      error = preorderNoticeError;
    }
    setState(() => _error = error);
    if (error == null) widget.onContinue(_date!);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'When shall we bake?',
      showBack: true,
      action: PrimaryButton('Continue', onPressed: _continue),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Choose a date at least 2 days from today.'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: Colors.white,
                side: const BorderSide(color: line),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text(
                _date == null
                    ? 'Choose date'
                    : MaterialLocalizations.of(context).formatFullDate(_date!),
              ),
            ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
    );
  }
}
