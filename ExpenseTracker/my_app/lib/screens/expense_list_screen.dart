import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense_model.dart';
import '../providers/auth_provider.dart';
import '../providers/expense_provider.dart';
import '../theme/app_theme.dart';
import 'expense_detail_screen.dart';
import 'expense_form_screen.dart';

class ExpenseListScreen extends StatefulWidget {
  const ExpenseListScreen({super.key});

  @override
  State<ExpenseListScreen> createState() => _ExpenseListScreenState();
}

class _ExpenseListScreenState extends State<ExpenseListScreen> {
  // stores the user id currently loaded in the expense stream
  String? _loadedUserId;

  // signs out the current user and returns them to the signin screen
  Future<void> _signOut(BuildContext context) async {
    // stores the auth provider before the async operation to avoid context warnings
    final UserAuthProvider authProvider = context.read<UserAuthProvider>();

    final String message = await authProvider.signOut();

    // avoids using context if the screen was already removed
    if (!context.mounted) {
      return;
    }

    // shows a short message after signing out
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // loads the signed in user's expenses if the loaded stream belongs to another user
  void _loadExpensesForUser(ExpenseProvider expenseProvider, String userId) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // stops if the screen was removed before the callback runs
      if (!mounted) {
        return;
      }

      // stops if the correct user's expenses are already loaded
      if (_loadedUserId == userId && expenseProvider.expensesStream != null) {
        return;
      }

      // fetches only the expenses owned by the signed in user
      expenseProvider.fetchExpensesByUser(userId);

      // marks the signed in user as the currently loaded expense owner
      setState(() {
        _loadedUserId = userId;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // gets the currently signed in firebase user
    final User? currentUser = context.watch<UserAuthProvider>().currentUser;

    // watches the provider so the ui can rebuild when the expense stream is ready
    final ExpenseProvider expenseProvider = context.watch<ExpenseProvider>();

    // stores the current expenses stream for the signed in user
    final Stream<QuerySnapshot>? expensesStream =
        expenseProvider.expensesStream;

    // shows a safe fallback if the expense list is opened without a signed in user
    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('Please sign in to view your expenses.')),
      );
    }

    // requests the expense stream for the currently signed in user
    _loadExpensesForUser(expenseProvider, currentUser.uid);

    // checks if the loaded stream belongs to the current user
    final bool isCurrentUserStreamLoaded = _loadedUserId == currentUser.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expense Ledger'),
        actions: [
          // signs out the current user
          IconButton(
            tooltip: 'Sign out',
            onPressed: () {
              _signOut(context);
            },
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),

      // listens to real-time updates from the signed in user's expenses
      body: expensesStream == null || !isCurrentUserStreamLoaded
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: expensesStream,
              builder: (context, snapshot) {
                // shows an error message instead of crashing if firestore fails
                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error loading expenses: ${snapshot.error}'),
                  );
                }

                // shows a loading indicator while waiting for firestore data
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                // stores the current list of firestore documents
                final List<QueryDocumentSnapshot> docs =
                    snapshot.data?.docs ?? [];

                // converts firestore documents into expense objects
                final List<Expense> expenses = docs.map((doc) {
                  final Map<String, dynamic> data =
                      doc.data() as Map<String, dynamic>;

                  return Expense.fromJson(data, doc.id);
                }).toList();

                // sorts expenses locally so newest records still appear first
                expenses.sort((first, second) {
                  return second.createdAt.compareTo(first.createdAt);
                });

                // calculates the total amount of all saved expenses
                final double totalAmount = expenses.fold(
                  0,
                  (runningTotal, expense) => runningTotal + expense.amount,
                );

                // counts all expenses that are already marked as paid
                final int paidCount = expenses.where((expense) {
                  return expense.isPaid;
                }).length;

                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // gives the page a more personal and premium introduction
                            Text(
                              'Your private expense record',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 8),

                            // displays the main page heading
                            Text(
                              'Track spending with clarity.',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 20),

