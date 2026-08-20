import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense_model.dart';

abstract class ExpenseRepository {
  Future<List<Expense>> getExpenses();
  Future<Expense?> getExpenseById(String id);
  Future<Expense> addExpense(Expense expense);
  Future<Expense> updateExpense(Expense expense);
  Future<bool> deleteExpense(String id);
}

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return MockExpenseRepository();
});

class MockExpenseRepository implements ExpenseRepository {
  final List<Expense> _expenses = [
    Expense(
      id: 'exp_001',
      title: 'Electricity Bill (UGVCL)',
      amount: 1450.0,
      category: ExpenseCategory.electricity,
      date: DateTime.now().subtract(const Duration(hours: 4)),
      paymentMethod: 'upi',
      notes: 'Shop electricity bill for August',
    ),
    Expense(
      id: 'exp_002',
      title: 'Shop Rent Advance',
      amount: 6000.0,
      category: ExpenseCategory.rent,
      date: DateTime.now().subtract(const Duration(days: 5)),
      paymentMethod: 'bank',
      notes: 'Monthly store rent paid to landlord',
    ),
    Expense(
      id: 'exp_003',
      title: 'Tempo Freight Charges',
      amount: 350.0,
      category: ExpenseCategory.transport,
      date: DateTime.now().subtract(const Duration(days: 1)),
      paymentMethod: 'cash',
      notes: 'Grain sacks delivery freight',
    ),
    Expense(
      id: 'exp_004',
      title: 'Tea & Samosa for Staff',
      amount: 120.0,
      category: ExpenseCategory.teaSnacks,
      date: DateTime.now(),
      paymentMethod: 'cash',
      notes: 'Daily refreshment',
    ),
  ];

  @override
  Future<List<Expense>> getExpenses() async {
    await Future.delayed(const Duration(milliseconds: 150));
    return List.unmodifiable(_expenses);
  }

  @override
  Future<Expense?> getExpenseById(String id) async {
    final index = _expenses.indexWhere((e) => e.id == id);
    if (index != -1) return _expenses[index];
    return null;
  }

  @override
  Future<Expense> addExpense(Expense expense) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final newExpense = expense.id.isEmpty
        ? expense.copyWith(id: 'exp_${DateTime.now().millisecondsSinceEpoch}')
        : expense;
    _expenses.insert(0, newExpense);
    return newExpense;
  }

  @override
  Future<Expense> updateExpense(Expense expense) async {
    await Future.delayed(const Duration(milliseconds: 150));
    final index = _expenses.indexWhere((e) => e.id == expense.id);
    if (index != -1) {
      _expenses[index] = expense;
      return expense;
    }
    throw Exception('Expense not found');
  }

  @override
  Future<bool> deleteExpense(String id) async {
    await Future.delayed(const Duration(milliseconds: 150));
    _expenses.removeWhere((e) => e.id == id);
    return true;
  }
}
