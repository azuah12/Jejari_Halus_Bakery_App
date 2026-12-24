import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/models/daily_plan.dart';
import 'package:src/screens/daily_plan_screen.dart';

void main() {
  final day = DateTime(2026, 12, 24);
  const product = Product(id: 'p1', name: 'Vanilla Cupcake Box');

  OrderLine line(int quantity, String status, DateTime date) => OrderLine(
    productId: 'p1',
    quantity: quantity,
    status: status,
    dueDate: date,
  );

  test('FR-SUS-01 counts only accepted orders for the chosen day', () {
    final rows = buildDemandRows(
      products: const [product],
      planned: const {'p1': 20},
      orders: [
        line(10, 'Order Confirmed', day),
        line(2, 'Preparing Order', day.add(const Duration(hours: 9))),
        line(5, 'Order Received', day),
        line(4, 'Rejected', day),
        line(7, 'Order Confirmed', DateTime(2026, 12, 25)),
      ],
      date: day,
    );

    expect(rows.single.accepted, 12);
    expect(rows.single.left, 8);
  });

  testWidgets('FR-SUS-01 planned 20 with 12 accepted shows 8 left', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: DailyPlanScreen(
          products: const [product],
          orders: [line(12, 'Order Confirmed', day)],
          initialDate: day,
        ),
      ),
    );

    await tester.enterText(find.byType(TextFormField), '20');
    await tester.pump();

    expect(find.text('Accepted orders: 12'), findsOneWidget);
    expect(find.text('Left to sell: 8'), findsOneWidget);
  });
}
