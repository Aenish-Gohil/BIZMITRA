enum ExpenseCategory {
  electricity,
  rent,
  salary,
  transport,
  purchase,
  maintenance,
  teaSnacks,
  other,
}

extension ExpenseCategoryExt on ExpenseCategory {
  String get displayName {
    switch (this) {
      case ExpenseCategory.electricity:
        return 'Electricity Bill';
      case ExpenseCategory.rent:
        return 'Shop Rent';
      case ExpenseCategory.salary:
        return 'Staff Salary';
      case ExpenseCategory.transport:
        return 'Transport / Freight';
      case ExpenseCategory.purchase:
        return 'Stock Purchase';
      case ExpenseCategory.maintenance:
        return 'Shop Maintenance';
      case ExpenseCategory.teaSnacks:
        return 'Tea & Refreshments';
      case ExpenseCategory.other:
        return 'Other Expense';
    }
  }

  static ExpenseCategory fromString(String value) {
    switch (value.toLowerCase()) {
      case 'electricity':
      case 'electricity bill':
        return ExpenseCategory.electricity;
      case 'rent':
      case 'shop rent':
        return ExpenseCategory.rent;
      case 'salary':
      case 'staff salary':
        return ExpenseCategory.salary;
      case 'transport':
      case 'transport / freight':
        return ExpenseCategory.transport;
      case 'purchase':
      case 'stock purchase':
        return ExpenseCategory.purchase;
      case 'maintenance':
      case 'shop maintenance':
        return ExpenseCategory.maintenance;
      case 'tea':
      case 'tea & refreshments':
        return ExpenseCategory.teaSnacks;
      case 'other':
      default:
        return ExpenseCategory.other;
    }
  }
}

class Expense {
  final String id;
  final String title;
  final double amount;
  final ExpenseCategory category;
  final DateTime date;
  final String paymentMethod; // 'cash' | 'upi' | 'bank'
  final String? notes;

  const Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.date,
    this.paymentMethod = 'cash',
    this.notes,
  });

  Expense copyWith({
    String? id,
    String? title,
    double? amount,
    ExpenseCategory? category,
    DateTime? date,
    String? paymentMethod,
    String? notes,
  }) {
    return Expense(
      id: id ?? this.id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      date: date ?? this.date,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'category': category.name,
      'date': date.toIso8601String(),
      'paymentMethod': paymentMethod,
      'notes': notes,
    };
  }

  factory Expense.fromMap(Map<String, dynamic> map) {
    return Expense(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      category: ExpenseCategoryExt.fromString(map['category'] ?? 'other'),
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      paymentMethod: map['paymentMethod'] ?? 'cash',
      notes: map['notes'],
    );
  }
}
