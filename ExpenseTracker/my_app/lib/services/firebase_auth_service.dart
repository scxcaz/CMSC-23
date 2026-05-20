import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthService {
  // stores the firebase authentication instance used for login and signup
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // stores the firestore instance used for saving user profile data
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // returns a stream that tells the app if a user is signed in or signed out
  Stream<User?> getAuthStateChanges() {
    return _auth.authStateChanges();
  }

  // returns the currently signed in user, if there is one
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // creates a new firebase auth account and saves the user's profile in firestore
  Future<String> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async {
    try {
      final UserCredential credential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      final User? user = credential.user;

      // stops the signup process if firebase did not return a user
      if (user == null) {
        return 'Failed to create user account.';
      }

      // saves user profile data in firestore without storing the password
      await _db.collection('users').doc(user.uid).set({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // firebase signs in new accounts automatically, so we sign out after signup
      await _auth.signOut();

      return 'Successfully created account! Please sign in.';
    } on FirebaseAuthException catch (e) {
      return _getAuthErrorMessage(e);
    } on FirebaseException catch (e) {
      return 'Firestore error: ${e.message}';
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  // signs in an existing user using firebase authentication
  Future<String> signIn({
    required String email,
    required String password,
  }) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);

      return 'Successfully signed in!';
    } on FirebaseAuthException catch (e) {
      return _getAuthErrorMessage(e);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  // signs out the currently signed in user
  Future<String> signOut() async {
    try {
      await _auth.signOut();

      return 'Successfully signed out!';
    } on FirebaseAuthException catch (e) {
      return _getAuthErrorMessage(e);
    } catch (e) {
      return 'Something went wrong. Please try again.';
    }
  }

  // converts firebase auth error codes into readable messages for the ui
  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'An account already exists for this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'user-not-found':
        return 'No account was found for this email.';
      case 'wrong-password':
        return 'The password you entered is incorrect.';
      case 'weak-password':
        return 'The password provided is too weak.';
      case 'invalid-credential':
        return 'The email or password is incorrect.';
      default:
        return e.message ?? 'Authentication failed. Please try again.';
    }
  }
}
