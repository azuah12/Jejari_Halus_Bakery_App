import 'product.dart';

enum AiRecommendationSource { localCatalogueMock, geminiBackend }

class AiRecommendationBatch {
  AiRecommendationBatch({required List<Product> products, required this.source})
    : products = List.unmodifiable(products);

  final List<Product> products;
  final AiRecommendationSource source;
}
