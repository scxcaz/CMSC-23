import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../providers/pantry_provider.dart';
import 'pantry_view_post.dart';

class PantryGrid extends StatelessWidget {
  const PantryGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUid = FirebaseAuth.instance.currentUser!.uid;

    // fetch only posts made by logged-in user
    final posts = context
        .watch<PantryProvider>()
        .posts
        .where((post) => post.ownerUid == currentUid)
        .toList();

    // debug:
    // print("CURRENT UID: $currentUid");
    // print(
    //   "TOTAL POSTS BEFORE FILTER: ${context.read<PantryProvider>().posts.length}",
    // );
    // print("POSTS AFTER FILTER: ${posts.length}");

    return GridView.builder(
      shrinkWrap: true,
      physics: const AlwaysScrollableScrollPhysics(),

      itemCount: posts.length,

      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 4,
        mainAxisSpacing: 4,
      ),

      itemBuilder: (_, i) {
        final post = posts[i];

        return GestureDetector(
          onTap: () {
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              barrierColor: Colors.black.withValues(alpha: 0.4),
              builder: (_) => PantryPostDetailSheet(post: post),
            );
          },

          child: Image.memory(
            base64Decode(post.imageBase64),
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }
}
