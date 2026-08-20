import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/customer_model.dart';
import '../repositories/customer_repository.dart';

class CustomerState {
  final bool isLoading;
  final List<Customer> customers;
  final String searchQuery;
  final bool onlyWithDues;
  final String? errorMessage;

  const CustomerState({
    this.isLoading = false,
    this.customers = const [],
    this.searchQuery = '',
    this.onlyWithDues = false,
    this.errorMessage,
  });

  List<Customer> get filteredCustomers {
    return customers.where((c) {
      final matchesSearch = searchQuery.isEmpty ||
          c.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          c.phone.contains(searchQuery);

      final matchesDues = !onlyWithDues || c.hasOutstandingDues;

      return matchesSearch && matchesDues;
    }).toList();
  }

  double get totalOutstandingDues =>
      customers.fold(0.0, (sum, c) => sum + c.outstandingBalance);

  int get customersWithDuesCount =>
      customers.where((c) => c.hasOutstandingDues).length;

  CustomerState copyWith({
    bool? isLoading,
    List<Customer>? customers,
    String? searchQuery,
    bool? onlyWithDues,
    String? errorMessage,
  }) {
    return CustomerState(
      isLoading: isLoading ?? this.isLoading,
      customers: customers ?? this.customers,
      searchQuery: searchQuery ?? this.searchQuery,
      onlyWithDues: onlyWithDues ?? this.onlyWithDues,
      errorMessage: errorMessage,
    );
  }
}

final customerControllerProvider =
    StateNotifierProvider<CustomerController, CustomerState>((ref) {
  final repository = ref.watch(customerRepositoryProvider);
  return CustomerController(repository);
});

class CustomerController extends StateNotifier<CustomerState> {
  final CustomerRepository _repository;

  CustomerController(this._repository) : super(const CustomerState()) {
    loadCustomers();
  }

  Future<void> loadCustomers() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final items = await _repository.getCustomers();
      state = state.copyWith(isLoading: false, customers: items);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void toggleOnlyWithDues(bool value) {
    state = state.copyWith(onlyWithDues: value);
  }

  Future<Customer?> addCustomer(Customer customer) async {
    try {
      final newCustomer = await _repository.addCustomer(customer);
      await loadCustomers();
      return newCustomer;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to add customer: $e');
      return null;
    }
  }

  Future<bool> updateCustomer(Customer customer) async {
    try {
      await _repository.updateCustomer(customer);
      await loadCustomers();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to update customer: $e');
      return false;
    }
  }

  Future<bool> deleteCustomer(String id) async {
    try {
      await _repository.deleteCustomer(id);
      await loadCustomers();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to delete customer: $e');
      return false;
    }
  }

  Future<bool> recordPayment({
    required String customerId,
    required double amount,
    required String paymentMode,
    String? note,
  }) async {
    try {
      await _repository.recordPayment(
        customerId: customerId,
        amount: amount,
        paymentMode: paymentMode,
        note: note,
      );
      await loadCustomers();
      return true;
    } catch (e) {
      state = state.copyWith(errorMessage: 'Failed to record payment: $e');
      return false;
    }
  }
}
