import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../models/post_model.dart';
import '../../../providers/pantry_provider.dart';
import '../../../theme/app_colors.dart';

class QrGeneratorScreen extends StatefulWidget {
  final PantryPost post;

  const QrGeneratorScreen({super.key, required this.post});

  @override
  State<QrGeneratorScreen> createState() => _QrGeneratorScreenState();
}

class _QrGeneratorScreenState extends State<QrGeneratorScreen> {
  String? _qrCodeData;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    // generate qr code only after the widget is mounted
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _generateQrCode();
    });
  }

  Future<void> _generateQrCode() async {
    try {
      // ask the provider to create and save the qr payload in firestore
      final qrCodeData = await context.read<PantryProvider>().generateQrCode(
        widget.post,
      );

      if (!mounted) return;

      // store the generated payload locally so the qr widget can render it
      setState(() {
        _qrCodeData = qrCodeData;
        _isLoading = false;
        _errorMessage = null;
      });
    } catch (_) {
      if (!mounted) return;

      // show a friendly message instead of exposing technical firestore errors
      setState(() {
        _isLoading = false;
        _errorMessage = 'Unable to generate QR code for this item.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: const Text('Exchange QR Code'),
      ),
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.blushLight, AppColors.cream, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: _buildContent(colorScheme),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(ColorScheme colorScheme) {
    // show loading while firestore is creating or retrieving qr data
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    // show error state if qr generation fails
    if (_errorMessage != null) {
      return _MessageCard(
        icon: Icons.error_outline,
        title: 'QR unavailable',
        message: _errorMessage!,
      );
    }

    final qrCodeData = _qrCodeData;

    // guard against empty qr payloads before rendering the qr widget
    if (qrCodeData == null || qrCodeData.isEmpty) {
      return const _MessageCard(
        icon: Icons.qr_code_2_outlined,
        title: 'QR unavailable',
        message: 'No QR code data was generated for this item.',
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          widget.post.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: colorScheme.primary,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Ask the receiver to scan this code during the exchange.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: colorScheme.onSurface.withValues(alpha: 0.78),
          ),
        ),

        const SizedBox(height: 28),

        // render the saved qr payload as a scannable qr image
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.90),
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: colorScheme.primary.withValues(alpha: 0.10),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: QrImageView(
            data: qrCodeData,
            version: QrVersions.auto,
            size: 240,
            backgroundColor: Colors.white,
          ),
        ),

        const SizedBox(height: 24),

        // explain why the qr code should only be scanned by the reserved user
        _MessageCard(
          icon: Icons.verified_outlined,
          title: 'Reserved for receiver',
          message:
              'This QR code can only be used by the user who reserved this item.',
        ),
      ],
    );
  }
}

class _MessageCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _MessageCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // reusable card for instructions, empty states, and errors
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.65)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 38, color: colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.78),
            ),
          ),
        ],
      ),
    );
  }
}
