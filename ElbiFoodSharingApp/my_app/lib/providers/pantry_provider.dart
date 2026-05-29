import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/post_model.dart';

class PantryProvider extends ChangeNotifier {
  // firestore instance
  final FirebaseFirestore db = FirebaseFirestore.instance;

  // local copy of pantry posts from firestore
  final List<PantryPost> _posts = [];

  // prevents duplicate firestore listeners
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _postsSubscription;

  bool _isLoading = false;
  String? _errorMessage;

  List<PantryPost> get posts => _posts;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // community pantry shows active posts that can still be tracked
  List<PantryPost> get communityPosts {
    return _posts.where((post) {
      final status = post.status.toLowerCase();
      return status == 'available' ||
          status == 'requested' ||
          status == 'reserved' ||
          status == 'completed';
    }).toList();
  }

  // community pantry only shows available posts
  List<PantryPost> get availablePosts {
    return _posts
        .where((post) => post.status.toLowerCase() == 'available')
        .toList();
  }

  // recipe suggestions
  List<String> get recipeSuggestions {
    final itemTitles = _posts.map((post) => post.title.toLowerCase()).toList();

    final List<String> suggestions = [];

    if (itemTitles.any((item) => item.contains("egg")) &&
        itemTitles.any((item) => item.contains("rice"))) {
      suggestions.add("Egg Fried Rice");
    }

    if (itemTitles.any((item) => item.contains("tomato")) &&
        itemTitles.any((item) => item.contains("egg"))) {
      suggestions.add("Tomato Omelette");
    }

    if (itemTitles.any((item) => item.contains("bread")) &&
        itemTitles.any((item) => item.contains("egg"))) {
      suggestions.add("French Toast");
    }

    if (itemTitles.any((item) => item.contains("rice")) &&
        itemTitles.any((item) => item.contains("tomato"))) {
      suggestions.add("Tomato Rice Bowl");
    }

    if (suggestions.isEmpty) {
      suggestions.add("No recipe suggestions yet");
    }

    return suggestions;
  }

  // fetch pantry posts from firestore
  void fetchPosts() {
    if (_postsSubscription != null) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _postsSubscription = db
        .collection('pantry_posts')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen(
          (snapshot) {
            _posts
              ..clear()
              ..addAll(
                snapshot.docs.map((doc) {
                  final data = doc.data();
                  return PantryPost.fromJson(data, doc.id);
                }),
              );

            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (e) {
            _isLoading = false;
            _errorMessage = 'Unable to load pantry posts.';
            debugPrint("FETCH POSTS ERROR: $e");
            notifyListeners();
          },
        );
  }

  // create pantry post
  Future<void> addPost(PantryPost post) async {
    try {
      await db.collection('pantry_posts').doc(post.id).set(post.toJson());
    } catch (e) {
      debugPrint("ADD POST ERROR: $e");
    }
  }

  // request available pantry post
  Future<void> requestPost({
    required String postId,
    required String requesterId,
    required String requesterName,
  }) async {
    try {
      await db.collection('pantry_posts').doc(postId).update({
        'status': 'requested',
        'requesterId': requesterId,
        'requesterName': requesterName,
        'requestedAt': Timestamp.now(),
      });
    } catch (e) {
      debugPrint("REQUEST POST ERROR: $e");
      rethrow;
    }
  }

  // reserve requested pantry post
  Future<void> reservePost({
    required String postId,
    required String requesterId,
  }) async {
    try {
      await db.collection('pantry_posts').doc(postId).update({
        'status': 'reserved',
        'reservedByUid': requesterId,
        'reservedAt': Timestamp.now(),
      });
    } catch (e) {
      debugPrint("RESERVE POST ERROR: $e");
      rethrow;
    }
  }

  // generate qr code data for reserved pantry post
  Future<String> generateQrCode(PantryPost post) async {
    final reservedByUid = post.reservedByUid;

    if (reservedByUid == null || reservedByUid.isEmpty) {
      throw Exception('No reserved user found for this item.');
    }

    final qrCodeData = 'hatid:${post.id}:$reservedByUid';

    try {
      await db.collection('pantry_posts').doc(post.id).update({
        'qrCodeData': qrCodeData,
      });

      return qrCodeData;
    } catch (e) {
      debugPrint("GENERATE QR ERROR: $e");
      rethrow;
    }
  }

  // complete exchange after valid qr scan
  Future<void> completeExchangeFromQr({
    required String scannedData,
    required String scannerUid,
  }) async {
    final parts = scannedData.split(':');

    if (parts.length != 3 || parts[0] != 'hatid') {
      throw Exception('Invalid QR code.');
    }

    final postId = parts[1];
    final reservedByUid = parts[2];

    if (scannerUid != reservedByUid) {
      throw Exception('This QR code is not assigned to this user.');
    }

    try {
      final postRef = db.collection('pantry_posts').doc(postId);
      final postSnapshot = await postRef.get();

      if (!postSnapshot.exists) {
        throw Exception('Pantry item not found.');
      }

      final data = postSnapshot.data();

      if (data == null) {
        throw Exception('Pantry item data is missing.');
      }

      final storedQrCodeData = data['qrCodeData'];
      final status = data['status'];

      if (status != 'reserved') {
        throw Exception('This item is not reserved.');
      }

      if (storedQrCodeData != scannedData) {
        throw Exception('QR code does not match this item.');
      }

      await postRef.update({'status': 'completed', 'exchangeCompleted': true});
    } catch (e) {
      debugPrint("COMPLETE EXCHANGE ERROR: $e");
      rethrow;
    }
  }

  Future<void> setMeetupTime({
    required String postId,
    required DateTime meetupTime,
  }) async {
    await db.collection('pantryPosts').doc(postId).update({
      'meetupTime': Timestamp.fromDate(meetupTime),
    });
  }

  // update pantry post
  Future<void> updatePost(PantryPost post) async {
    try {
      await db.collection('pantry_posts').doc(post.id).update(post.toJson());
    } catch (e) {
      debugPrint("UPDATE POST ERROR: $e");
    }
  }

  // delete pantry post
  Future<void> deletePost(String id) async {
    try {
      await db.collection('pantry_posts').doc(id).delete();
    } catch (e) {
      debugPrint("DELETE POST ERROR: $e");
    }
  }

  @override
  void dispose() {
    _postsSubscription?.cancel();
    super.dispose();
  }
}
