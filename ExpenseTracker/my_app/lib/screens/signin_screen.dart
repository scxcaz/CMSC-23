import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'signup_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  // stores the form key so all signin fields can be validated together
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // controls the value entered in the email field
  final TextEditingController _emailController = TextEditingController();

  // controls the value entered in the password field
  final TextEditingController _passwordController = TextEditingController();

  // stores whether the password is currently hidden or visible
  bool _isPasswordHidden = true;

  // stores whether firebase is currently processing the signin request
  bool _isLoading = false;

  @override
  void dispose() {
    // disposes controllers to avoid memory leaks when leaving the screen
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // validates the email field using a simple email pattern
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }

    final RegExp emailPattern = RegExp(
      r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$',
    );

    if (!emailPattern.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  // checks if the password field has a value before signing in
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    return null;
  }

  // validates the form and signs in the user using firebase authentication
  Future<void> _signIn() async {
    // stops the signin process if at least one field is invalid
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // stores the auth provider before the async operation to avoid context warnings
    final UserAuthProvider authProvider = context.read<UserAuthProvider>();

    setState(() {
      _isLoading = true;
    });

    final String message = await authProvider.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    // avoids using context if the screen was already removed
    if (!mounted) {
      return;
    }

    setState(() {
      _isLoading = false;
    });

    // shows a short message after the signin attempt
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // opens the signup screen for users who do not have an account yet
  void _openSignUpScreen() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SignUpScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // displays the app name in a premium header style
              Text(
                'Expense Ledger',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppTheme.mutedGold,
                      letterSpacing: 1.2,
                    ),
              ),
              const SizedBox(height: 10),

              // displays the main signin heading
              Text(
                'Welcome back.',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontSize: 36,
                    ),
              ),
              const SizedBox(height: 8),

              // displays a short explanation of the signin page
              Text(
                'Sign in to continue managing your private expense records.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 28),

              // contains the signin form in a premium card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // field for the required email address
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                            prefixIcon: Icon(Icons.mail_outline),
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: _validateEmail,
                        ),
                        const SizedBox(height: 16),

                        // field for the required password
                        TextFormField(
                          controller: _passwordController,
                          decoration: InputDecoration(
                            labelText: 'Password',
                            prefixIcon: const Icon(Icons.lock_outline),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  _isPasswordHidden = !_isPasswordHidden;
                                });
                              },
                              icon: Icon(
                                _isPasswordHidden
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                            ),
                          ),
                          obscureText: _isPasswordHidden,
                          validator: _validatePassword,
                        ),
                        const SizedBox(height: 24),

                        // signs in the user after the form passes validation
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _isLoading ? null : _signIn,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.login_rounded),
                            label: Text(
                              _isLoading ? 'Signing In...' : 'Sign In',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // gives users a way to open the signup screen
              Center(
                child: TextButton(
                  onPressed: _openSignUpScreen,
                  child: const Text(
                    'No account yet? Create one',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}