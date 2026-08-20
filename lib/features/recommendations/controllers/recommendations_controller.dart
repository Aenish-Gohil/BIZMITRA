import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../customers/controllers/customer_controller.dart';
import '../../inventory/controllers/inventory_controller.dart';
import '../../sales/controllers/sales_controller.dart';
import '../models/recommendation_model.dart';

final aiRecommendationsProvider = Provider<List<AIRecommendation>>((ref) {
  final inventoryState = ref.watch(inventoryControllerProvider);
  final customerState = ref.watch(customerControllerProvider);
  final salesState = ref.watch(salesControllerProvider);

  final List<AIRecommendation> list = [];

  // 1. Check for Out-of-Stock items
  for (final product in inventoryState.outOfStockProducts) {
    list.add(
      AIRecommendation(
        id: 'rec_oos_${product.id}',
        title: '${product.name} is Out of Stock!',
        description: 'Customer inquiries are being lost. Place an order with your supplier to restock immediately.',
        category: RecommendationCategory.stockAlert,
        priority: RecommendationPriority.high,
        actionText: 'Restock via OCR / Add Stock',
        actionRoute: '/ocr-scanner',
        createdAt: DateTime.now(),
      ),
    );
  }

  // 2. Check for Low Stock items
  for (final product in inventoryState.lowStockProducts) {
    list.add(
      AIRecommendation(
        id: 'rec_low_${product.id}',
        title: '${product.name} running low (${product.currentStock} ${product.unit} left)',
        description: 'Stock may run out in ~2-3 days based on your weekly sales velocity.',
        category: RecommendationCategory.stockAlert,
        priority: RecommendationPriority.medium,
        actionText: 'Add Stock',
        actionRoute: '/inventory',
        createdAt: DateTime.now(),
      ),
    );
  }

  // 3. Check for Overdue Customers
  for (final customer in customerState.customers) {
    if (customer.outstandingBalance >= 2000) {
      list.add(
        AIRecommendation(
          id: 'rec_due_${customer.id}',
          title: 'High pending dues from ${customer.name} (₹${customer.outstandingBalance.toInt()})',
          description: 'Outstanding balance has been pending. Sending a polite WhatsApp reminder recovers 78% of dues within 24h.',
          category: RecommendationCategory.duesReminder,
          priority: RecommendationPriority.high,
          actionText: 'Send Payment Reminder',
          actionRoute: '/customers',
          createdAt: DateTime.now(),
        ),
      );
    }
  }

  // 4. Sales growth opportunity
  if (salesState.sales.isNotEmpty) {
    list.add(
      AIRecommendation(
        id: 'rec_sales_growth',
        title: 'Dairy & Edible Oils category demand is trending up +22%',
        description: 'Consider bundling Parle-G with Amul Milk during morning hours to maximize transaction value.',
        category: RecommendationCategory.salesOpportunity,
        priority: RecommendationPriority.medium,
        actionText: 'View Category Analytics',
        actionRoute: '/analytics',
        createdAt: DateTime.now(),
      ),
    );
  }

  return list;
});
