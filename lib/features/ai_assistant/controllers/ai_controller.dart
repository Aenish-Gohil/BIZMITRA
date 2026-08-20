import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_message_model.dart';
import '../services/ai_service.dart';

class AIState {
  final bool isThinking;
  final List<AIMessage> messages;
  final List<String> suggestions;

  const AIState({
    this.isThinking = false,
    this.messages = const [],
    this.suggestions = const [
      'Which product sold the most this week?',
      'Who has pending credit dues?',
      'Draft payment reminder for Suresh',
      'Which items are running low on stock?',
    ],
  });

  AIState copyWith({
    bool? isThinking,
    List<AIMessage>? messages,
    List<String>? suggestions,
  }) {
    return AIState(
      isThinking: isThinking ?? this.isThinking,
      messages: messages ?? this.messages,
      suggestions: suggestions ?? this.suggestions,
    );
  }
}

final aiControllerProvider = StateNotifierProvider<AIController, AIState>((ref) {
  final service = ref.watch(aiServiceProvider);
  return AIController(service);
});

class AIController extends StateNotifier<AIState> {
  final AIService _service;

  AIController(this._service) : super(const AIState()) {
    _initWelcome();
  }

  void _initWelcome() {
    final welcome = AIMessage(
      id: 'welcome_msg',
      text: '🙏 **Namaste! I am BizMitra AI.**\n\nAsk me anything about your daily sales, profit, low stock, customer khata dues, or reordering recommendations.',
      isUser: false,
      timestamp: DateTime.now(),
    );
    state = state.copyWith(messages: [welcome]);
  }

  Future<void> sendQuery(String query) async {
    if (query.trim().isEmpty) return;

    final userMsg = AIMessage(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      text: query.trim(),
      isUser: true,
      timestamp: DateTime.now(),
    );

    state = state.copyWith(
      isThinking: true,
      messages: [...state.messages, userMsg],
    );

    try {
      final aiResponse = await _service.askBizMitra(query);
      state = state.copyWith(
        isThinking: false,
        messages: [...state.messages, aiResponse],
      );
    } catch (e) {
      final errorMsg = AIMessage(
        id: 'err_${DateTime.now().millisecondsSinceEpoch}',
        text: 'Sorry, I encountered an issue connecting to the AI backend. Please try again.',
        isUser: false,
        timestamp: DateTime.now(),
      );
      state = state.copyWith(
        isThinking: false,
        messages: [...state.messages, errorMsg],
      );
    }
  }

  void clearHistory() {
    state = const AIState();
    _initWelcome();
  }
}
