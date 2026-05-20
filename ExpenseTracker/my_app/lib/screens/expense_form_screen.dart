import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense_model.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';

class ExpenseFormScreen extends StatefulWidget {
  // stores the expense being edited, if the form is opened in edit mode
  final Expense? expense;

  const ExpenseFormScreen({super.key, this.expense});

  @override
  State<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends State<ExpenseFormScreen> {
  // stores the form key so we can validate all fields before saving
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // controls the value entered in the expense name field
  final TextEditingController _nameController = TextEditingController();

  // controls the value entered in the description field
  final TextEditingController _descriptionController = TextEditingController();

  // controls the value entered in the amount field
  final TextEditingController _amountController = TextEditingController();

  // stores the selected expense category from the dropdown
  String? _selectedCategory;

  // stores whether the expense has already been paid or not
  bool _isPaid = false;

  // stores the available categories for the expense dropdown
  final List<String> _categories = [
    'Food',
    'Transportation',
    'School',
    'Utilities',
    'Health',
    'Entertainment',
    'Others',
  ];

  // checks if the form is being used to edit an existing expense
  bool get _isEditing => widget.expense != null;

  @override
  void initState() {
    super.initState();

    // fills the form with existing values when editing an expense
    if (_isEditing) {
      final Expense expense = widget.expense!;

      _nameController.text = expense.name;
      _descriptionController.text = expense.description;
      _amountController.text = expense.amount.toString();
      _selectedCategory = expense.category;
      _isPaid = expense.isPaid;
    }
  }

  @override
  void dispose() {
    // disposes controllers to avoid memory leaks when leaving the screen
    _nameController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();

    super.dispose();
  }

  // validates the form and saves the expense to firestore
  Future<void> _saveExpense() async {
    // stops the save process if at least one field is invalid
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // stores the provider before the async operation to avoid context warnings
    final ExpenseProvider expenseProvider = context.read<ExpenseProvider>();

    // gets the currently signed in firebase user before saving the expense
    final User? currentUser = context.read<UserAuthProvider>().currentUser;

    // stops the save process if there is no signed in user
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in before saving expenses.')),
      );

      return;
    }

    // creates an expense object using the values from the form
    final Expense expense = Expense(
      id: widget.expense?.id,
      userId: widget.expense?.userId ?? currentUser.uid,
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim(),
      category: _selectedCategory!,
      amount: double.parse(_amountController.text.trim()),
      isPaid: _isPaid,

      // keeps the original creation date when editing an existing expense
      createdAt: widget.expense?.createdAt ?? DateTime.now(),
    );

    // chooses between adding a new expense and updating an existing one
    final String message = _isEditing
        ? await expenseProvider.updateExpense(expense)
        : await expenseProvider.addExpense(expense);

    // avoids using context if the screen was already removed
    if (!mounted) {
      return;
    }

    // shows a short message after saving the expense
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    // returns to the previous screen after saving
    Navigator.of(context).pop();
  }

  // checks if a text field has a value
  String? _validateRequiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  // checks if the amount field has a valid positive number
  String? _validateAmount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Amount is required';
    }

    final double? amount = double.tryParse(value.trim());

    if (amount == null) {
      return 'Enter a valid number';
    }

    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }

    return null;
  }

  @override
  Widget build(BuildContext context) {
    // changes the page title depending on whether the form is adding or editing
    final String pageTitle = _isEditing ? 'Edit Record' : 'New Record';

    // changes the subtitle depending on whether the form is adding or editing
    final String pageSubtitle = _isEditing
        ? 'Refine the details of this expense entry.'
        : 'Add a polished entry to your private ledger.';

    // changes the button label depending on whether the form is adding or editing
    final String buttonLabel = _isEditing ? 'Update Record' : 'Save Record';

    return Scaffold(
      appBar: AppBar(title: Text(pageTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // displays a short description of the form purpose
            Text(pageSubtitle, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 18),

            // contains the full expense form in a premium card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),

                // groups the input fields so they can be validated together
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // field for the required expense name
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Expense Name',
                          prefixIcon: Icon(Icons.edit_note_outlined),
                        ),
                        validator: (value) {
                          return _validateRequiredField(value, 'Expense name');
                        },
                      ),
                      const SizedBox(height: 16),

                      // field for the required short expense description
                      TextFormField(
                        controller: _descriptionController,
                        decoration: const InputDecoration(
                          labelText: 'Description',
                          prefixIcon: Icon(Icons.notes_outlined),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          return _validateRequiredField(value, 'Description');
                        },
                      ),
                      const SizedBox(height: 16),

                      // dropdown for the required expense category
                      DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem<String>(
                            value: category,
                            child: Text(category),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Category is required';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // field for the required expense amount
                      TextFormField(
                        controller: _amountController,
                        decoration: const InputDecoration(
                          labelText: 'Amount',
                          prefixText: '₱ ',
                          prefixIcon: Icon(Icons.payments_outlined),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: _validateAmount,
                      ),
                      const SizedBox(height: 18),

                      // displays the payment status selector
                      _PaymentStatusCard(
                        isPaid: _isPaid,
                        onChanged: (value) {
                          setState(() {
                            _isPaid = value;
                          });
                        },
                      ),
                      const SizedBox(height: 24),

                      // saves or updates the expense only after the form passes validation
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _saveExpense,
                          icon: const Icon(Icons.done_rounded),
                          label: Text(buttonLabel),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentStatusCard extends StatelessWidget {
  final bool isPaid;
  final ValueChanged<bool> onChanged;

  const _PaymentStatusCard({required this.isPaid, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        // toggles the payment status when the card is tapped
        onChanged(!isPaid);
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.mutedGold.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppTheme.mutedGold.withValues(alpha: 0.28)),
        ),
        child: Row(
          children: [
            // displays the payment status icon
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: isPaid ? AppTheme.deepGreen : AppTheme.warmWhite,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: AppTheme.deepGreen.withValues(alpha: 0.16),
                ),
              ),
              child: Icon(
                isPaid ? Icons.check_rounded : Icons.hourglass_empty_rounded,
                color: isPaid ? AppTheme.ivory : AppTheme.deepGreen,
              ),
            ),
            const SizedBox(width: 14),

            // displays the payment status text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isPaid ? 'Marked as paid' : 'Still unpaid',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Tap to change the payment status.',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),

            // displays the actual switch for the paid status
            Switch(
              value: isPaid,
              activeThumbColor: AppTheme.deepGreen,
              onChanged: onChanged,
            ),
          ],
        ),
      ),
    );
  }
}
