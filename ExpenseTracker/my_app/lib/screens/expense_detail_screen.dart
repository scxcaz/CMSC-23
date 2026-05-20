import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import 'expense_form_screen.dart';

class ExpenseDetailScreen extends StatefulWidget {
  final Expense expense;

  const ExpenseDetailScreen({super.key, required this.expense});

  @override
  State<ExpenseDetailScreen> createState() => _ExpenseDetailScreenState();
}

class _ExpenseDetailScreenState extends State<ExpenseDetailScreen> {
  // stores the currently displayed expense on the details screen
  late Expense _expense;

  @override
  void initState() {
    super.initState();

    // copies the selected expense so the details screen can access it locally
    _expense = widget.expense;
  }

  // opens the form screen and returns to the list after editing
  Future<void> _openEditScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ExpenseFormScreen(expense: _expense),
      ),
    );

    // stops if the details screen was removed while editing
    if (!mounted) {
      return;
    }

    // returns to the list screen so the stream shows the updated firestore values
    Navigator.of(context).pop();
  }

  // shows a confirmation dialog before deleting the selected expense
  Future<void> _showDeleteConfirmation(BuildContext context) async {
    // stores the provider before any async gap to avoid context warnings
    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();

    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Record'),
          content: Text('Are you sure you want to delete ${_expense.name}?'),
          actions: [
            // closes the dialog without deleting the expense
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Cancel'),
            ),

            // confirms that the selected expense should be deleted
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    // stops the delete process if the screen was removed while the dialog was open
    if (!context.mounted) {
      return;
    }

    // stops the delete process if the user cancels the dialog
    if (shouldDelete != true) {
      return;
    }

    // stores the selected expense id before sending it to the provider
    final String? expenseId = _expense.id;

    // stops the delete process if the expense has no firestore id
    if (expenseId == null) {
      return;
    }

    // sends the selected expense id to the provider for deletion
    final String message = await expenseProvider.deleteExpense(expenseId);

    // avoids using context if the screen was already removed after deleting
    if (!context.mounted) {
      return;
    }

    // shows a short message after deleting the expense
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    // returns to the list screen after deleting the expense
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    // stores the formatted created date for display
    final String createdDate =
        '${_expense.createdAt.month}/${_expense.createdAt.day}/${_expense.createdAt.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Ledger Entry')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // introduces the details page with a refined subtitle
            Text(
              'A closer look at this recorded expense.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 18),

            // displays the main expense details in a premium card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppTheme.deepGreen,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.deepGreen.withValues(alpha: 0.16),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // displays the category as a small premium label
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.mutedGold.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppTheme.mutedGold.withValues(alpha: 0.32),
                      ),
                    ),
                    child: Text(
                      _expense.category,
                      style: const TextStyle(
                        color: AppTheme.ivory,
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),

                  // displays the main expense name
                  Text(
                    _expense.name,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.ivory,
                      fontSize: 32,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // displays the amount in a prominent format
                  Text(
                    '₱${_expense.amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppTheme.mutedGold,
                      fontSize: 38,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // displays the payment status in the hero card
                  _StatusBadge(isPaid: _expense.isPaid),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // displays the supporting details of the selected expense
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // displays the description entered by the user
                    _DetailTile(
                      icon: Icons.notes_outlined,
                      label: 'Description',
                      value: _expense.description,
                    ),
                    const Divider(height: 28),

                    // displays the payment status as text
                    _DetailTile(
                      icon: _expense.isPaid
                          ? Icons.check_circle_outline
                          : Icons.schedule_outlined,
                      label: 'Payment Status',
                      value: _expense.isPaid ? 'Paid' : 'Unpaid',
                    ),
                    const Divider(height: 28),

                    // displays when the expense was created
                    _DetailTile(
                      icon: Icons.calendar_month_outlined,
                      label: 'Created At',
                      value: createdDate,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // opens the form screen with the selected expense values loaded
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _openEditScreen,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit Record'),
              ),
            ),
            const SizedBox(height: 12),

            // shows a confirmation dialog before deleting the expense
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red.shade700,
                  side: BorderSide(
                    color: Colors.red.shade700.withValues(alpha: 0.35),
                  ),
                ),
                onPressed: () {
                  _showDeleteConfirmation(context);
                },
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete Record'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isPaid;

  const _StatusBadge({required this.isPaid});

  @override
  Widget build(BuildContext context) {
    // stores the status text shown in the badge
    final String label = isPaid ? 'Paid and settled' : 'Awaiting payment';

    // stores the status icon shown in the badge
    final IconData icon = isPaid
        ? Icons.check_circle_outline
        : Icons.hourglass_empty_outlined;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.ivory.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.mutedGold.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // displays the payment status icon
          Icon(icon, color: AppTheme.mutedGold, size: 18),
          const SizedBox(width: 8),

          // displays the payment status label
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.ivory,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // displays the icon beside the detail field
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.mutedGold.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Icon(icon, color: AppTheme.deepGreen, size: 21),
        ),
        const SizedBox(width: 14),

        // displays the label and value of the detail field
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // displays the field label
              Text(label, style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 4),

              // displays the field value
              Text(value, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      ],
    );
  }
}
