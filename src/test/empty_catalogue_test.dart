import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';
import 'package:src/screens/catalogue_screen.dart';

void main() {
  testWidgets('TC031 empty catalogue shows a message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(store: ProductStore(), cart: Cart()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No products available today'), findsOneWidget);
  });
}
