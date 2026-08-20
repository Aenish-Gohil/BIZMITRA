import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/product_model.dart';

abstract class InventoryRepository {
  Future<List<Product>> getProducts();
  Future<Product?> getProductById(String id);
  Future<Product> addProduct(Product product);
  Future<Product> updateProduct(Product product);
  Future<bool> deleteProduct(String id);
  Future<Product> updateStock(String id, int stockChange);
}

final inventoryRepositoryProvider = Provider<InventoryRepository>((ref) {
  return MockInventoryRepository();
});

class MockInventoryRepository implements InventoryRepository {
  final List<Product> _products = [
    const Product(
      id: 'prod_001',
      name: 'Parle-G Gold Biscuits (800g)',
      sku: 'PG-GLD-800',
      barcode: '8901719101012',
      purchasePrice: 65.0,
      sellingPrice: 80.0,
      currentStock: 4, // Low stock on purpose
      minStock: 10,
      category: 'Biscuits & Snacks',
      unit: 'pkt',
    ),
    const Product(
      id: 'prod_002',
      name: 'Amul Taaza Milk 500ml',
      sku: 'AML-TZ-500',
      barcode: '8901262010051',
      purchasePrice: 24.5,
      sellingPrice: 27.0,
      currentStock: 18,
      minStock: 5,
      category: 'Dairy',
      unit: 'pkt',
    ),
    const Product(
      id: 'prod_003',
      name: 'Fortune Sunlite Refined Oil 1L',
      sku: 'FTN-OIL-1L',
      barcode: '8906007280014',
      purchasePrice: 125.0,
      sellingPrice: 145.0,
      currentStock: 12,
      minStock: 6,
      category: 'Edible Oils',
      unit: 'ltr',
    ),
    const Product(
      id: 'prod_004',
      name: 'Tata Salt Vacuum Evaporated 1kg',
      sku: 'TT-SLT-1KG',
      barcode: '8901030010012',
      purchasePrice: 22.0,
      sellingPrice: 28.0,
      currentStock: 25,
      minStock: 10,
      category: 'Grocery & Spices',
      unit: 'pkt',
    ),
    const Product(
      id: 'prod_005',
      name: 'Aashirvaad Shudh Chakki Atta 5kg',
      sku: 'ASH-ATT-5KG',
      barcode: '8901725181053',
      purchasePrice: 210.0,
      sellingPrice: 245.0,
      currentStock: 0, // Out of stock on purpose
      minStock: 5,
      category: 'Flour & Grains',
      unit: 'bag',
    ),
    const Product(
      id: 'prod_006',
      name: 'Maggi 2-Minute Noodles 70g',
      sku: 'MGG-70G',
      barcode: '8901058852274',
      purchasePrice: 11.5,
      sellingPrice: 14.0,
      currentStock: 40,
      minStock: 15,
      category: 'Instant Food',
      unit: 'pkt',
    ),
    const Product(
      id: 'prod_007',
      name: 'Surf Excel Easy Wash Detergent 1kg',
      sku: 'SRF-EXC-1KG',
      barcode: '8901030825227',
      purchasePrice: 118.0,
      sellingPrice: 138.0,
      currentStock: 8,
      minStock: 5,
      category: 'Home & Cleaning',
      unit: 'pkt',
    ),
  ];

  @override
  Future<List<Product>> getProducts() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.unmodifiable(_products);
  }

  @override
  Future<Product?> getProductById(String id) async {
    final index = _products.indexWhere((p) => p.id == id);
    if (index != -1) return _products[index];
    return null;
  }

  @override
  Future<Product> addProduct(Product product) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final newProduct = product.id.isEmpty
        ? product.copyWith(id: 'prod_${DateTime.now().millisecondsSinceEpoch}')
        : product;
    _products.insert(0, newProduct);
    return newProduct;
  }

  @override
  Future<Product> updateProduct(Product product) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      return product;
    }
    throw Exception('Product not found');
  }

  @override
  Future<bool> deleteProduct(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _products.removeWhere((p) => p.id == id);
    return true;
  }

  @override
  Future<Product> updateStock(String id, int stockChange) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _products.indexWhere((p) => p.id == id);
    if (index != -1) {
      final current = _products[index];
      final newStock = current.currentStock + stockChange;
      final updated = current.copyWith(currentStock: newStock < 0 ? 0 : newStock);
      _products[index] = updated;
      return updated;
    }
    throw Exception('Product not found');
  }
}
