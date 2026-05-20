import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'expense_list_screen.dart';
import 'signin_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    // watches the auth provider so the ui can react to login and logout changes
    final Stream<User?> userStream = context
        .watch<UserAuthProvider>()
        .userStream;

    // listens to firebase auth changes and switches the displayed screen
    return StreamBuilder<User?>(
      stream: userStream,
      builder: (context, snapshot) {
        // shows an error message instead of crashing if auth checking fails
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Text('Authentication error: ${snapshot.error}'),
            ),
          );
        }

        // shows a loading indicator while firebase checks the current auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // shows the sign in screen when there is no signed in user
        if (!snapshot.hasData) {
          return const SignInScreen();
        }

        // shows the expense tracker only when a user is signed in
        return const ExpenseListScreen();
      },
    );
  }
}