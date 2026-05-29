import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _ctrl;
  late Animation<double>    _logoOpacity;
  late Animation<Alignment> _logoAlign;
  late Animation<double>    _logoScale;
  late Animation<double>    _cardOpacity;
  late Animation<Offset>    _cardSlide;

  final emailController    = TextEditingController();
  final passwordController = TextEditingController();
  final authService        = AuthService();
  bool isLoading    = false;
  bool hidePassword = true;

  @override
  void initState() {
    super.initState();

    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _logoOpacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.00, 0.35, curve: Curves.easeOut),
    ));
    _logoScale = Tween<double>(begin: 0.75, end: 1).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.00, 0.40, curve: Curves.easeOutBack),
    ));

    _logoAlign = AlignmentTween(
      begin: Alignment.center,
      end: const Alignment(0, -0.68),
    ).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.25, 0.72, curve: Curves.easeInOutCubic),
    ));

    _cardOpacity = Tween<double>(begin: 0, end: 1).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.58, 1.00, curve: Curves.easeOut),
    ));
    _cardSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _ctrl,
      curve: const Interval(0.58, 1.00, curve: Curves.easeOutCubic),
    ));

    Future.delayed(const Duration(milliseconds: 180), () {
      if (mounted) _ctrl.forward();
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> login() async {
    final email    = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      _showMessage('Please fill all required fields.');
      return;
    }
    setState(() => isLoading = true);
    try {
      await authService.signIn(email: email, password: password);
      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      _showMessage(_getAuthErrorMessage(e));
    } catch (_) {
      if (!mounted) return;
      _showMessage('Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  void _showMessage(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':       return 'Please enter a valid email address.';
      case 'user-not-found':      return 'No account found with this email.';
      case 'wrong-password':
      case 'invalid-credential':  return 'Incorrect email or password.';
      case 'user-disabled':       return 'This account has been disabled.';
      default:                    return 'Login failed. Please check your details and try again.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset('assets/background.png', fit: BoxFit.cover),

          AnimatedBuilder(
            animation: _ctrl,
            builder: (_, child) => Align(
              alignment: _logoAlign.value,
              child: FadeTransition(
                opacity: _logoOpacity,
                child: ScaleTransition(scale: _logoScale, child: child),
              ),
            ),
            child: Image.asset('assets/logo.png', width: 200, fit: BoxFit.contain),
          ),

          Align(
            alignment: const Alignment(0, 0.28),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: FadeTransition(
                opacity: _cardOpacity,
                child: SlideTransition(
                  position: _cardSlide,
                  child: _GlassCard(child: _buildFields(cs)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFields(ColorScheme cs) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('Welcome back',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
        const SizedBox(height: 4),
        const Text('Sign in to continue sharing food with the community.',
            style: TextStyle(fontSize: 13, color: Colors.black54)),
        const SizedBox(height: 22),

        TextField(
          controller: emailController,
          keyboardType: TextInputType.emailAddress,
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          decoration: _input(label: 'Email', hint: 'you@email.com', icon: Icons.email_outlined),
        ),
        const SizedBox(height: 14),

        TextField(
          controller: passwordController,
          obscureText: hidePassword,
          style: const TextStyle(color: Colors.black87, fontSize: 14),
          decoration: _input(label: 'Password', hint: '••••••••', icon: Icons.lock_outline)
              .copyWith(
            suffixIcon: IconButton(
              icon: Icon(
                hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                color: Colors.black38, size: 20,
              ),
              onPressed: () => setState(() => hidePassword = !hidePassword),
            ),
          ),
        ),
        const SizedBox(height: 24),

        SizedBox(
          height: 50,
          child: ElevatedButton(
            onPressed: isLoading ? null : login,
            style: ElevatedButton.styleFrom(
              backgroundColor: cs.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: isLoading
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Sign In',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ),
        ),
        const SizedBox(height: 12),

        Center(
          child: TextButton(
            onPressed: isLoading ? null : () => Navigator.pushNamed(context, '/signup'),
            child: RichText(
              text: TextSpan(
                style: const TextStyle(fontSize: 13, color: Colors.black54),
                children: [
                  const TextSpan(text: "Don't have an account? "),
                  TextSpan(
                    text: 'Create one',
                    style: TextStyle(fontWeight: FontWeight.w700, color: cs.primary),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.20),
            blurRadius: 36,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: Colors.white.withValues(alpha: 0.15),
            blurRadius: 0,
            spreadRadius: 1,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.white.withValues(alpha: 0.14),
                  Colors.white.withValues(alpha: 0.05),
                ],
              ),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.40),
                width: 1.2,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: 0, left: 32, right: 32, height: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: [
                        Colors.transparent,
                        Colors.white.withValues(alpha: 0.80),
                        Colors.transparent,
                      ]),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 26, 22, 26),
                  child: child,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

InputDecoration _input({
  required String label,
  required String hint,
  required IconData icon,
}) =>
    InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Colors.black54, fontSize: 13),
      hintStyle:  const TextStyle(color: Colors.black38, fontSize: 13),
      prefixIcon: Icon(icon, color: Colors.black45, size: 20),
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.32),
      contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.55)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.90), width: 1.5),
      ),
    );