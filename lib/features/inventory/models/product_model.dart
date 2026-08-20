enum StockStatus { healthy, low, outOfStock }

class Product {
  final String id;
  final String name;
  final String? sku;
  final String? barcode;
  final double purchasePrice;
  final double sellingPrice;
  final int currentStock;
  final int minStock;
  final String category;
  final String unit; // 'pcs', 'kg', 'ltr', 'pkt', 'box'
  final String? imageUrl;

  const Product({
    required this.id,
    required this.name,
    this.sku,
    this.barcode,
    required this.purchasePrice,
    required this.sellingPrice,
    required this.currentStock,
    this.minStock = 5,
    required this.category,
    this.unit = 'pcs',
    this.imageUrl,
  });

  StockStatus get stockStatus {
    if (currentStock <= 0) {
      return StockStatus.outOfStock;
    } else if (currentStock <= minStock) {
      return StockStatus.low;
    } else {
      return StockStatus.healthy;
    }
  }

  double get profitMargin => sellingPrice - purchasePrice;
  double get profitMarginPercent => purchasePrice > 0 ? ((sellingPrice - purchasePrice) / purchasePrice) * 100 : 0.0;

  Product copyWith({
    String? id,
    String? name,
    String? sku,
    String? barcode,
    double? purchasePrice,
    double? sellingPrice,
    int? currentStock,
    int? minStock,
    String? category,
    String? unit,
    String? imageUrl,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      currentStock: currentStock ?? this.currentStock,
      minStock: minStock ?? this.minStock,
      category: category ?? this.category,
      unit: unit ?? this.unit,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'barcode': barcode,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'currentStock': currentStock,
      'minStock': minStock,
      'category': category,
      'unit': unit,
      'imageUrl': imageUrl,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      sku: map['sku'],
      barcode: map['barcode'],
      purchasePrice: (map['purchasePrice'] as num?)?.toDouble() ?? 0.0,
      sellingPrice: (map['sellingPrice'] as num?)?.toDouble() ?? 0.0,
      currentStock: map['currentStock'] ?? 0,
      minStock: map['minStock'] ?? 5,
      category: map['category'] ?? 'General',
      unit: map['unit'] ?? 'pcs',
      imageUrl: map['imageUrl'],
    );
  }
}
