import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';
import '../repositories/inventory_repository.dart';

class InventoryState {
  final bool isLoading;
  final List<Product> products;
  final String searchQuery;
  final String selectedCategory;
  final StockStatus? filterStatus;
  final String? errorMessage;

  const InventoryState({
    this.isLoading = false,
    this.products = const [],
    this.searchQuery = '',
    this.selectedCategory = 'All',
    this.filterStatus,
    this.errorMessage,
  });

  List<Product> get filteredProducts {
    return products.where((p) {
      final matchesSearch = searchQuery.isEmpty ||
          p.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          (p.sku?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false) ||
          (p.barcode?.contains(searchQuery) ?? false);

      final matchesCategory = selectedCategory == 'All' || p.category == selectedCategory;

      final matchesStatus = filterStatus == null || p.stockStatus == filterStatus;

      return matchesSearch && matchesCategory && matchesStatus;
    }).toList();
  }

  List<Product> get lowStockProducts =>
      products.where((p) => p.stockStatus == StockStatus.low).toList();

  List<Product> get outOfStockProducts =>
      products.where((p) => p.stockStatus == StockStatus.outOfStock).toList();

  int get totalProductsCount => products.length;
  int get lowStockCount => lowStockProducts.length;
  int get outOfStockCount => outOfStockProducts.length;
  double get totalInventoryValue =>
      products.fold(0.0, (sum, p) => sum + (p.purchasePrice * p.currentStock));

  List<String> get availableCategories {
    final categories = {'All'};
    for (final p in products) {
      categories.add(p.category);
    }
    return categories.toList();
  }

  InventoryState copyWith({
    bool? isLoading,
    List<Product>? products,
    String? searchQuery,
    String? selectedCategory,
    StockStatus? filterStatus,
    String? errorMessage,
  }) {
    return InventoryState(
      isLoading: isLoading ?? this.isLoading,
      products: products ?? this.products,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      filterStatus: filterStatus, // Allows null resetting
      errorMessage: errorMessage,
    );
  }
}

final inventoryControllerProvider =
    StateNotifierProvider<InventoryController, InventoryState>((ref) {
  final repository = ref.watch(inventoryRepositoryProvider);
  return InventoryController(repository);
});

class InventoryController extends StateNotifier<InventoryState> {
  final InventoryRepository _repository;

  InventoryController(this._repository) : super(const InventoryState()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final items = await _repository.getProducts();
      state = state.copyWith(isLoading: false, products: items);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void setStatusFilter(StockStatus? status) {
    state = state.copyWith(filterStatus: status);
  }

  Future<bool> addProduct(Product product) async {
    try {
      await _repository.addProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to add product: $e');
      return false;
    }
  }

  Future<bool> updateProduct(Product product) async {
    try {
      await _repository.updateProduct(product);
      await loadProducts();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to update product: $e');
      return false;
    }
  }

  Future<bool> deleteProduct(String id) async {
    try {
      await _repository.deleteProduct(id);
      await loadProducts();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to delete product: $e');
      return false;
    }
  }

  Future<bool> adjustStock(String productId, int delta) async {
    try {
      await _repository.updateStock(productId, delta);
      await loadProducts();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to adjust stock: $e');
      return false;
    }
  }
}
