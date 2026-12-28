// Try checkout: flutter run -t lib/preview_azuah.dart
import 'package:flutter/material.dart';

import 'checkout/cart_screen.dart';
import 'checkout/info_screens.dart';
import 'data/cart.dart';
import 'data/product_store.dart';
import 'screens/catalogue_screen.dart';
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
                  title: const Text('Cart (immediate order)'),
                  onTap: () => open(
                    CartScreen(
                      cart: cart,
                      store: store,
                      orderType: 'immediate',
                    ),
                  ),
                ),
                ListTile(
                  title: const Text('Preorder'),
                  onTap: () => open(
                    PreorderDateScreen(
                      store: store,
                      cart: cart,
                      onContinue: (date) => open(
                        CartScreen(
                          cart: cart,
                          store: store,
                          orderType: 'preorder',
                          requiredDate: date,
                        ),
                      ),
                    ),
                  ),
                ),
                ListTile(
                  title: const Text('Help and policy'),
                  onTap: () => open(const HelpPolicyScreen()),
                ),
              ],
            ),
          );
        },
      ),
    ),
  );
}
