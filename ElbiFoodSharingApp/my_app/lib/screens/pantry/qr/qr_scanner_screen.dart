import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';

import '../../../providers/pantry_provider.dart';
import '../../../theme/app_colors.dart';

class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  final MobileScannerController _scannerController = MobileScannerController();

  bool _isProcessing = false;

  Future<void> _handleScan(String? scannedData) async {
    // prevent repeated scans while firestore is still updating
    if (_isProcessing) return;

    // ignore empty or unreadable qr values
    if (scannedData == null || scannedData.trim().isEmpty) {
      _showMessage('Invalid QR code. Please try again.');
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;

    // only logged-in receivers can complete an exchange
    if (currentUser == null) {
      _showMessage('Please log in before scanning an exchange QR code.');
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    try {
      // validate the scanned qr payload and complete the exchange in firestore
      await context.read<PantryProvider>().completeExchangeFromQr(
        scannedData: scannedData.trim(),
        scannerUid: currentUser.uid,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Exchange completed successfully.')),
      );

      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;

      // show a user-friendly message instead of exposing raw validation errors
      _showMessage('Invalid QR code or this item is not assigned to you.');

      setState(() {
        _isProcessing = false;
      });
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    // release the camera when leaving the scanner screen
    _scannerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.cream,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: const Text('Scan Exchange QR'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.blushLight, AppColors.cream, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                child: _InstructionCard(colorScheme: colorScheme),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: Stack(
                      children: [
                        // camera preview and qr detection area
                        MobileScanner(
                          controller: _scannerController,
                          onDetect: (capture) {
                            final barcode = capture.barcodes.firstOrNull;
                            _handleScan(barcode?.rawValue);
                          },
                        ),

                        // soft overlay to make the scanner feel intentional
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  width: 3,
                                ),
                                borderRadius: BorderRadius.circular(28),
                              ),
                            ),
                          ),
                        ),

                        if (_isProcessing)
                          Container(
                            color: Colors.black.withValues(alpha: 0.45),
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                      ],
                    ),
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

class _InstructionCard extends StatelessWidget {
  final ColorScheme colorScheme;

  const _InstructionCard({required this.colorScheme});

  @override
  Widget build(BuildContext context) {
    // explains the purpose of the scanner before opening the camera view
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.65)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.qr_code_scanner_outlined,
            size: 38,
            color: colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            'Scan the giver’s QR code',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Once the QR code is verified, the pantry item will be marked as completed.',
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
