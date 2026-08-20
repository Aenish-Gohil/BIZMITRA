import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_text_field.dart';
import '../../../core/widgets/feedback_views.dart';
import '../controllers/expense_controller.dart';
import '../models/expense_model.dart';

class ExpensesScreen extends ConsumerWidget {
  const ExpensesScreen({super.key});

  void _showAddExpenseDialog(BuildContext context, WidgetRef ref, [Expense? expenseToEdit]) {
    final titleController = TextEditingController(text: expenseToEdit?.title ?? '');
    final amountController = TextEditingController(text: expenseToEdit != null ? expenseToEdit.amount.toString() : '');
    final notesController = TextEditingController(text: expenseToEdit?.notes ?? '');
    ExpenseCategory category = expenseToEdit?.category ?? ExpenseCategory.electricity;
    String paymentMethod = expenseToEdit?.paymentMethod ?? 'cash';

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: AppRadius.radiusLg),
              title: Text(
                expenseToEdit != null ? 'Edit Expense' : 'Add Store Expense',
                style: AppTypography.titleMedium.copyWith(fontWeight: FontWeight.w700),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppTextField(
                      label: 'Expense Title',
                      hintText: 'e.g. Electricity Bill, Shop Rent',
                      controller: titleController,
                      prefixIcon: Icons.receipt_outlined,
                      validator: (v) => Validators.validateRequired(v, 'Expense title'),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Amount (₹)',
                      hintText: 'e.g. 1500',
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefix: const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 14),
                        child: Text('₹', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      validator: (v) => Validators.validatePositiveAmount(v, 'Amount'),
                    ),
                    const SizedBox(height: 14),
                    Text('Category', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.radiusMd,
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<ExpenseCategory>(
                          value: category,
                          isExpanded: true,
                          items: ExpenseCategory.values.map((cat) {
                            return DropdownMenuItem(
                              value: cat,
                              child: Text(cat.displayName, style: AppTypography.bodyMedium),
                            );
                          }).toList(),
                          onChanged: (cat) {
                            if (cat != null) setDialogState(() => category = cat);
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text('Payment Mode', style: AppTypography.labelMedium.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Row(
                      children: ['cash', 'upi', 'bank'].map((mode) {
                        final isSel = paymentMethod == mode;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: Text(mode.toUpperCase()),
                            selected: isSel,
                            selectedColor: AppColors.primarySoft,
                            labelStyle: TextStyle(
                              color: isSel ? AppColors.primary : AppColors.textSecondary,
                              fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                            ),
                            onSelected: (_) => setDialogState(() => paymentMethod = mode),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    AppTextField(
                      label: 'Notes / Remarks',
                      hintText: 'e.g. Paid for August',
                      controller: notesController,
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final amt = double.tryParse(amountController.text.trim()) ?? 0.0;
                    if (titleController.text.trim().isNotEmpty && amt > 0) {
                      final expense = Expense(
                        id: expenseToEdit?.id ?? '',
                        title: titleController.text.trim(),
                        amount: amt,
                        category: category,
                        date: expenseToEdit?.date ?? DateTime.now(),
                        paymentMethod: paymentMethod,
                        notes: notesController.text.trim().isNotEmpty ? notesController.text.trim() : null,
                      );

                      if (expenseToEdit != null) {
                        await ref.read(expenseControllerProvider.notifier).updateExpense(expense);
                      } else {
                        await ref.read(expenseControllerProvider.notifier).addExpense(expense);
                      }

                      if (context.mounted) Navigator.of(context).pop();
                    }
                  },
                  child: const Text('Save Expense'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenseState = ref.watch(expenseControllerProvider);
    final expenses = expenseState.filteredExpenses;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Store Expenses', style: AppTypography.titleLarge),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.error,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Expense', style: TextStyle(fontWeight: FontWeight.w700)),
        onPressed: () => _showAddExpenseDialog(context, ref),
      ),
      body: Column(
        children: [
          // Total Expenses Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF7F1D1D), Color(0xFFB91C1C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Today's Store Expenses",
                      style: AppTypography.labelSmall.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      CurrencyFormatter.format(expenseState.todayExpensesTotal),
                      style: AppTypography.statNumberLarge.copyWith(color: Colors.white),
                    ),
                  ],
                ),
                Text(
                  'Total: ${CurrencyFormatter.format(expenseState.totalExpensesAmount)}',
                  style: AppTypography.labelMedium.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),

          // Search & Category Chips
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            color: AppColors.surface,
            child: TextField(
              onChanged: (val) => ref.read(expenseControllerProvider.notifier).setSearchQuery(val),
              decoration: InputDecoration(
                hintText: 'Search expense title or note...',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                filled: true,
                fillColor: AppColors.surfaceVariant,
                border: OutlineInputBorder(
                  borderRadius: AppRadius.radiusFull,
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Expenses List
          Expanded(
            child: expenseState.isLoading
                ? const LoadingView(message: 'Loading expenses...')
                : expenses.isEmpty
                    ? EmptyState(
                        title: 'No expenses recorded',
                        description: 'Track rent, electricity, freight and tea expenses for accurate profit calculations.',
                        icon: Icons.payments_outlined,
                        actionText: 'Add Expense',
                        onAction: () => _showAddExpenseDialog(context, ref),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                        itemCount: expenses.length,
                        itemBuilder: (context, index) {
                          final exp = expenses[index];
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10.0),
                            child: AppCard(
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.errorSoft,
                                      borderRadius: AppRadius.radiusMd,
                                    ),
                                    child: const Icon(Icons.receipt_long_rounded, color: AppColors.error, size: 22),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(exp.title, style: AppTypography.titleSmall.copyWith(fontWeight: FontWeight.w700)),
                                        Text(
                                          '${exp.category.displayName} • ${DateFormatter.formatDisplayDate(exp.date)}',
                                          style: AppTypography.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        CurrencyFormatter.format(exp.amount),
                                        style: AppTypography.statNumberSmall.copyWith(color: AppColors.error),
                                      ),
                                      Text(
                                        exp.paymentMethod.toUpperCase(),
                                        style: AppTypography.labelSmall.copyWith(fontSize: 10),
                                      ),
                                    ],
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.textMuted),
                                    onPressed: () async {
                                      final ok = await ConfirmationDialog.show(
                                        context,
                                        title: 'Delete Expense',
                                        message: 'Delete "${exp.title}"?',
                                        isDestructive: true,
                                      );
                                      if (ok) {
                                        ref.read(expenseControllerProvider.notifier).deleteExpense(exp.id);
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
