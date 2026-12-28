class AiRecommendationRequest {
  const AiRecommendationRequest({
    required this.occasion,
    required this.budget,
    required this.preferences,
  });

  final String occasion;
  final double budget;
  final String preferences;
}
