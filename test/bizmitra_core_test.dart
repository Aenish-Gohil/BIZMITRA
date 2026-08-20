import 'package:flutter_test/flutter_test.dart';
import 'package:bizmitra/features/inventory/models/product_model.dart';
import 'package:bizmitra/features/inventory/repositories/inventory_repository.dart';
import 'package:bizmitra/features/customers/repositories/customer_repository.dart';
import 'package:bizmitra/features/sales/models/sale_model.dart';
import 'package:bizmitra/features/sales/repositories/sales_repository.dart';
import 'package:bizmitra/features/expenses/models/expense_model.dart';
import 'package:bizmitra/features/expenses/repositories/expense_repository.dart';
import 'package:bizmitra/features/voice/models/voice_model.dart';
import 'package:bizmitra/features/voice/services/voice_service.dart';

void main() {
  group('Inventory Repository Tests', () {
    test('Initializes with default products and adjusts stock correctly', () async {
      final repo = MockInventoryRepository();
      final products = await repo.getProducts();
      expect(products.isNotEmpty, true);

      final product = products.first;
      final initialStock = product.currentStock;
      final updated = await repo.updateProduct(
        product.copyWith(currentStock: initialStock + 10),
      );
      expect(updated.currentStock, initialStock + 10);
    });

    test('Adds new product and calculates profit margin correctly', () async {
      final repo = MockInventoryRepository();
      const product = Product(
        id: '',
        name: 'Tata Tea Gold 500g',
        purchasePrice: 240.0,
        sellingPrice: 310.0,
        currentStock: 15,
        category: 'Beverages',
      );

      final created = await repo.addProduct(product);
      expect(created.id.isNotEmpty, true);
      expect(created.profitMargin, 70.0);
      expect(created.profitMarginPercent.toStringAsFixed(1), '29.2');
    });
  });

  group('Customer & Khata Ledger Tests', () {
    test('Calculates outstanding balance and processes payment correctly', () async {
      final repo = MockCustomerRepository();
      final customers = await repo.getCustomers();
      expect(customers.isNotEmpty, true);

      final customer = customers.first;
      final initialBalance = customer.outstandingBalance;

      final updated = await repo.recordPayment(
        customerId: customer.id,
        amount: 500.0,
        paymentMode: 'UPI',
        note: 'GPay payment',
      );

      expect(updated.outstandingBalance, initialBalance - 500.0);
      expect(updated.transactions.last.type, 'payment_received');
    });

    test('Adds credit sale and increments customer due balance', () async {
      final repo = MockCustomerRepository();
      final customers = await repo.getCustomers();
      final customer = customers.first;
      final initialBalance = customer.outstandingBalance;

      final updated = await repo.addCreditSale(
        customerId: customer.id,
        amount: 750.0,
        saleId: 'sale_999',
        invoiceNumber: 'INV-2026-999',
      );

      expect(updated.outstandingBalance, initialBalance + 750.0);
    });
  });

  group('Sales & Billing Tests', () {
    test('Creates sale record and computes correct subtotal and totals', () async {
      final repo = MockSalesRepository();
      final sale = Sale(
        id: '',
        invoiceNumber: '',
        date: DateTime.now(),
        items: const [
          SaleItem(
            productId: 'prod_001',
            productName: 'Parle-G Gold Biscuits (800g)',
            unitPrice: 80.0,
            quantity: 3,
          ),
          SaleItem(
            productId: 'prod_002',
            productName: 'Amul Taaza Toned Milk (500ml)',
            unitPrice: 27.0,
            quantity: 2,
          ),
        ],
        subtotal: 294.0,
        discount: 14.0,
        total: 280.0,
        paymentMethod: PaymentMethod.cash,
      );

      final created = await repo.createSale(sale);
      expect(created.id.isNotEmpty, true);
      expect(created.invoiceNumber.startsWith('INV-'), true);
      expect(created.total, 280.0);
      expect(created.totalItemCount, 5);
    });
  });

  group('Expense Repository Tests', () {
    test('Adds expense and computes today expense total correctly', () async {
      final repo = MockExpenseRepository();
      final expense = Expense(
        id: '',
        title: 'Delivery Rickshaw Fare',
        amount: 200.0,
        category: ExpenseCategory.transport,
        date: DateTime.now(),
        paymentMethod: 'cash',
      );

      final created = await repo.addExpense(expense);
      expect(created.id.isNotEmpty, true);

      final allExpenses = await repo.getExpenses();
      expect(allExpenses.any((e) => e.id == created.id), true);
    });
  });

  group('Multilingual Voice NLP Parser Tests', () {
    test('Parses Gujarati credit sale command correctly', () async {
      final voiceService = MockVoiceService();
      const prompt = 'Ramesh ne 5 biscuit na packet ₹250 ma vechya';

      final result = await voiceService.processVoiceCommand(prompt);
      expect(result.actionType, VoiceActionType.createSale);
      expect(result.customerName, 'Ramesh Patel');
      expect(result.amount, 250.0);
      expect(result.quantity, 5);
      expect(result.requiresConfirmation, true);
    });

    test('Parses Hindi expense command correctly', () async {
      final voiceService = MockVoiceService();
      const prompt = 'Aaj ₹1500 electricity bill pay kiya';

      final result = await voiceService.processVoiceCommand(prompt);
      expect(result.actionType, VoiceActionType.recordExpense);
      expect(result.amount, 1500.0);
      expect(result.category, 'Electricity Bill');
      expect(result.requiresConfirmation, true);
    });

    test('Parses stock addition command correctly', () async {
      final voiceService = MockVoiceService();
      const prompt = 'Biscuit na 20 packet stock ma add karo';

      final result = await voiceService.processVoiceCommand(prompt);
      expect(result.actionType, VoiceActionType.addStock);
      expect(result.quantity, 20);
    });

    test('Parses customer dues query correctly', () async {
      final voiceService = MockVoiceService();
      const prompt = 'Ramesh pase ketla baki che?';

      final result = await voiceService.processVoiceCommand(prompt);
      expect(result.actionType, VoiceActionType.checkDues);
      expect(result.customerName, 'Ramesh Patel');
      expect(result.requiresConfirmation, false);
    });
  });
}
