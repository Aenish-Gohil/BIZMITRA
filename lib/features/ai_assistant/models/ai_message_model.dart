class AIMessage {
  final String id;
  final String text;
  final bool isUser;
  final DateTime timestamp;
  final String? actionTitle;
  final String? actionRoute;
  final Map<String, dynamic>? metadata;

  const AIMessage({
    required this.id,
    required this.text,
    required this.isUser,
    required this.timestamp,
    this.actionTitle,
    this.actionRoute,
    this.metadata,
  });
}
