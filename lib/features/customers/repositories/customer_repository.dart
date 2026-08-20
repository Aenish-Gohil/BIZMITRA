import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer_model.dart';

abstract class CustomerRepository {
  Future<List<Customer>> getCustomers();
  Future<Customer?> getCustomerById(String id);
  Future<Customer> addCustomer(Customer customer);
  Future<Customer> updateCustomer(Customer customer);
  Future<bool> deleteCustomer(String id);
  Future<Customer> recordPayment({
    required String customerId,
    required double amount,
    required String paymentMode,
    String? note,
  });
  Future<Customer> addCreditSale({
    required String customerId,
    required double amount,
    required String saleId,
    required String invoiceNumber,
  });
}

final customerRepositoryProvider = Provider<CustomerRepository>((ref) {
  return MockCustomerRepository();
});

class MockCustomerRepository implements CustomerRepository {
  final List<Customer> _customers = [
    Customer(
      id: 'cust_001',
      name: 'Ramesh Patel',
      phone: '9876543210',
      address: 'Shop 12, Main Bazaar, Anand',
      totalPurchases: 18450.0,
      totalPaid: 16250.0,
      outstandingBalance: 2200.0,
      transactions: [
        CustomerTransaction(
          id: 'ctx_001',
          customerId: 'cust_001',
          date: DateTime.now().subtract(const Duration(days: 2)),
          amount: 2200.0,
          type: 'credit_sale',
          description: 'Credit Sale #INV-1002',
          referenceId: 'sale_1002',
        ),
        CustomerTransaction(
          id: 'ctx_002',
          customerId: 'cust_001',
          date: DateTime.now().subtract(const Duration(days: 10)),
          amount: 5000.0,
          type: 'payment_received',
          description: 'Payment via UPI (GPay)',
        ),
      ],
    ),
    Customer(
      id: 'cust_002',
      name: 'Suresh Shah',
      phone: '9825123456',
      address: 'Near Station Road, Nadiad',
      totalPurchases: 8900.0,
      totalPaid: 8100.0,
      outstandingBalance: 800.0,
      transactions: [
        CustomerTransaction(
          id: 'ctx_003',
          customerId: 'cust_002',
          date: DateTime.now().subtract(const Duration(days: 4)),
          amount: 800.0,
          type: 'credit_sale',
          description: 'Credit Sale #INV-1005',
          referenceId: 'sale_1005',
        ),
      ],
    ),
    Customer(
      id: 'cust_003',
      name: 'Paresh Bhai (Dairy Corner)',
      phone: '9426098765',
      address: 'Dairy Road, Anand',
      totalPurchases: 34500.0,
      totalPaid: 34500.0,
      outstandingBalance: 0.0,
      transactions: [],
    ),
    Customer(
      id: 'cust_004',
      name: 'Rajesh Gupta',
      phone: '9712345678',
      address: 'Tower Road, Anand',
      totalPurchases: 14200.0,
      totalPaid: 10700.0,
      outstandingBalance: 3500.0,
      transactions: [
        CustomerTransaction(
          id: 'ctx_004',
          customerId: 'cust_004',
          date: DateTime.now().subtract(const Duration(days: 14)),
          amount: 3500.0,
          type: 'credit_sale',
          description: 'Credit Sale #INV-0988',
          referenceId: 'sale_0988',
        ),
      ],
    ),
  ];

  @override
  Future<List<Customer>> getCustomers() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.unmodifiable(_customers);
  }

  @override
  Future<Customer?> getCustomerById(String id) async {
    final index = _customers.indexWhere((c) => c.id == id);
    if (index != -1) return _customers[index];
    return null;
  }

  @override
  Future<Customer> addCustomer(Customer customer) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final newCustomer = customer.id.isEmpty
        ? customer.copyWith(id: 'cust_${DateTime.now().millisecondsSinceEpoch}')
        : customer;
    _customers.insert(0, newCustomer);
    return newCustomer;
  }

  @override
  Future<Customer> updateCustomer(Customer customer) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _customers.indexWhere((c) => c.id == customer.id);
    if (index != -1) {
      _customers[index] = customer;
      return customer;
    }
    throw Exception('Customer not found');
  }

  @override
  Future<bool> deleteCustomer(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _customers.removeWhere((c) => c.id == id);
    return true;
  }

  @override
  Future<Customer> recordPayment({
    required String customerId,
    required double amount,
    required String paymentMode,
    String? note,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    final index = _customers.indexWhere((c) => c.id == customerId);
    if (index != -1) {
      final current = _customers[index];
      final newBalance = (current.outstandingBalance - amount).clamp(0.0, double.infinity);
      final newTotalPaid = current.totalPaid + amount;

      final newTx = CustomerTransaction(
        id: 'ctx_${DateTime.now().millisecondsSinceEpoch}',
        customerId: customerId,
        date: DateTime.now(),
        amount: amount,
        type: 'payment_received',
        description: note != null && note.isNotEmpty ? 'Payment ($paymentMode): $note' : 'Payment received via $paymentMode',
      );

      final updated = current.copyWith(
        outstandingBalance: newBalance,
        totalPaid: newTotalPaid,
        transactions: [newTx, ...current.transactions],
      );
      _customers[index] = updated;
      return updated;
    }
    throw Exception('Customer not found');
  }

  @override
  Future<Customer> addCreditSale({
    required String customerId,
    required double amount,
    required String saleId,
    required String invoiceNumber,
  }) async {
    final index = _customers.indexWhere((c) => c.id == customerId);
    if (index != -1) {
      final current = _customers[index];
      final newBalance = current.outstandingBalance + amount;
      final newTotalPurchases = current.totalPurchases + amount;

      final newTx = CustomerTransaction(
        id: 'ctx_${DateTime.now().millisecondsSinceEpoch}',
        customerId: customerId,
        date: DateTime.now(),
        amount: amount,
        type: 'credit_sale',
        description: 'Credit Sale #$invoiceNumber',
        referenceId: saleId,
      );

      final updated = current.copyWith(
        outstandingBalance: newBalance,
        totalPurchases: newTotalPurchases,
        transactions: [newTx, ...current.transactions],
      );
      _customers[index] = updated;
      return updated;
    }
    throw Exception('Customer not found');
  }
}
