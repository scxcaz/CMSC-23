import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // get the currently signed-in user
  User? get currentUser => _auth.currentUser;

  // listen to auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // create a new account using email and password
  Future<UserCredential> signUp({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  // sign in using email and password
  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
  }

  // sign out the current user
  Future<void> signOut() {
    return _auth.signOut();
  }
}