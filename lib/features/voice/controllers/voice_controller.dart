import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../expenses/controllers/expense_controller.dart';
import '../../expenses/models/expense_model.dart';
import '../../inventory/controllers/inventory_controller.dart';
import '../../sales/controllers/sales_controller.dart';
import '../../sales/models/sale_model.dart';
import '../models/voice_model.dart';
import '../services/voice_service.dart';

class VoiceAssistantState {
  final VoiceState status;
  final String currentTranscript;
  final VoiceParsedCommand? parsedCommand;
  final String? successMessage;
  final String? errorMessage;

  const VoiceAssistantState({
    this.status = VoiceState.idle,
    this.currentTranscript = '',
    this.parsedCommand,
    this.successMessage,
    this.errorMessage,
  });

  bool get isListening => status == VoiceState.listening;
  bool get isProcessing => status == VoiceState.processing;
  bool get isConfirmation => status == VoiceState.confirmation;

  VoiceAssistantState copyWith({
    VoiceState? status,
    String? currentTranscript,
    VoiceParsedCommand? parsedCommand,
    String? successMessage,
    String? errorMessage,
  }) {
    return VoiceAssistantState(
      status: status ?? this.status,
      currentTranscript: currentTranscript ?? this.currentTranscript,
      parsedCommand: parsedCommand ?? this.parsedCommand,
      successMessage: successMessage,
      errorMessage: errorMessage,
    );
  }
}

final voiceControllerProvider =
    StateNotifierProvider<VoiceController, VoiceAssistantState>((ref) {
  final voiceService = ref.watch(voiceServiceProvider);
  final salesController = ref.watch(salesControllerProvider.notifier);
  final inventoryController = ref.watch(inventoryControllerProvider.notifier);
  final expenseController = ref.watch(expenseControllerProvider.notifier);

  return VoiceController(
    voiceService,
    salesController,
    inventoryController,
    expenseController,
  );
});

class VoiceController extends StateNotifier<VoiceAssistantState> {
  final VoiceService _voiceService;
  final SalesController _salesController;
  final InventoryController _inventoryController;
  final ExpenseController _expenseController;

  VoiceController(
    this._voiceService,
    this._salesController,
    this._inventoryController,
    this._expenseController,
  ) : super(const VoiceAssistantState());

  void startListening({String? samplePrompt}) async {
    state = state.copyWith(
      status: VoiceState.listening,
      currentTranscript: 'Listening...',
      parsedCommand: null,
      errorMessage: null,
      successMessage: null,
    );

    // Simulate voice capture
    await Future.delayed(const Duration(milliseconds: 1400));

    final recognizedText = samplePrompt ?? 'Ramesh ne 5 biscuit na packet ₹250 ma vechya';

    state = state.copyWith(
      status: VoiceState.processing,
      currentTranscript: recognizedText,
    );

    try {
      final parsed = await _voiceService.processVoiceCommand(recognizedText);
      state = state.copyWith(
        status: parsed.requiresConfirmation ? VoiceState.confirmation : VoiceState.success,
        parsedCommand: parsed,
        successMessage: parsed.requiresConfirmation ? null : parsed.explanation,
      );
    } catch (e) {
      state = state.copyWith(
        status: VoiceState.error,
        errorMessage: 'Failed to process voice command: $e',
      );
    }
  }

  Future<bool> executeConfirmedAction() async {
    final cmd = state.parsedCommand;
    if (cmd == null) return false;

    state = state.copyWith(status: VoiceState.processing);

    try {
      if (cmd.actionType == VoiceActionType.createSale) {
        final sale = Sale(
          id: '',
          invoiceNumber: '',
          date: DateTime.now(),
          items: [
            SaleItem(
              productId: 'prod_001',
              productName: cmd.productName ?? 'Parle-G Gold Biscuits (800g)',
              unitPrice: (cmd.amount ?? 250.0) / (cmd.quantity ?? 5),
              quantity: cmd.quantity ?? 5,
            ),
          ],
          subtotal: cmd.amount ?? 250.0,
          total: cmd.amount ?? 250.0,
          paymentMethod: PaymentMethod.credit,
          customerId: 'cust_001',
          customerName: cmd.customerName ?? 'Ramesh Patel',
          notes: 'Voice generated sale from transcript: "${cmd.rawTranscript}"',
        );
        await _salesController.recordSale(sale);

        state = state.copyWith(
          status: VoiceState.success,
          successMessage: 'Successfully recorded sale to ${cmd.customerName} for ₹${cmd.amount?.toInt()}!',
        );
        return true;
      } else if (cmd.actionType == VoiceActionType.addStock) {
        await _inventoryController.adjustStock('prod_001', cmd.quantity ?? 20);
        state = state.copyWith(
          status: VoiceState.success,
          successMessage: 'Added ${cmd.quantity} units to ${cmd.productName} stock!',
        );
        return true;
      } else if (cmd.actionType == VoiceActionType.recordExpense) {
        final expense = Expense(
          id: '',
          title: cmd.category ?? 'Electricity Bill',
          amount: cmd.amount ?? 1500.0,
          category: ExpenseCategory.electricity,
          date: DateTime.now(),
          paymentMethod: 'upi',
          notes: 'Recorded via Voice Assistant: "${cmd.rawTranscript}"',
        );
        await _expenseController.addExpense(expense);

        state = state.copyWith(
          status: VoiceState.success,
          successMessage: 'Recorded ₹${cmd.amount?.toInt()} for ${cmd.category} successfully!',
        );
        return true;
      }

      state = state.copyWith(status: VoiceState.idle);
      return true;
    } catch (e) {
      state = state.copyWith(
        status: VoiceState.error,
        errorMessage: 'Action failed: $e',
      );
      return false;
    }
  }

  void reset() {
    state = const VoiceAssistantState();
  }
}
