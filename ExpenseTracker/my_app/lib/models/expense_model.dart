import 'package:cloud_firestore/cloud_firestore.dart';

class Expense {
  // stores the firestore document id once the expense is fetched
  String? id;

  // stores the firebase uid of the user who owns this expense
  String userId;

  // stores the main name or title of the expense
  String name;

  // stores a short explanation of what the expense was for
  String description;

  // stores the selected category of the expense
  String category;

  // stores the amount spent for the expense
  double amount;

  // stores whether the expense has already been paid or not
  bool isPaid;

  // stores when the expense was created
  DateTime createdAt;

  Expense({
    this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.category,
    required this.amount,
    required this.isPaid,
    required this.createdAt,
  });

  // creates an expense object from firestore document data
  factory Expense.fromJson(Map<String, dynamic> json, String id) {
    return Expense(
      id: id,

      // uses an empty string if the firestore field is missing
      userId: json['userId'] ?? '',

      // uses an empty string if the firestore field is missing
      name: json['name'] ?? '',

      // uses an empty string if the firestore field is missing
      description: json['description'] ?? '',

      // uses an empty string if the firestore field is missing
      category: json['category'] ?? '',

      // converts firestore number values into double for consistent amount handling
      amount: (json['amount'] ?? 0).toDouble(),

      // uses false as the default paid status if the field is missing
      isPaid: json['isPaid'] ?? false,

      // converts firestore timestamp values into dart datetime values
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  // converts an expense object into a map that firestore can save
  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'name': name,
      'description': description,
      'category': category,
      'amount': amount,
      'isPaid': isPaid,

      // converts dart datetime into a firestore timestamp before saving
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // safely handles firestore timestamps, dart datetimes, and missing date values
  static DateTime _parseDateTime(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    }

    if (value is DateTime) {
      return value;
    }

    // uses the current time as fallback if createdAt is missing or invalid
    return DateTime.now();
  }
}
