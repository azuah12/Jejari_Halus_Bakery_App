import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/checkout/cart_screen.dart';
import 'package:src/data/cart.dart';
import 'package:src/data/product_store.dart';
import 'package:src/models/ai_recommendation_request.dart';
import 'package:src/owner/owner_store.dart' as owner;
import 'package:src/screens/catalogue_screen.dart';
import 'package:src/services/ai_recommendation_service.dart';
import 'package:src/services/product_catalogue_sync_service.dart';

void main() {
  group('ProductCatalogueSyncService', () {
    late owner.OwnerStore ownerStore;
    late ProductStore productStore;
    late ProductCatalogueSyncService syncService;

    setUp(() {
      ownerStore = owner.OwnerStore.sample(DateTime(2030, 1, 1));
      productStore = ProductStore.sample();
      syncService = ProductCatalogueSyncService(
        ownerStore: ownerStore,
        productStore: productStore,
      );
    });

    tearDown(() => syncService.dispose());

    test(
      'initially mirrors owner data while retaining customer asset images',
      () {
        expect(productStore.products, hasLength(ownerStore.catalogue.length));
        for (final source in ownerStore.catalogue) {
          final customer = productStore.byId(source.id)!;
          expect(customer.name, source.name);
          expect(customer.price, source.price);
          expect(customer.description, source.description);
          expect(customer.category, source.category);
          expect(customer.isAvailable, source.isAvailable);
        }
        expect(
          productStore.byId('1')?.imageAsset,
          'assets/images/strawberry.png',
        );
      },
    );

    test(
      'owner add is reflected with a stable generated ID and image bytes',
      () {
        final bytes = Uint8List.fromList([1, 2, 3]);
        ownerStore.saveProduct(
          null,
          'Raspberry Tart',
          32,
          true,
          description: 'Fresh raspberry filling',
          category: 'Tarts',
          image: bytes,
          imageName: 'raspberry.png',
        );

        final source = ownerStore.catalogue.last;
        final customer = productStore.byId(source.id)!;
        expect(source.id, startsWith('owner-product-'));
        expect(customer.id, source.id);
        expect(customer.name, 'Raspberry Tart');
        expect(customer.price, 32);
        expect(customer.category, 'Tarts');
        expect(customer.description, 'Fresh raspberry filling');
        expect(customer.imageBytes, bytes);

        ownerStore.saveProduct(
          source,
          'Raspberry Tart Updated',
          34,
          false,
          category: 'Tarts',
          image: bytes,
          imageName: 'raspberry.png',
        );
        expect(source.id, customer.id);
        expect(productStore.byId(source.id)?.name, 'Raspberry Tart Updated');
        expect(productStore.byId(source.id)?.isAvailable, isFalse);
      },
    );

    testWidgets('new owner products appear in Customer Catalogue', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: CatalogueScreen(store: productStore, cart: Cart()),
        ),
      );
      ownerStore.saveProduct(
        null,
        'Raspberry Tart',
        32,
        true,
        category: 'Tarts',
      );
      await tester.pumpAndSettle();

      expect(find.text('Raspberry Tart'), findsOneWidget);
      expect(find.text('RM32.00'), findsOneWidget);
    });

    test('owner edits and availability changes retain product ID', () {
      final source = ownerStore.catalogue.first;
      final id = source.id;
      final cart = Cart()..add(productStore.byId(id)!);

      ownerStore.saveProduct(
        source,
        'Strawberry Celebration Cake',
        72,
        false,
        description: 'Updated description',
        category: 'Celebration Cakes',
      );

      final customer = productStore.byId(id)!;
      expect(customer.id, id);
      expect(customer.name, 'Strawberry Celebration Cake');
      expect(customer.price, 72);
      expect(customer.description, 'Updated description');
      expect(customer.category, 'Celebration Cakes');
      expect(customer.isAvailable, isFalse);
      expect(cart.items[id], 1);
      expect(productStore.products.where((p) => p.id == id), hasLength(1));
    });

    testWidgets('Customer Catalogue updates after an owner product edit', (
      tester,
    ) async {
      final cart = Cart();
      await tester.pumpWidget(
        MaterialApp(
          home: CatalogueScreen(store: productStore, cart: cart),
        ),
      );
      final product = ownerStore.catalogue.first;
      ownerStore.saveProduct(
        product,
        'Updated Strawberry Cake',
        79,
        true,
        category: 'Cakes',
      );
      await tester.pumpAndSettle();

      expect(find.text('Updated Strawberry Cake'), findsOneWidget);
      expect(find.text('RM79.00'), findsOneWidget);
    });

    testWidgets('unavailable and deleted cart products cannot be checked out', (
      tester,
    ) async {
      final source = ownerStore.catalogue.first;
      final cart = Cart()..add(productStore.byId(source.id)!);

      await tester.pumpWidget(
        MaterialApp(
          home: CartScreen(
            cart: cart,
            store: productStore,
            orderType: 'immediate',
          ),
        ),
      );

      // Unavailable product
      ownerStore.saveProduct(source, source.name, source.price, false);
      await tester.pumpAndSettle();

      expect(find.text('Currently unavailable'), findsOneWidget);
      expect(find.text('Continue to Checkout'), findsNothing);
      expect(cart.count, 1);
      expect(cart.add(productStore.byId(source.id)!), isFalse);
      expect(cart.count, 1);

      // Deleted product
      ownerStore.deleteProduct(source);
      await tester.pumpAndSettle();

      expect(find.text('Removed product'), findsOneWidget);
      expect(find.text('Continue to Checkout'), findsNothing);
      expect(cart.count, 1);
      expect(productStore.byId(source.id), isNull);
    });

    test('disposed service stops synchronizing owner changes', () {
      syncService.dispose();
      ownerStore.saveProduct(
        ownerStore.catalogue.first,
        'After disposal',
        1,
        true,
      );

      expect(productStore.byId('1')?.name, 'Strawberry Cloud Cake');
    });

    test(
      'local AI recommendations read the synchronized customer store',
      () async {
        ownerStore.saveProduct(
          null,
          'Raspberry Celebration Cake',
          32,
          true,
          stock: 4,
          category: 'Cakes',
          description: 'Raspberry filling for celebrations',
        );
        final recommendations =
            await LocalCatalogueRecommendationService(productStore).recommend(
              const AiRecommendationRequest(
                occasion: 'Birthday',
                budget: 40,
                preferences: 'raspberry',
              ),
            );

        expect(
          recommendations.products.map((product) => product.name),
          contains('Raspberry Celebration Cake'),
        );
      },
    );
  });
}
