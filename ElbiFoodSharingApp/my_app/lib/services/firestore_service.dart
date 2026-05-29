import "package:cloud_firestore/cloud_firestore.dart";

// handles all Firestore interactions for the app
class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // creates a new item document in Firestore
  Future<void> createItem(Map<String, dynamic> data) async {
    await _db.collection("items").add(data);
  }

  // fetches all items from Firestore
  Stream<QuerySnapshot> getItems() {
    return _db.collection("items").snapshots();
  }

  // updates an existing item document
  Future<void> updateItem(String id, Map<String, dynamic> data) async {
    await _db.collection("items").doc(id).update(data);
  }

  // deletes an item document
  Future<void> deleteItem(String id) async {
    await _db.collection("items").doc(id).delete();
  }

  // create the user profile document if it does not exist yet
  Future<void> createUserProfile(String uid, Map<String, dynamic> data) async {
    await _db.collection("users").doc(uid).set(data, SetOptions(merge: true));
  }

  // get user profile
  Future<DocumentSnapshot> getUserProfile(String uid) async {
    return await _db.collection("users").doc(uid).get();
  }

  // update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    // create the profile document if it does not exist yet
    await _db.collection("users").doc(uid).set(data, SetOptions(merge: true));
  }

  // delete user profile
  Future<void> deleteUserProfile(String uid) async {
    await _db.collection("users").doc(uid).delete();
  }

  // get all user profiles (used for matching notifications)
  Future<List<QueryDocumentSnapshot>> getAllUserProfiles() async {
    final snapshot = await _db.collection('users').get();
    return snapshot.docs;
  }

  // append a notification for another user
  Future<void> addUserNotification(String uid, Map<String, dynamic> notificationData) async {
    await _db.collection('users').doc(uid).update({
      'notifications': FieldValue.arrayUnion([notificationData]),
    });
  }

  // append a pickup reminder for another user
  Future<void> addUserReminder(String uid, Map<String, dynamic> reminderData) async {
    await _db.collection('users').doc(uid).update({
      'pickupReminders': FieldValue.arrayUnion([reminderData]),
    });
  }
}
