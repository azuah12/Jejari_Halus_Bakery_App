import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/daily_plan.dart';

/// UI-22 Daily Plan (owner only). FR-SUS-01: bake to demand.
/// Planned quantities are kept in memory until Firestore is connected.
class DailyPlanScreen extends StatefulWidget {
  final List<Product> products;
  final List<OrderLine> orders;
  final DateTime initialDate;

  const DailyPlanScreen({
    super.key,
    required this.products,
    required this.orders,
    required this.initialDate,
  });

  @override
  State<DailyPlanScreen> createState() => _DailyPlanScreenState();
}

class _DailyPlanScreenState extends State<DailyPlanScreen> {
  late DateTime _date = dayOf(widget.initialDate);
  final Map<DateTime, Map<String, int>> _plans = {};

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2026),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked != null) {
      setState(() => _date = dayOf(picked));
    }
  }

  void _setPlanned(String productId, String value) {
    setState(() {
      _plans.putIfAbsent(_date, () => {})[productId] = int.tryParse(value) ?? 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final rows = buildDemandRows(
      products: widget.products,
      planned: _plans[_date] ?? const {},
      orders: widget.orders,
      date: _date,
    );
    final dateLabel = MaterialLocalizations.of(context).formatMediumDate(_date);

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Plan')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            OutlinedButton.icon(
              onPressed: _pickDate,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              icon: const Icon(Icons.calendar_today),
              label: Text('Plan for $dateLabel'),
            ),
            const SizedBox(height: 12),
            for (final row in rows)
              _DemandCard(
                key: ValueKey('${_date.toIso8601String()}-${row.product.id}'),
                row: row,
                onChanged: (value) => _setPlanned(row.product.id, value),
              ),
          ],
        ),
      ),
    );
  }
}

class _DemandCard extends StatelessWidget {
  final DemandRow row;
  final ValueChanged<String> onChanged;

  const _DemandCard({super.key, required this.row, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final summary = row.left >= 0
        ? 'Left to sell: ${row.left}'
        : 'Short by: ${-row.left}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(row.product.name, style: textTheme.titleMedium),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: row.planned == 0 ? '' : '${row.planned}',
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: InputDecoration(
                labelText: 'Planned quantity for ${row.product.name}',
                border: const OutlineInputBorder(),
              ),
              onChanged: onChanged,
            ),
            const SizedBox(height: 8),
            Text('Accepted orders: ${row.accepted}'),
            Text(summary, style: textTheme.titleSmall),
          ],
        ),
      ),
    );
  }
}
