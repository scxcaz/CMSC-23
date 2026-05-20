import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/firebase_auth_service.dart';

class UserAuthProvider extends ChangeNotifier {
  // gives the provider access to all firebase authentication operations
  final FirebaseAuthService _authService = FirebaseAuthService();

  // stores the stream that watches if the user is signed in or signed out
  late Stream<User?> _userStream;

  UserAuthProvider() {
    // prepares the auth stream as soon as the provider is created
    fetchAuthentication();
  }

  // exposes the auth stream so the ui can react to sign in and sign out changes
  Stream<User?> get userStream => _userStream;

  // exposes the currently signed in user, if one exists
  User? get currentUser => _authService.getCurrentUser();

  // gets the real-time authentication stream from firebase auth
  void fetchAuthentication() {
    _userStream = _authService.getAuthStateChanges();

    // tells listening widgets that the auth stream is ready
    notifyListeners();
  }

  // sends signup details to the auth service
  Future<String> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    final String message = await _authService.signUp(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
    );

    // refreshes listeners after the signup attempt
    notifyListeners();

    return message;
  }

  // sends login details to the auth service
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    final String message = await _authService.signIn(
      email: email,
      password: password,
    );

    // refreshes listeners after the signin attempt
    notifyListeners();

    return message;
  }

  // signs out the currently signed in user
  Future<String> signOut() async {
    final String message = await _authService.signOut();

    // refreshes listeners after signing out
    notifyListeners();

    return message;
  }
}
