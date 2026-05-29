import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/firestore_service.dart';
import '../models/notification_model.dart';
import '../models/reminder_model.dart';
import 'package:provider/provider.dart';

class ProfileProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  // --- USER DATA ---
  String userName = "username";
  String name = "Jane Doe";
  String email = "jane@email.com";
  String role = "community_member";

  // --- TAGS ---
  List<String> dietaryTags = [];
  List<String> interestTags = [];

  bool isVerified = false;

  List<String> get tags => {...dietaryTags, ...interestTags}.toList();

  String? imagePath;

  // --- NOTIFICATIONS ---
  bool notifyNewMatches = true;
  bool notifyPickupReminders = true;
  int discoveryRadiusKm = 12;

  List<NotificationMessage> notifications = [];
  List<PickupReminder> pickupReminders = [];

  User? get user => FirebaseAuth.instance.currentUser;

  // list tags
  List<String> get allTags {
    return {...dietaryTags, ...interestTags}.toList();
  }

  // =====================================================
  // UPDATE PROFILE
  // =====================================================
  void updateProfile({
    required String name,
    required String userName,
    String? email,
    String? imagePath,
  }) {
    this.name = name;
    this.userName = userName;

    if (email != null) this.email = email;
    this.imagePath = imagePath;

    notifyListeners();
  }

  // load profile from firestore
  Future<void> loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final doc = await _firestoreService.getUserProfile(user.uid);

    if (!doc.exists) return;

    final data = doc.data() as Map<String, dynamic>;

    name = data["name"] ?? name;
    userName = data["userName"] ?? userName;
    email = data["email"] ?? email;
    role = data["role"] ?? role;
    isVerified = data["isVerified"] ?? isVerified;
    imagePath = data["imagePath"];

    dietaryTags = List<String>.from(data["dietaryTags"] ?? []);
    interestTags = List<String>.from(data["interestTags"] ?? []);

    final settings = Map<String, dynamic>.from(
      data["notificationSettings"] ?? {},
    );

    notifyNewMatches =
        settings["newMatchingItems"] as bool? ?? notifyNewMatches;
    notifyPickupReminders =
        settings["pickupReminders"] as bool? ?? notifyPickupReminders;
    discoveryRadiusKm =
        settings["discoveryRadiusKm"] as int? ?? discoveryRadiusKm;

    notifications = (data["notifications"] as List<dynamic>? ?? [])
        .map(
          (item) =>
              NotificationMessage.fromMap(Map<String, dynamic>.from(item)),
        )
        .toList();

    pickupReminders = (data["pickupReminders"] as List<dynamic>? ?? [])
        .map((item) => PickupReminder.fromMap(Map<String, dynamic>.from(item)))
        .toList();

    notifyListeners();
  }

  // save profile to firestore
  Future<void> saveProfile({
    required String name,
    required String userName,
    String? imagePath,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    await _firestoreService.updateUserProfile(user.uid, {
      "name": name,
      "userName": userName,
      "imagePath": imagePath,
      "dietaryTags": dietaryTags,
      "interestTags": interestTags,
    });

    updateProfile(name: name, userName: userName, imagePath: imagePath);
  }

  // save notification preferences to firestore
  Future<void> saveNotificationSettings({
    bool? notifyNewMatches,
    bool? notifyPickupReminders,
    int? discoveryRadiusKm,
  }) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    if (notifyNewMatches != null) {
      this.notifyNewMatches = notifyNewMatches;
    }

    if (notifyPickupReminders != null) {
      this.notifyPickupReminders = notifyPickupReminders;
    }

    if (discoveryRadiusKm != null) {
      this.discoveryRadiusKm = discoveryRadiusKm;
    }

    await _firestoreService.updateUserProfile(user.uid, {
      "notificationSettings": {
        "newMatchingItems": this.notifyNewMatches,
        "pickupReminders": this.notifyPickupReminders,
        "discoveryRadiusKm": this.discoveryRadiusKm,
      },
    });

    notifyListeners();
  }

  // add a local notification and persist it to firestore
  Future<void> addNotification(NotificationMessage message) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    notifications.insert(0, message);

    await _firestoreService.updateUserProfile(user.uid, {
      "notifications": notifications.map((note) => note.toMap()).toList(),
    });

    notifyListeners();
  }

  // mark a notification as read and persist the change
  Future<void> markNotificationRead(String id) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final index = notifications.indexWhere((note) => note.id == id);

    if (index == -1) return;

    notifications[index].isRead = true;

    await _firestoreService.updateUserProfile(user.uid, {
      "notifications": notifications.map((note) => note.toMap()).toList(),
    });

    notifyListeners();
  }

  // add a pickup reminder and persist it to firestore
  Future<void> addPickupReminder(PickupReminder reminder) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    pickupReminders.insert(0, reminder);

    await _firestoreService.updateUserProfile(user.uid, {
      "pickupReminders": pickupReminders.map((item) => item.toMap()).toList(),
    });

    notifyListeners();
  }

  // get reminders happening within the next hour
  List<PickupReminder> get upcomingReminders {
    final now = DateTime.now();
    final soon = now.add(const Duration(hours: 1));

    return pickupReminders
        .where(
          (reminder) =>
              !reminder.isCompleted &&
              reminder.pickupTime.isAfter(now) &&
              reminder.pickupTime.isBefore(soon),
        )
        .toList();
  }

  // mark a pickup reminder as completed and persist it to firestore
  Future<void> completeReminder(String id) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    final index = pickupReminders.indexWhere((reminder) => reminder.id == id);

    if (index == -1) return;

    pickupReminders[index].isCompleted = true;

    await _firestoreService.updateUserProfile(user.uid, {
      "pickupReminders": pickupReminders.map((item) => item.toMap()).toList(),
    });

    notifyListeners();
  }

  // =====================================================
  // VERIFY USER
  // =====================================================
  Future<void> verifyUser() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    // save verified status to firestore
    await _firestoreService.updateUserProfile(user.uid, {"isVerified": true});

    isVerified = true;
    notifyListeners();
  }

  // =====================================================
  // OPTIONAL: UNVERIFY (for testing/debug hehueh)
  // =====================================================
  Future<void> unverifyUser() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    // save unverified status to firestore
    await _firestoreService.updateUserProfile(user.uid, {"isVerified": false});

    isVerified = false;
    notifyListeners();
  }

  // =====================================================
  // UPDATE TAGS
  // =====================================================
  void setDietaryTags(List<String> tags) {
    dietaryTags = List.from(tags);
    notifyListeners();
    _saveTagsToFirestore();
  }

  void setInterestTags(List<String> tags) {
    interestTags = List.from(tags);
    notifyListeners();
    _saveTagsToFirestore();
  }

  Future<void> _saveTagsToFirestore() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await _firestoreService.updateUserProfile(user.uid, {
      "dietaryTags": dietaryTags,
      "interestTags": interestTags,
    });
  }
}
