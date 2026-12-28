import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:src/data/product_store.dart';
import 'package:src/models/ai_recommendation.dart';
import 'package:src/models/ai_recommendation_request.dart';
import 'package:src/screens/find_my_treat_screen.dart';
import 'package:src/services/ai_recommendation_service.dart';

class _NeverCompletingRecommendationService implements AiRecommendationService {
  @override
  Future<AiRecommendationBatch> recommend(AiRecommendationRequest request) =>
      Completer<AiRecommendationBatch>().future;
}

void main() {
  test(
    'local recommendations use only available products within budget',
    () async {
      final store = ProductStore.sample();
      final service = LocalCatalogueRecommendationService(store);
      final result = await service.recommend(
        const AiRecommendationRequest(
          occasion: 'Birthday',
          budget: 70,
          preferences: 'berries and cream',
        ),
      );

      expect(result.source, AiRecommendationSource.localCatalogueMock);
      expect(
        result.products.map((product) => product.name),
        contains('Strawberry Cloud Cake'),
      );
      expect(result.products.every((product) => product.isAvailable), isTrue);
      expect(result.products.every((product) => product.price <= 70), isTrue);
    },
  );

  testWidgets('Find My Treat shows clearly labelled local catalogue matches', (
    tester,
  ) async {
    final store = ProductStore.sample();
    await tester.pumpWidget(
      MaterialApp(
        home: FindMyTreatScreen(
          store: store,
          onBrowseCatalogue: () {},
          requestTimeout: const Duration(seconds: 2),
        ),
      ),
    );

    await tester.tap(find.text('Birthday'));
    await tester.enterText(find.byType(TextField).at(0), '70');
    await tester.enterText(find.byType(TextField).at(1), 'berries and cream');
    await tester.tap(find.widgetWithText(FilledButton, 'Find My Treat'));
    await tester.pumpAndSettle();

    expect(find.text('Local catalogue · mock, not Gemini'), findsOneWidget);
    await tester.ensureVisible(find.text('Your sweet matches'));
    await tester.pumpAndSettle();
    expect(find.text('Strawberry Cloud Cake'), findsOneWidget);
    expect(find.text('Macaron Box (6)'), findsNothing);
  });

  testWidgets('timed out recommendation request shows retry and catalogue', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: FindMyTreatScreen(
          store: ProductStore.sample(),
          onBrowseCatalogue: () {},
          recommendationService: _NeverCompletingRecommendationService(),
          requestTimeout: const Duration(milliseconds: 20),
        ),
      ),
    );

    await tester.tap(find.text('Birthday'));
    await tester.enterText(find.byType(TextField).at(0), '70');
    await tester.enterText(find.byType(TextField).at(1), 'berries');
    await tester.tap(find.widgetWithText(FilledButton, 'Find My Treat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 25));
    await tester.pumpAndSettle();

    expect(
      find.text('Recommendations are temporarily unavailable'),
      findsOneWidget,
    );
    expect(find.text('Try Again'), findsOneWidget);
    expect(find.text('Browse Catalogue'), findsOneWidget);
  });
}
