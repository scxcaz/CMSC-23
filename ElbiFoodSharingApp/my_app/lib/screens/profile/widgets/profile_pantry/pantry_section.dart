import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../providers/pantry_provider.dart';

import 'pantry_header.dart';
import 'pantry_grid.dart';

/// =====================================================
/// PANTRY SECTION
/// =====================================================
class PantrySection extends StatefulWidget {
  const PantrySection({super.key});

  @override
  State<PantrySection> createState() => _PantrySectionState();
}

class _PantrySectionState extends State<PantrySection> {
  /// =====================================================
  /// FETCH POSTS FROM FIRESTORE
  /// =====================================================
  @override
  void initState() {
    super.initState();

    // fetch pantry posts once when screen loads
    Future.microtask(() {
      context.read<PantryProvider>().fetchPosts();
    });
  }

  /// =====================================================
  /// UI
  /// =====================================================
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- HEADER ---
        PantryHeader(),

        SizedBox(height: 10),

        // --- GRID OF POSTS ---
        Expanded(child: PantryGrid()),

        SizedBox(height: 20),
      ],
    );
  }
}
