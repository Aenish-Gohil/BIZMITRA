import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sale_model.dart';

abstract class SalesRepository {
  Future<List<Sale>> getSales();
  Future<Sale?> getSaleById(String id);
  Future<Sale> createSale(Sale sale);
  Future<bool> deleteSale(String id);
}

final salesRepositoryProvider = Provider<SalesRepository>((ref) {
  return MockSalesRepository();
});

class MockSalesRepository implements SalesRepository {
  final List<Sale> _sales = [
    Sale(
      id: 'sale_1001',
      invoiceNumber: 'INV-1001',
      date: DateTime.now().subtract(const Duration(hours: 2)),
      items: const [
        SaleItem(
          productId: 'prod_002',
          productName: 'Amul Taaza Milk 500ml',
          unitPrice: 27.0,
          quantity: 2,
          unit: 'pkt',
        ),
        SaleItem(
          productId: 'prod_001',
          productName: 'Parle-G Gold Biscuits (800g)',
          unitPrice: 80.0,
          quantity: 1,
          unit: 'pkt',
        ),
      ],
      subtotal: 134.0,
      discount: 0.0,
      total: 134.0,
      paymentMethod: PaymentMethod.upi,
      customerName: 'Direct Cash/UPI',
    ),
    Sale(
      id: 'sale_1002',
      invoiceNumber: 'INV-1002',
      date: DateTime.now().subtract(const Duration(days: 2)),
      items: const [
        SaleItem(
          productId: 'prod_003',
          productName: 'Fortune Sunlite Refined Oil 1L',
          unitPrice: 145.0,
          quantity: 2,
          unit: 'ltr',
        ),
        SaleItem(
          productId: 'prod_005',
          productName: 'Aashirvaad Shudh Chakki Atta 5kg',
          unitPrice: 245.0,
          quantity: 1,
          unit: 'bag',
        ),
      ],
      subtotal: 535.0,
      discount: 35.0,
      total: 500.0,
      paymentMethod: PaymentMethod.credit,
      customerId: 'cust_001',
      customerName: 'Ramesh Patel',
      customerPhone: '9876543210',
    ),
    Sale(
      id: 'sale_1003',
      invoiceNumber: 'INV-1003',
      date: DateTime.now().subtract(const Duration(hours: 5)),
      items: const [
        SaleItem(
          productId: 'prod_006',
          productName: 'Maggi 2-Minute Noodles 70g',
          unitPrice: 14.0,
          quantity: 6,
          unit: 'pkt',
        ),
        SaleItem(
          productId: 'prod_004',
          productName: 'Tata Salt Vacuum Evaporated 1kg',
          unitPrice: 28.0,
          quantity: 2,
          unit: 'pkt',
        ),
      ],
      subtotal: 140.0,
      discount: 0.0,
      total: 140.0,
      paymentMethod: PaymentMethod.cash,
      customerName: 'Walk-in Customer',
    ),
  ];

  @override
  Future<List<Sale>> getSales() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.unmodifiable(_sales);
  }

  @override
  Future<Sale?> getSaleById(String id) async {
    final index = _sales.indexWhere((s) => s.id == id);
    if (index != -1) return _sales[index];
    return null;
  }

  @override
  Future<Sale> createSale(Sale sale) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final newSale = sale.id.isEmpty
        ? sale.copyWith(
            id: 'sale_${DateTime.now().millisecondsSinceEpoch}',
            invoiceNumber: 'INV-${1000 + _sales.length + 1}',
          )
        : sale;
    _sales.insert(0, newSale);
    return newSale;
  }

  @override
  Future<bool> deleteSale(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _sales.removeWhere((s) => s.id == id);
    return true;
  }
}
