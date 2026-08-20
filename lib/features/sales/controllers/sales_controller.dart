import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../customers/controllers/customer_controller.dart';
import '../../customers/repositories/customer_repository.dart';
import '../../inventory/controllers/inventory_controller.dart';
import '../models/sale_model.dart';
import '../repositories/sales_repository.dart';

enum SalesDateFilter { all, today, thisWeek, thisMonth }

class SalesState {
  final bool isLoading;
  final List<Sale> sales;
  final String searchQuery;
  final SalesDateFilter dateFilter;
  final PaymentMethod? paymentFilter;
  final String? errorMessage;

  const SalesState({
    this.isLoading = false,
    this.sales = const [],
    this.searchQuery = '',
    this.dateFilter = SalesDateFilter.all,
    this.paymentFilter,
    this.errorMessage,
  });

  List<Sale> get filteredSales {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final startOfWeek = today.subtract(Duration(days: now.weekday - 1));
    final startOfMonth = DateTime(now.year, now.month, 1);

    return sales.where((s) {
      final matchesSearch = searchQuery.isEmpty ||
          s.invoiceNumber.toLowerCase().contains(searchQuery.toLowerCase()) ||
          (s.customerName?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false) ||
          s.items.any((item) => item.productName.toLowerCase().contains(searchQuery.toLowerCase()));

      final matchesPayment = paymentFilter == null || s.paymentMethod == paymentFilter;

      bool matchesDate = true;
      switch (dateFilter) {
        case SalesDateFilter.today:
          matchesDate = s.date.isAfter(today);
          break;
        case SalesDateFilter.thisWeek:
          matchesDate = s.date.isAfter(startOfWeek);
          break;
        case SalesDateFilter.thisMonth:
          matchesDate = s.date.isAfter(startOfMonth);
          break;
        case SalesDateFilter.all:
          matchesDate = true;
          break;
      }

      return matchesSearch && matchesPayment && matchesDate;
    }).toList();
  }

  double get todaySalesTotal {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return sales
        .where((s) => s.date.isAfter(today))
        .fold(0.0, (sum, s) => sum + s.total);
  }

  double get totalSalesAmount =>
      sales.fold(0.0, (sum, s) => sum + s.total);

  int get totalTransactionsCount => sales.length;

  SalesState copyWith({
    bool? isLoading,
    List<Sale>? sales,
    String? searchQuery,
    SalesDateFilter? dateFilter,
    PaymentMethod? paymentFilter,
    String? errorMessage,
  }) {
    return SalesState(
      isLoading: isLoading ?? this.isLoading,
      sales: sales ?? this.sales,
      searchQuery: searchQuery ?? this.searchQuery,
      dateFilter: dateFilter ?? this.dateFilter,
      paymentFilter: paymentFilter,
      errorMessage: errorMessage,
    );
  }
}

final salesControllerProvider =
    StateNotifierProvider<SalesController, SalesState>((ref) {
  final repository = ref.watch(salesRepositoryProvider);
  final inventoryController = ref.watch(inventoryControllerProvider.notifier);
  final customerRepository = ref.watch(customerRepositoryProvider);
  final customerController = ref.watch(customerControllerProvider.notifier);

  return SalesController(
    repository,
    inventoryController,
    customerRepository,
    customerController,
  );
});

class SalesController extends StateNotifier<SalesState> {
  final SalesRepository _repository;
  final InventoryController _inventoryController;
  final CustomerRepository _customerRepository;
  final CustomerController _customerController;

  SalesController(
    this._repository,
    this._inventoryController,
    this._customerRepository,
    this._customerController,
  ) : super(const SalesState()) {
    loadSales();
  }

  Future<void> loadSales() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final items = await _repository.getSales();
      state = state.copyWith(isLoading: false, sales: items);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setDateFilter(SalesDateFilter filter) {
    state = state.copyWith(dateFilter: filter);
  }

  void setPaymentFilter(PaymentMethod? method) {
    state = state.copyWith(paymentFilter: method);
  }

  Future<Sale?> recordSale(Sale sale) async {
    try {
      final createdSale = await _repository.createSale(sale);

      // Decrement inventory for sold items
      for (final item in sale.items) {
        await _inventoryController.adjustStock(item.productId, -item.quantity);
      }

      // If this was a credit (udhaar) sale with a customer, update customer balance
      if (sale.isCredit && sale.customerId != null && sale.customerId!.isNotEmpty) {
        await _customerRepository.addCreditSale(
          customerId: sale.customerId!,
          amount: sale.total,
          saleId: createdSale.id,
          invoiceNumber: createdSale.invoiceNumber,
        );
        await _customerController.loadCustomers();
      }

      await loadSales();
      return createdSale;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to record sale: $e');
      return null;
    }
  }

  Future<bool> deleteSale(String id) async {
    try {
      await _repository.deleteSale(id);
      await loadSales();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to delete sale: $e');
      return false;
    }
  }
}
