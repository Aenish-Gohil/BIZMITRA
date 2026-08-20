import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/expense_model.dart';
import '../repositories/expense_repository.dart';

class ExpenseState {
  final bool isLoading;
  final List<Expense> expenses;
  final String searchQuery;
  final ExpenseCategory? categoryFilter;
  final String? errorMessage;

  const ExpenseState({
    this.isLoading = false,
    this.expenses = const [],
    this.searchQuery = '',
    this.categoryFilter,
    this.errorMessage,
  });

  List<Expense> get filteredExpenses {
    return expenses.where((e) {
      final matchesSearch = searchQuery.isEmpty ||
          e.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          (e.notes?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false);

      final matchesCategory = categoryFilter == null || e.category == categoryFilter;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  double get todayExpensesTotal {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return expenses
        .where((e) => e.date.isAfter(today))
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  double get totalExpensesAmount =>
      expenses.fold(0.0, (sum, e) => sum + e.amount);

  ExpenseState copyWith({
    bool? isLoading,
    List<Expense>? expenses,
    String? searchQuery,
    ExpenseCategory? categoryFilter,
    String? errorMessage,
  }) {
    return ExpenseState(
      isLoading: isLoading ?? this.isLoading,
      expenses: expenses ?? this.expenses,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: categoryFilter,
      errorMessage: errorMessage,
    );
  }
}

final expenseControllerProvider =
    StateNotifierProvider<ExpenseController, ExpenseState>((ref) {
  final repository = ref.watch(expenseRepositoryProvider);
  return ExpenseController(repository);
});

class ExpenseController extends StateNotifier<ExpenseState> {
  final ExpenseRepository _repository;

  ExpenseController(this._repository) : super(const ExpenseState()) {
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final items = await _repository.getExpenses();
      state = state.copyWith(isLoading: false, expenses: items);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setCategoryFilter(ExpenseCategory? category) {
    state = state.copyWith(categoryFilter: category);
  }

  Future<bool> addExpense(Expense expense) async {
    try {
      await _repository.addExpense(expense);
      await loadExpenses();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to add expense: $e');
      return false;
    }
  }

  Future<bool> updateExpense(Expense expense) async {
    try {
      await _repository.updateExpense(expense);
      await loadExpenses();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to update expense: $e');
      return false;
    }
  }

  Future<bool> deleteExpense(String id) async {
    try {
      await _repository.deleteExpense(id);
      await loadExpenses();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to delete expense: $e');
      return false;
    }
  }
}
