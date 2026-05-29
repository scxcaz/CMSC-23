import 'package:flutter/material.dart';

void requireVerifiedAccount(BuildContext context, bool isVerified) {
  if (isVerified) return;

  showDialog(
    context: context,
    builder: (_) => AlertDialog(
      title: const Text('Verify your account'),
      content: const Text(
        'You need to verify your account before you can use this feature.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}
