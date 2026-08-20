enum RecommendationCategory { stockAlert, duesReminder, salesOpportunity, costSaving }

enum RecommendationPriority { high, medium, low }

class AIRecommendation {
  final String id;
  final String title;
  final String description;
  final RecommendationCategory category;
  final RecommendationPriority priority;
  final String actionText;
  final String? actionRoute;
  final DateTime createdAt;

  const AIRecommendation({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.priority,
    required this.actionText,
    this.actionRoute,
    required this.createdAt,
  });
}
