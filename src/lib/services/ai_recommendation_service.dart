import '../data/product_store.dart';
import '../models/ai_recommendation.dart';
import '../models/ai_recommendation_request.dart';

abstract interface class AiRecommendationService {
  Future<AiRecommendationBatch> recommend(AiRecommendationRequest request);
}

/// Local, deterministic catalogue matching for development.
/// This provider does not call Gemini or claim that its results are AI output.
class LocalCatalogueRecommendationService implements AiRecommendationService {
  const LocalCatalogueRecommendationService(this.store);

  final ProductStore store;

  @override
  Future<AiRecommendationBatch> recommend(
    AiRecommendationRequest request,
  ) async {
    final preferenceTokens = RegExp(r'[a-z0-9]+')
        .allMatches(request.preferences.toLowerCase())
        .map((m) => m.group(0)!);
    final tokens = preferenceTokens.where((token) => token.length > 2).toSet();

    final candidates = store.products
        .where(
          (product) => product.isAvailable && product.price <= request.budget,
        )
        .map((product) {
          final searchable =
              '${product.name} ${product.category} ${product.description}'
                  .toLowerCase();
          final preferenceScore = tokens.where(searchable.contains).length;
          final category = product.category.toLowerCase();
          final occasionScore = switch (request.occasion.toLowerCase()) {
            'birthday' || 'wedding' || 'celebration' =>
              category == 'cakes'
                  ? 2
                  : category == 'cupcakes'
                  ? 1
                  : 0,
            _ => 0,
          };
          return (product: product, score: preferenceScore * 3 + occasionScore);
        })
        .where((entry) => tokens.isEmpty || entry.score > 0)
        .toList();

    candidates.sort((a, b) {
      final scoreOrder = b.score.compareTo(a.score);
      return scoreOrder != 0
          ? scoreOrder
          : a.product.name.compareTo(b.product.name);
    });

    return AiRecommendationBatch(
      products: candidates.take(3).map((entry) => entry.product).toList(),
      source: AiRecommendationSource.localCatalogueMock,
    );
  }
}
