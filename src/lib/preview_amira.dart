// Try Amira's screens: flutter run -t lib/preview_amira.dart
import 'package:flutter/material.dart';

import 'data/cart.dart';
import 'data/product_store.dart';
import 'screens/catalogue_screen.dart';
import 'screens/manage_products_screen.dart';
import 'screens/preorder_date_screen.dart';

void main() {
  final store = ProductStore.sample();
  final cart = Cart();
  runApp(
    MaterialApp(
      home: Builder(
        builder: (context) {
          void open(Widget screen) => Navigator.push(
            context,
            MaterialPageRoute<void>(builder: (_) => screen),
          );
          return Scaffold(
            appBar: AppBar(title: const Text('Preview')),
            body: ListView(
              children: [
                ListTile(
                  title: const Text('Customer home'),
                  onTap: () => open(HomeScreen(store: store, cart: cart)),
                ),
                ListTile(
                  title: const Text('Manage products'),
                  onTap: () => open(ManageProductsScreen(store: store)),
                ),
                ListTile(
                  title: const Text('Preorder date'),
                  onTap: () => open(
                    PreorderDateScreen(
                      store: store,
                      cart: cart,
                      onContinue: (date) => debugPrint('Preorder for $date'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
