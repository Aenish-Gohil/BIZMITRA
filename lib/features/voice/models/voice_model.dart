enum VoiceState { idle, listening, processing, confirmation, success, error }

enum VoiceActionType {
  createSale,
  addStock,
  recordExpense,
  checkDues,
  querySales,
  unknown,
}

class VoiceParsedCommand {
  final VoiceActionType actionType;
  final String rawTranscript;
  final String detectedLanguage; // 'gu', 'hi', 'en'
  final String? customerName;
  final String? productName;
  final int? quantity;
  final double? amount;
  final String? category;
  final String explanation;

  const VoiceParsedCommand({
    required this.actionType,
    required this.rawTranscript,
    this.detectedLanguage = 'en',
    this.customerName,
    this.productName,
    this.quantity,
    this.amount,
    this.category,
    required this.explanation,
  });

  bool get requiresConfirmation =>
      actionType == VoiceActionType.createSale ||
      actionType == VoiceActionType.addStock ||
      actionType == VoiceActionType.recordExpense;
}
