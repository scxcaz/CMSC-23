import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  // stores the form key so all signup fields can be validated together
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // controls the value entered in the first name field
  final TextEditingController _firstNameController = TextEditingController();

  // controls the value entered in the last name field
  final TextEditingController _lastNameController = TextEditingController();

  // controls the value entered in the email field
  final TextEditingController _emailController = TextEditingController();

  // controls the value entered in the password field
  final TextEditingController _passwordController = TextEditingController();

  // stores whether the password is currently hidden or visible
  bool _isPasswordHidden = true;

  // stores whether firebase is currently processing the signup request
  bool _isLoading = false;

  @override
  void dispose() {
    // disposes controllers to avoid memory leaks when leaving the screen
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // checks if a required text field has a value
  String? _validateRequiredField(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }

    return null;
  }

  // validates the email field using a simple email pattern
  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email address is required';
    }

    final RegExp emailPattern = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailPattern.hasMatch(value.trim())) {
      return 'Enter a valid email address';
    }

    return null;
  }

  // validates the password based on the exercise requirements
  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Password must contain at least one lowercase letter';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Password must contain at least one uppercase letter';
    }

    if (!RegExp(r'\d').hasMatch(value)) {
      return 'Password must contain at least one digit';
    }

    if (!RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=/\\[\]~`]').hasMatch(value)) {
      return 'Password must contain at least one special character';
    }

    return null;
  }

  // validates the form and creates a firebase account for the user
  Future<void> _signUp() async {
    // stops the signup process if at least one field is invalid
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // stores the auth provider before the async operation to avoid context warnings
    final UserAuthProvider authProvider = context.read<UserAuthProvider>();

    setState(() {
      _isLoading = true;
    });

    final String message = await authProvider.signUp(
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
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

    // shows a short message after the signup attempt
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));

    // returns to the signin screen after creating an account
    if (message == 'Successfully created account! Please sign in.') {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Account')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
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

              // displays the main signup heading
              Text(
                'Create your ledger.',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(fontSize: 34),
              ),
              const SizedBox(height: 8),

              // explains what the signup form is for
              Text(
                'Set up your account so your expenses stay private and organized.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),

              // contains the signup form in a premium card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // field for the required first name
                        TextFormField(
                          controller: _firstNameController,
                          decoration: const InputDecoration(
                            labelText: 'First Name',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          textCapitalization: TextCapitalization.words,
                          validator: (value) {
                            return _validateRequiredField(value, 'First name');
                          },
                        ),
                        const SizedBox(height: 16),

                        // field for the required last name
                        TextFormField(
                          controller: _lastNameController,
                          decoration: const InputDecoration(
                            labelText: 'Last Name',
                            prefixIcon: Icon(Icons.badge_outlined),
                          ),
                          textCapitalization: TextCapitalization.words,
                          validator: (value) {
                            return _validateRequiredField(value, 'Last name');
                          },
                        ),
                        const SizedBox(height: 16),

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

                        // field for the required secure password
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
                        const SizedBox(height: 14),

                        // explains the password rules to the user before submission
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.mutedGold.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: AppTheme.mutedGold.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Text(
                            'Password must be at least 6 characters and include uppercase, lowercase, digit, and special character.',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                        const SizedBox(height: 24),

                        // creates the user account after the form passes validation
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _isLoading ? null : _signUp,
                            icon: _isLoading
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.person_add_alt_1_rounded),
                            label: Text(
                              _isLoading
                                  ? 'Creating Account...'
                                  : 'Create Account',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),

              // returns users to the signin screen if they already have an account
              Center(
                child: TextButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          Navigator.of(context).pop();
                        },
                  child: const Text('Already have an account? Sign in'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
