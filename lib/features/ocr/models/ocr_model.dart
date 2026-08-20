class OCRBillItem {
  final String productName;
  final int quantity;
  final double unitPrice;
  final double total;
  final String unit;

  const OCRBillItem({
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.total,
    this.unit = 'pkt',
  });

  OCRBillItem copyWith({
    String? productName,
    int? quantity,
    double? unitPrice,
    double? total,
    String? unit,
  }) {
    return OCRBillItem(
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unitPrice: unitPrice ?? this.unitPrice,
      total: total ?? this.total,
      unit: unit ?? this.unit,
    );
  }
}

class OCRBillResult {
  final String supplierName;
  final String invoiceNumber;
  final DateTime date;
  final List<OCRBillItem> items;
  final double subtotal;
  final double taxAmount;
  final double grandTotal;
  final String? rawText;

  const OCRBillResult({
    required this.supplierName,
    required this.invoiceNumber,
    required this.date,
    required this.items,
    required this.subtotal,
    required this.taxAmount,
    required this.grandTotal,
    this.rawText,
  });

  OCRBillResult copyWith({
    String? supplierName,
    String? invoiceNumber,
    DateTime? date,
    List<OCRBillItem>? items,
    double? subtotal,
    double? taxAmount,
    double? grandTotal,
    String? rawText,
  }) {
    return OCRBillResult(
      supplierName: supplierName ?? this.supplierName,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      date: date ?? this.date,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      taxAmount: taxAmount ?? this.taxAmount,
      grandTotal: grandTotal ?? this.grandTotal,
      rawText: rawText ?? this.rawText,
    );
  }
}
