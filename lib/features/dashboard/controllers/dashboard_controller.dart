import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../customers/controllers/customer_controller.dart';
import '../../expenses/controllers/expense_controller.dart';
import '../../inventory/controllers/inventory_controller.dart';
import '../../inventory/models/product_model.dart';
import '../../sales/controllers/sales_controller.dart';
import '../../sales/models/sale_model.dart';

class DashboardSummary {
  final double todaySales;
  final double todayExpenses;
  final double todayProfit;
  final double pendingDues;
  final int lowStockCount;
  final int totalProducts;
  final List<Sale> recentSales;
  final List<Product> lowStockAlerts;
  final List<Product> topSellingProducts;

  const DashboardSummary({
    required this.todaySales,
    required this.todayExpenses,
    required this.todayProfit,
    required this.pendingDues,
    required this.lowStockCount,
    required this.totalProducts,
    required this.recentSales,
    required this.lowStockAlerts,
    required this.topSellingProducts,
  });
}

final dashboardSummaryProvider = Provider<DashboardSummary>((ref) {
  final salesState = ref.watch(salesControllerProvider);
  final expenseState = ref.watch(expenseControllerProvider);
  final customerState = ref.watch(customerControllerProvider);
  final inventoryState = ref.watch(inventoryControllerProvider);

  final todaySales = salesState.todaySalesTotal;
  final todayExpenses = expenseState.todayExpensesTotal;
  final todayProfit = todaySales - todayExpenses;
  final pendingDues = customerState.totalOutstandingDues;

  final lowStockAlerts = inventoryState.lowStockProducts;
  final totalProducts = inventoryState.totalProductsCount;

  // Top selling products based on current sales items
  final Map<String, int> productSalesCount = {};
  for (final sale in salesState.sales) {
    for (final item in sale.items) {
      productSalesCount[item.productId] =
          (productSalesCount[item.productId] ?? 0) + item.quantity;
    }
  }

  final topProducts = [...inventoryState.products]..sort((a, b) {
      final countA = productSalesCount[a.id] ?? 0;
      final countB = productSalesCount[b.id] ?? 0;
      return countB.compareTo(countA);
    });

  return DashboardSummary(
    todaySales: todaySales,
    todayExpenses: todayExpenses,
    todayProfit: todayProfit,
    pendingDues: pendingDues,
    lowStockCount: lowStockAlerts.length,
    totalProducts: totalProducts,
    recentSales: salesState.sales.take(5).toList(),
    lowStockAlerts: lowStockAlerts.take(4).toList(),
    topSellingProducts: topProducts.take(4).toList(),
  );
});
