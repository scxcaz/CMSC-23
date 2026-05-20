import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/expense_model.dart';

class FirebaseExpenseService {
  // stores the firestore database instance used by the service
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // stores the name of the firestore collection for expenses
  final String _collectionName = 'expenses';

  // returns a real-time stream of expense documents owned by the signed in user
  Stream<QuerySnapshot> getExpensesByUser(String userId) {
    return _db
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
        .snapshots();
  }

  // adds a new expense document to the expenses collection
  Future<String> addExpense(Expense expense) async {
    try {
      await _db.collection(_collectionName).add(expense.toJson());

      return 'Successfully added expense!';
    } on FirebaseException catch (e) {
      return 'Failed to add expense: ${e.code} - ${e.message}';
    }
  }

  // updates an existing expense document using its firestore document id
  Future<String> updateExpense(Expense expense) async {
    try {
      await _db
          .collection(_collectionName)
          .doc(expense.id)
          .update(expense.toJson());

      return 'Successfully updated expense!';
    } on FirebaseException catch (e) {
      return 'Failed to update expense: ${e.code} - ${e.message}';
    }
  }

  // deletes an existing expense document using its firestore document id
  Future<String> deleteExpense(String id) async {
    try {
      await _db.collection(_collectionName).doc(id).delete();

      return 'Successfully deleted expense!';
    } on FirebaseException catch (e) {
      return 'Failed to delete expense: ${e.code} - ${e.message}';
    }
  }
}
