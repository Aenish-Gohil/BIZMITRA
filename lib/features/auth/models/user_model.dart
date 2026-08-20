import 'dart:convert';

class User {
  final String id;
  final String name;
  final String phone;
  final String language;

  const User({
    required this.id,
    required this.name,
    required this.phone,
    this.language = 'en',
  });

  User copyWith({
    String? id,
    String? name,
    String? phone,
    String? language,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      language: language ?? this.language,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'language': language,
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      language: map['language'] ?? 'en',
    );
  }

  String toJson() => json.encode(toMap());
  factory User.fromJson(String source) => User.fromMap(json.decode(source));
}

class BusinessProfile {
  final String id;
  final String businessName;
  final String category;
  final String? address;
  final String? gstNumber;
  final String currency;

  const BusinessProfile({
    required this.id,
    required this.businessName,
    required this.category,
    this.address,
    this.gstNumber,
    this.currency = 'INR',
  });

  BusinessProfile copyWith({
    String? id,
    String? businessName,
    String? category,
    String? address,
    String? gstNumber,
    String? currency,
  }) {
    return BusinessProfile(
      id: id ?? this.id,
      businessName: businessName ?? this.businessName,
      category: category ?? this.category,
      address: address ?? this.address,
      gstNumber: gstNumber ?? this.gstNumber,
      currency: currency ?? this.currency,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'businessName': businessName,
      'category': category,
      'address': address,
      'gstNumber': gstNumber,
      'currency': currency,
    };
  }

  factory BusinessProfile.fromMap(Map<String, dynamic> map) {
    return BusinessProfile(
      id: map['id'] ?? '',
      businessName: map['businessName'] ?? '',
      category: map['category'] ?? 'Kirana / Grocery',
      address: map['address'],
      gstNumber: map['gstNumber'],
      currency: map['currency'] ?? 'INR',
    );
  }

  String toJson() => json.encode(toMap());
  factory BusinessProfile.fromJson(String source) => BusinessProfile.fromMap(json.decode(source));
}
