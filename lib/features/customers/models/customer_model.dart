class CustomerTransaction {
  final String id;
  final String customerId;
  final DateTime date;
  final double amount;
  final String type; // 'credit_sale' | 'payment_received'
  final String description;
  final String? referenceId; // saleId or receiptId

  const CustomerTransaction({
    required this.id,
    required this.customerId,
    required this.date,
    required this.amount,
    required this.type,
    required this.description,
    this.referenceId,
  });

  bool get isCreditSale => type == 'credit_sale';
  bool get isPaymentReceived => type == 'payment_received';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerId': customerId,
      'date': date.toIso8601String(),
      'amount': amount,
      'type': type,
      'description': description,
      'referenceId': referenceId,
    };
  }

  factory CustomerTransaction.fromMap(Map<String, dynamic> map) {
    return CustomerTransaction(
      id: map['id'] ?? '',
      customerId: map['customerId'] ?? '',
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] ?? 'credit_sale',
      description: map['description'] ?? '',
      referenceId: map['referenceId'],
    );
  }
}

class Customer {
  final String id;
  final String name;
  final String phone;
  final String? address;
  final double totalPurchases;
  final double totalPaid;
  final double outstandingBalance; // Positive = customer owes money to shopkeeper
  final List<CustomerTransaction> transactions;

  const Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.address,
    required this.totalPurchases,
    required this.totalPaid,
    required this.outstandingBalance,
    this.transactions = const [],
  });

  bool get hasOutstandingDues => outstandingBalance > 0.01;

  Customer copyWith({
    String? id,
    String? name,
    String? phone,
    String? address,
    double? totalPurchases,
    double? totalPaid,
    double? outstandingBalance,
    List<CustomerTransaction>? transactions,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      totalPurchases: totalPurchases ?? this.totalPurchases,
      totalPaid: totalPaid ?? this.totalPaid,
      outstandingBalance: outstandingBalance ?? this.outstandingBalance,
      transactions: transactions ?? this.transactions,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'totalPurchases': totalPurchases,
      'totalPaid': totalPaid,
      'outstandingBalance': outstandingBalance,
      'transactions': transactions.map((x) => x.toMap()).toList(),
    };
  }

  factory Customer.fromMap(Map<String, dynamic> map) {
    return Customer(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      address: map['address'],
      totalPurchases: (map['totalPurchases'] as num?)?.toDouble() ?? 0.0,
      totalPaid: (map['totalPaid'] as num?)?.toDouble() ?? 0.0,
      outstandingBalance: (map['outstandingBalance'] as num?)?.toDouble() ?? 0.0,
      transactions: map['transactions'] != null
          ? List<CustomerTransaction>.from(
              (map['transactions'] as List).map((x) => CustomerTransaction.fromMap(x)),
            )
          : const [],
    );
  }
}
