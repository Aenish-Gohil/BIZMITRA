import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/voice_model.dart';

abstract class VoiceService {
  Future<VoiceParsedCommand> processVoiceCommand(String speechText);
}

final voiceServiceProvider = Provider<VoiceService>((ref) {
  return MockVoiceService();
});

class MockVoiceService implements VoiceService {
  @override
  Future<VoiceParsedCommand> processVoiceCommand(String text) async {
    // Simulate NLP processing time
    await Future.delayed(const Duration(milliseconds: 700));

    final lower = text.toLowerCase();

    // 1. Sale recognition: "vechya", "vechan", "becha", "sold", "sale", "rupiya ma"
    if (lower.contains('vech') ||
        lower.contains('bech') ||
        lower.contains('sale') ||
        lower.contains('sold') ||
        lower.contains('ne')) {
      final customer = _extractCustomerName(lower) ?? 'Ramesh Patel';
      final product = _extractProductName(lower) ?? 'Parle-G Biscuits';
      final qty = _extractQuantity(lower) ?? 5;
      final amount = _extractAmount(lower) ?? 250.0;

      return VoiceParsedCommand(
        actionType: VoiceActionType.createSale,
        rawTranscript: text,
        detectedLanguage: lower.contains('vech') ? 'gu' : (lower.contains('bech') ? 'hi' : 'en'),
        customerName: customer,
        productName: product,
        quantity: qty,
        amount: amount,
        explanation: 'Record Sale of $qty $product to $customer for ₹${amount.toInt()}',
      );
    }

    // 2. Stock / Inventory update: "stock ma add", "stock badhao", "add stock"
    if (lower.contains('stock') || lower.contains('packet add') || lower.contains('add karo')) {
      final product = _extractProductName(lower) ?? 'Parle-G Gold Biscuits';
      final qty = _extractQuantity(lower) ?? 20;

      return VoiceParsedCommand(
        actionType: VoiceActionType.addStock,
        rawTranscript: text,
        detectedLanguage: lower.contains('karo') ? 'gu' : 'hi',
        productName: product,
        quantity: qty,
        explanation: 'Add $qty units to $product stock',
      );
    }

    // 3. Expense recognition: "bill pay", "kharcha", "bill bharyu", "bill bhara", "rent", "salary"
    if (lower.contains('bill') ||
        lower.contains('kharch') ||
        lower.contains('pay') ||
        lower.contains('rent') ||
        lower.contains('salary')) {
      final amount = _extractAmount(lower) ?? 1500.0;
      final category = lower.contains('rent')
          ? 'Shop Rent'
          : (lower.contains('salary')
              ? 'Staff Salary'
              : (lower.contains('tea') ? 'Tea & Refreshments' : 'Electricity Bill'));

      return VoiceParsedCommand(
        actionType: VoiceActionType.recordExpense,
        rawTranscript: text,
        detectedLanguage: lower.contains('karyo') || lower.contains('bharyu') ? 'gu' : 'hi',
        amount: amount,
        category: category,
        explanation: 'Record ₹${amount.toInt()} expense for $category',
      );
    }

    // 4. Customer Dues: "baki che", "kitna baki", "pending due", "khata"
    if (lower.contains('baki') || lower.contains('due') || lower.contains('khata')) {
      final customer = _extractCustomerName(lower) ?? 'Ramesh Patel';
      return VoiceParsedCommand(
        actionType: VoiceActionType.checkDues,
        rawTranscript: text,
        detectedLanguage: lower.contains('che') ? 'gu' : 'hi',
        customerName: customer,
        amount: 2200.0,
        explanation: 'Check outstanding dues for $customer: Pending balance is ₹2,200',
      );
    }

    // 5. Business Question / Insights
    if (lower.contains('most') ||
        lower.contains('best') ||
        lower.contains('vadhu') ||
        lower.contains('profit') ||
        lower.contains('highest')) {
      return VoiceParsedCommand(
        actionType: VoiceActionType.querySales,
        rawTranscript: text,
        detectedLanguage: 'en',
        explanation: 'Top selling item this month is "Amul Taaza Milk" with 214 units sold (₹5,778 revenue).',
      );
    }

    // Fallback
    return VoiceParsedCommand(
      actionType: VoiceActionType.unknown,
      rawTranscript: text,
      explanation: 'Could not recognize command. Try saying "Ramesh ne 5 biscuit ₹250 ma vechya" or "Add 20 milk in stock".',
    );
  }

  String? _extractCustomerName(String text) {
    final names = ['ramesh', 'suresh', 'paresh', 'rajesh', 'anita', 'mahesh'];
    for (final name in names) {
      if (text.contains(name)) {
        return name[0].toUpperCase() + name.substring(1) + ' Patel';
      }
    }
    return null;
  }

  String? _extractProductName(String text) {
    if (text.contains('biscuit') || text.contains('parle')) return 'Parle-G Gold Biscuits (800g)';
    if (text.contains('milk') || text.contains('doodh')) return 'Amul Taaza Milk 500ml';
    if (text.contains('oil') || text.contains('tel')) return 'Fortune Sunlite Refined Oil 1L';
    if (text.contains('atta') || text.contains('flour')) return 'Aashirvaad Shudh Chakki Atta 5kg';
    if (text.contains('salt') || text.contains('meethu')) return 'Tata Salt Vacuum Evaporated 1kg';
    if (text.contains('maggi') || text.contains('noodles')) return 'Maggi 2-Minute Noodles 70g';
    return null;
  }

  int? _extractQuantity(String text) {
    final qtyMatch = RegExp(r'(\d+)\s*(?:packet|pkt|unit|pcs|bag|ltr|kg|biscuit|bottle|doodh|oil)?').firstMatch(text);
    if (qtyMatch != null) {
      return int.tryParse(qtyMatch.group(1)!);
    }
    return null;
  }

  double? _extractAmount(String text) {
    // Check for explicit currency prefix ₹ or rs
    final currencyMatch = RegExp(r'(?:₹|rs\.?|inr)\s*(\d+(?:\.\d+)?)', caseSensitive: false).firstMatch(text);
    if (currencyMatch != null) {
      return double.tryParse(currencyMatch.group(1)!);
    }

    // Check for suffix like 250 ma / 250 mein / 250 rupees
    final suffixMatch = RegExp(r'(\d+(?:\.\d+)?)\s*(?:ma|mein|rupees|rupiya)', caseSensitive: false).firstMatch(text);
    if (suffixMatch != null) {
      return double.tryParse(suffixMatch.group(1)!);
    }

    // Fallback match
    final allNumbers = RegExp(r'\b(\d+(?:\.\d+)?)\b').allMatches(text).toList();
    if (allNumbers.length > 1) {
      return double.tryParse(allNumbers.last.group(1)!);
    } else if (allNumbers.isNotEmpty) {
      return double.tryParse(allNumbers.first.group(1)!);
    }
    return null;
  }
}
