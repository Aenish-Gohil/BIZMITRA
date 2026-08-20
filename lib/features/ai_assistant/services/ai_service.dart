import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/ai_message_model.dart';

abstract class AIService {
  Future<AIMessage> askBizMitra(String query);
}

final aiServiceProvider = Provider<AIService>((ref) {
  return MockAIService();
});

class MockAIService implements AIService {
  @override
  Future<AIMessage> askBizMitra(String query) async {
    await Future.delayed(const Duration(milliseconds: 900));
    final lower = query.toLowerCase();

    if (lower.contains('best') || lower.contains('most') || lower.contains('top')) {
      return AIMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        text: '📊 **Top Performance Insight**:\n\n1. **Amul Taaza Milk 500ml** is your #1 selling product with **214 units sold**.\n2. **Parle-G Gold** has the highest repeat frequency.\n3. **Fortune Sunlite Oil** generated the highest gross revenue (**₹18,400**).',
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: 'View Detailed Sales Report',
        actionRoute: '/analytics',
      );
    }

    if (lower.contains('pending') || lower.contains('due') || lower.contains('khata')) {
      return AIMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        text: '💰 **Outstanding Khata Summary**:\n\nTotal Pending Dues: **₹6,500** across 3 customers.\n\n• **Rajesh Gupta**: ₹3,500 (Due > 14 days ⚠️)\n• **Ramesh Patel**: ₹2,200 (Due 2 days ago)\n• **Suresh Shah**: ₹800\n\nRecommendation: Send automated WhatsApp reminder to Rajesh Gupta today.',
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: 'Open Customer Khata',
        actionRoute: '/customers',
      );
    }

    if (lower.contains('reminder') || lower.contains('draft') || lower.contains('message')) {
      return AIMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        text: '💬 **Ready-to-Send WhatsApp Reminder**:\n\n"Namaste Suresh Bhai, your pending bill at Shree Ganesh Kirana Store is ₹800. Kindly clear it via UPI/Cash when convenient. Dhanyavad!"',
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: 'Send via WhatsApp',
      );
    }

    if (lower.contains('stock') || lower.contains('inventory') || lower.contains('reorder')) {
      return AIMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        text: '📦 **Stock Alert & Reorder Suggestions**:\n\n• **Aashirvaad Atta 5kg** is currently **OUT OF STOCK**.\n• **Parle-G Gold (800g)** has only **4 packets left** (Daily demand: ~3 pkts).\n\nSuggested action: Place supplier order for 20 bags Atta and 30 pkts Parle-G.',
        isUser: false,
        timestamp: DateTime.now(),
        actionTitle: 'Order Stock from Inventory',
        actionRoute: '/inventory',
      );
    }

    return AIMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      text: '🤖 **BizMitra AI Advisor**:\n\nBased on your store data, your sales have grown **18% this week** compared to last week. Your top grossing category is **Edible Oils & Dairy**.\n\nHow else can I help you manage your business today?',
      isUser: false,
      timestamp: DateTime.now(),
    );
  }
}
