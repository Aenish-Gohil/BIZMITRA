import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../inventory/controllers/inventory_controller.dart';
import '../../inventory/models/product_model.dart';
import '../models/ocr_model.dart';

abstract class OCRService {
  Future<OCRBillResult> scanBillImage({String? imagePath});
}

final ocrServiceProvider = Provider<OCRService>((ref) {
  return MockOCRService();
});

class MockOCRService implements OCRService {
  @override
  Future<OCRBillResult> scanBillImage({String? imagePath}) async {
    // Simulate PaddleOCR / Google Vision processing time
    await Future.delayed(const Duration(milliseconds: 1200));

    return OCRBillResult(
      supplierName: 'Gujarat Wholesale Traders Pvt Ltd',
      invoiceNumber: 'GW-2026-8842',
      date: DateTime.now().subtract(const Duration(days: 1)),
      items: const [
        OCRBillItem(
          productName: 'Parle-G Gold Biscuits (800g)',
          quantity: 24,
          unitPrice: 65.0,
          total: 1560.0,
          unit: 'pkt',
        ),
        OCRBillItem(
          productName: 'Aashirvaad Shudh Chakki Atta 5kg',
          quantity: 10,
          unitPrice: 210.0,
          total: 2100.0,
          unit: 'bag',
        ),
        OCRBillItem(
          productName: 'Fortune Sunlite Refined Oil 1L',
          quantity: 15,
          unitPrice: 125.0,
          total: 1875.0,
          unit: 'ltr',
        ),
      ],
      subtotal: 5535.0,
      taxAmount: 276.75, // 5% GST
      grandTotal: 5811.75,
      rawText: 'GUJARAT WHOLESALE TRADERS\nINV# GW-2026-8842\nPARLE-G 24x65 = 1560\nAASHIRVAAD 10x210 = 2100\nFORTUNE OIL 15x125 = 1875\nGST: 276.75\nTOTAL: 5811.75',
    );
  }
}

enum OCRStatus { initial, scanning, review, completed, error }

class OCRState {
  final OCRStatus status;
  final OCRBillResult? result;
  final String? errorMessage;

  const OCRState({
    this.status = OCRStatus.initial,
    this.result,
    this.errorMessage,
  });

  OCRState copyWith({
    OCRStatus? status,
    OCRBillResult? result,
    String? errorMessage,
  }) {
    return OCRState(
      status: status ?? this.status,
      result: result ?? this.result,
      errorMessage: errorMessage,
    );
  }
}

final ocrControllerProvider = StateNotifierProvider<OCRController, OCRState>((ref) {
  final service = ref.watch(ocrServiceProvider);
  final inventoryController = ref.watch(inventoryControllerProvider.notifier);
  return OCRController(service, inventoryController);
});

class OCRController extends StateNotifier<OCRState> {
  final OCRService _service;
  final InventoryController _inventoryController;

  OCRController(this._service, this._inventoryController) : super(const OCRState());

  Future<void> scanBill({String? imagePath}) async {
    state = state.copyWith(status: OCRStatus.scanning, errorMessage: null);
    try {
      final billResult = await _service.scanBillImage(imagePath: imagePath);
      state = state.copyWith(status: OCRStatus.review, result: billResult);
    } catch (e) {
      state = state.copyWith(status: OCRStatus.error, errorMessage: 'OCR scan failed: $e');
    }
  }

  void updateItem(int index, OCRBillItem updatedItem) {
    if (state.result == null) return;
    final currentItems = List<OCRBillItem>.from(state.result!.items);
    if (index >= 0 && index < currentItems.length) {
      currentItems[index] = updatedItem;
      final newSubtotal = currentItems.fold(0.0, (sum, i) => sum + i.total);
      final newTotal = newSubtotal + state.result!.taxAmount;

      final updatedResult = state.result!.copyWith(
        items: currentItems,
        subtotal: newSubtotal,
        grandTotal: newTotal,
      );
      state = state.copyWith(result: updatedResult);
    }
  }

  Future<bool> commitBillToInventory() async {
    if (state.result == null) return false;
    state = state.copyWith(status: OCRStatus.scanning);

    try {
      for (final item in state.result!.items) {
        // Find existing product or add to inventory
        if (item.productName.contains('Parle-G')) {
          await _inventoryController.adjustStock('prod_001', item.quantity);
        } else if (item.productName.contains('Aashirvaad')) {
          await _inventoryController.adjustStock('prod_005', item.quantity);
        } else if (item.productName.contains('Fortune')) {
          await _inventoryController.adjustStock('prod_003', item.quantity);
        } else {
          // Add as new product
          await _inventoryController.addProduct(
            Product(
              id: '',
              name: item.productName,
              purchasePrice: item.unitPrice,
              sellingPrice: item.unitPrice * 1.2,
              currentStock: item.quantity,
              category: 'General',
              unit: item.unit,
            ),
          );
        }
      }

      state = state.copyWith(status: OCRStatus.completed);
      return true;
    } catch (e) {
      state = state.copyWith(status: OCRStatus.error, errorMessage: 'Failed to update stock: $e');
      return false;
    }
  }

  void reset() {
    state = const OCRState();
  }
}
