import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/owner/owner_home.dart';
import 'package:src/owner/owner_store.dart';
import 'helpers/fake_auth_service.dart';

void main() {
  testWidgets('owner can reject an order without a dialog lifecycle error', (
    tester,
  ) async {
    final order = Order(
      reference: 'JH-901',
      customer: 'Test Customer',
      phone: '012-345 6789',
      items: const {'Vanilla Cupcake Box (6)': 1},
      total: 24,
      requiredDate: DateTime(2026, 12, 24),
    );
    final store = OwnerStore([order]);

    await tester.pumpWidget(
      MaterialApp(
        home: OwnerHome(
          store: store,
          authService: FakeAuthService(),
        ),
      ),
    );
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Reject Order'));
    await tester.pumpAndSettle();
    expect(find.text('Reject this order?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Fully booked');
    await tester.tap(find.text('Confirm Reject'));
    await tester.pumpAndSettle();

    expect(order.status, Status.rejected);
    expect(order.rejectionReason, 'Fully booked');
    expect(store.notifications, ['Order JH-901: ${Status.rejected}']);
    expect(find.text('Reject this order?'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
