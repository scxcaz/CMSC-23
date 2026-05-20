import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../services/firebase_expense_service.dart';

class ExpenseProvider extends ChangeNotifier {
  // gives the provider access to all firestore-related expense operations
  final FirebaseExpenseService _firebaseService = FirebaseExpenseService();

  // stores the stream of expenses from firestore
  Stream<QuerySnapshot>? _expensesStream;

  // exposes the expenses stream so the ui can listen to firestore changes
  Stream<QuerySnapshot>? get expensesStream => _expensesStream;

  // gets the real-time expense stream owned by the signed in user
  void fetchExpensesByUser(String userId) {
    _expensesStream = _firebaseService.getExpensesByUser(userId);

    // tells listening widgets that the expenses stream is ready
    notifyListeners();
  }

  // clears the expense stream when there is no signed in user
  void clearExpenses() {
    _expensesStream = null;

    // tells listening widgets that the expense stream was cleared
    notifyListeners();
  }

  // sends a new expense to the firebase service
  Future<String> addExpense(Expense expense) async {
    final String message = await _firebaseService.addExpense(expense);

    // refreshes listeners after adding an expense
    notifyListeners();

    return message;
  }

  // sends an updated expense to the firebase service
  Future<String> updateExpense(Expense expense) async {
    final String message = await _firebaseService.updateExpense(expense);

    // refreshes listeners after updating an expense
    notifyListeners();

    return message;
  }

  // sends the selected expense id to the firebase service for deletion
  Future<String> deleteExpense(String id) async {
    final String message = await _firebaseService.deleteExpense(id);

    // refreshes listeners after deleting an expense
    notifyListeners();

    return message;
  }
}