                            // displays a quick summary of the current expense records
                            _ExpenseSummaryCard(
                              totalAmount: totalAmount,
                              expenseCount: expenses.length,
                              paidCount: paidCount,
                            ),
                          ],
                        ),
                      ),
                    ),

                    // shows a refined empty state if there are no saved expenses yet
                    if (expenses.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: _EmptyExpenseState(),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                        sliver: SliverList.separated(
                          itemCount: expenses.length,
                          separatorBuilder: (context, index) {
                            return const SizedBox(height: 12);
                          },
                          itemBuilder: (context, index) {
                            final Expense expense = expenses[index];

                            return _ExpenseCard(expense: expense);
                          },
                        ),
                      ),
                  ],
                );
              },
            ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // opens the form screen where users can add a new expense
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const ExpenseFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Expense'),
      ),
    );
  }
}

class _ExpenseSummaryCard extends StatelessWidget {
  final double totalAmount;
  final int expenseCount;
  final int paidCount;

  const _ExpenseSummaryCard({
    required this.totalAmount,
    required this.expenseCount,
    required this.paidCount,
  });

  @override
  Widget build(BuildContext context) {
    // calculates the number of unpaid expenses from the total and paid count
    final int unpaidCount = expenseCount - paidCount;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.deepGreen,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppTheme.deepGreen.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // labels the total amount shown in the summary card
          Text(
            'Total Recorded',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.ivory.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 8),

          // displays the total amount of all expenses
          Text(
            '₱${totalAmount.toStringAsFixed(2)}',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              color: AppTheme.ivory,
              fontSize: 34,
            ),
          ),
          const SizedBox(height: 20),

          // displays small supporting statistics for the expense list
          Row(
            children: [
              _SummaryPill(
                label: '$expenseCount entries',
                icon: Icons.receipt_long_outlined,
              ),
              const SizedBox(width: 10),
              _SummaryPill(
                label: '$paidCount paid',
                icon: Icons.check_circle_outline,
              ),
              const SizedBox(width: 10),
              _SummaryPill(
                label: '$unpaidCount unpaid',
                icon: Icons.pending_outlined,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SummaryPill extends StatelessWidget {
  final String label;
  final IconData icon;

  const _SummaryPill({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.ivory.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppTheme.mutedGold.withValues(alpha: 0.26)),
      ),
      child: Row(
        children: [
          // displays the supporting stat icon
          Icon(icon, color: AppTheme.mutedGold, size: 15),
          const SizedBox(width: 5),

          // displays the supporting stat label
          Text(
            label,
            style: const TextStyle(
              color: AppTheme.ivory,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpenseCard extends StatelessWidget {
  final Expense expense;

  const _ExpenseCard({required this.expense});

  @override
  Widget build(BuildContext context) {
    // stores the display text for the paid status badge
    final String statusText = expense.isPaid ? 'Paid' : 'Unpaid';

    // stores the display icon for the paid status badge
    final IconData statusIcon = expense.isPaid
        ? Icons.check_circle_outline
        : Icons.schedule_outlined;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          // opens the details page for the selected expense
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ExpenseDetailScreen(expense: expense),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              // displays a premium category marker for the expense
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.mutedGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_outlined,
                  color: AppTheme.deepGreen,
                ),
              ),
              const SizedBox(width: 14),

              // displays the main information of the expense
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // displays the expense name
                    Text(
                      expense.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 5),

                    // displays the category and payment status
                    Text(
                      '${expense.category} • $statusText',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // displays the amount and status icon on the right side
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '₱${expense.amount.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Icon(
                    statusIcon,
                    size: 18,
                    color: expense.isPaid
                        ? AppTheme.deepGreen
                        : AppTheme.softBrown,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyExpenseState extends StatelessWidget {
  const _EmptyExpenseState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // displays a soft empty state icon
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: AppTheme.mutedGold.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              color: AppTheme.deepGreen,
              size: 34,
            ),
          ),
          const SizedBox(height: 20),

          // displays the empty state title
          Text(
            'No expenses yet',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),

          // displays a short message explaining what to do next
          Text(
            'Start your ledger by adding your first recorded expense.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
