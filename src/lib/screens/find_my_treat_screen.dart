import 'dart:async';

import 'package:flutter/material.dart';

import '../data/product_store.dart';
import '../models/ai_recommendation.dart';
import '../models/ai_recommendation_request.dart';
import '../models/product.dart';
import '../services/ai_recommendation_service.dart';
import '../widgets/product_tile.dart';
import '../widgets/style.dart';
import 'ai_recommendation_error_screen.dart';
import 'ai_recommendation_loading_screen.dart';

const aiRecommendationTimeout = Duration(seconds: 10);
const aiOccasions = ['Birthday', 'Wedding', 'Celebration', 'Gift', 'Other'];

class FindMyTreatScreen extends StatefulWidget {
  const FindMyTreatScreen({
    super.key,
    required this.store,
    required this.onBrowseCatalogue,
    this.recommendationService,
    this.requestTimeout = aiRecommendationTimeout,
  });

  final ProductStore store;
  final VoidCallback onBrowseCatalogue;
  final AiRecommendationService? recommendationService;
  final Duration requestTimeout;

  @override
  State<FindMyTreatScreen> createState() => _FindMyTreatScreenState();
}

class _FindMyTreatScreenState extends State<FindMyTreatScreen> {
  final _budgetController = TextEditingController();
  final _preferencesController = TextEditingController();
  late final AiRecommendationService _service =
      widget.recommendationService ??
      LocalCatalogueRecommendationService(widget.store);

  String? _occasion;
  String? _inputError;
  String? _fallbackMessage;
  bool _isLoading = false;
  List<Product> _products = const [];
  AiRecommendationSource? _source;

  @override
  void dispose() {
    _budgetController.dispose();
    _preferencesController.dispose();
    super.dispose();
  }

  AiRecommendationRequest? _request() {
    final budget = double.tryParse(_budgetController.text.trim());
    if (_occasion == null) {
      setState(() => _inputError = 'Choose an occasion.');
      return null;
    }
    if (budget == null || !budget.isFinite || budget <= 0) {
      setState(() => _inputError = 'Enter a budget greater than RM0.');
      return null;
    }
    if (_preferencesController.text.trim().isEmpty) {
      setState(() => _inputError = 'Tell us what you would enjoy.');
      return null;
    }
    setState(() => _inputError = null);
    return AiRecommendationRequest(
      occasion: _occasion!,
      budget: budget,
      preferences: _preferencesController.text.trim(),
    );
  }

  Future<void> _findTreat() async {
    if (_isLoading) return;
    final request = _request();
    if (request == null) return;

    setState(() {
      _isLoading = true;
      _fallbackMessage = null;
      _products = const [];
      _source = null;
    });

    try {
      final batch = await _service
          .recommend(request)
          .timeout(widget.requestTimeout);
      if (!mounted) return;

      final eligibleById = {
        for (final product in widget.store.products)
          if (product.isAvailable && product.price <= request.budget)
            product.id: product,
      };
      final products = <Product>[];
      for (final candidate in batch.products) {
        final actualProduct = eligibleById[candidate.id];
        if (actualProduct != null &&
            products.every((product) => product.id != actualProduct.id)) {
          products.add(actualProduct);
        }
      }

      setState(() {
        _isLoading = false;
        _products = products;
        _source = batch.source;
        if (products.isEmpty) {
          _fallbackMessage =
              'No available catalogue products match those details. '
              'Try again with different preferences or browse the catalogue.';
        }
      });
    } on TimeoutException {
      _showFallback(
        'The recommendation service took too long to respond. Please try again.',
      );
    } catch (_) {
      _showFallback(
        'Recommendations could not be loaded right now. Please try again.',
      );
    }
  }

  void _showFallback(String message) {
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _products = const [];
      _source = null;
      _fallbackMessage = message;
    });
  }

  void _browseCatalogue() => widget.onBrowseCatalogue();

  Widget _productCard(Product product) => Container(
    margin: const EdgeInsets.only(bottom: 8),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: line),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        ProductImage(product: product, width: 72, height: 72),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text('RM${product.price.toStringAsFixed(2)}'),
              Text(
                product.isAvailable
                    ? 'Available in the current catalogue'
                    : 'Currently unavailable',
                style: const TextStyle(fontSize: 11, color: greenText),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const AiRecommendationLoadingScreen();
    if (_fallbackMessage != null) {
      return AiRecommendationErrorScreen(
        message: _fallbackMessage!,
        onRetry: _findTreat,
        onBrowseCatalogue: _browseCatalogue,
      );
    }

    return AppPage(
      title: 'Find My Treat',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        children: [
          const Text(
            'A thoughtful match for your sweet occasion.',
            style: TextStyle(fontSize: 12, color: muted),
          ),
          const SizedBox(height: 10),
          const Text('Choose an occasion', style: TextStyle(fontSize: 12)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final occasion in aiOccasions)
                ChoiceChip(
                  label: Text(occasion),
                  selected: _occasion == occasion,
                  showCheckmark: false,
                  selectedColor: pink,
                  side: BorderSide(color: _occasion == occasion ? rose : line),
                  onSelected: (_) => setState(() {
                    _occasion = occasion;
                    _inputError = null;
                  }),
                ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: fieldStyle(
              'Budget in RM',
              icon: Icons.payments_outlined,
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _preferencesController,
            minLines: 1,
            maxLines: 3,
            decoration: fieldStyle(
              'Find a little happiness… Tell us what you like',
              icon: Icons.search,
            ),
          ),
          if (_inputError != null) ...[
            const SizedBox(height: 6),
            Text(
              _inputError!,
              style: const TextStyle(color: Colors.red, fontSize: 12),
            ),
          ],
          const SizedBox(height: 10),
          PrimaryButton('Find My Treat', onPressed: _findTreat),
          if (_products.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('Your sweet matches', style: heading(19))),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: pink,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    _source == AiRecommendationSource.geminiBackend
                        ? 'Gemini backend'
                        : 'Local catalogue · mock, not Gemini',
                    style: const TextStyle(fontSize: 9),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (final product in _products) _productCard(product),
            TextButton(
              onPressed: _browseCatalogue,
              child: const Text('Browse the full catalogue'),
            ),
          ],
        ],
      ),
    );
  }
}
