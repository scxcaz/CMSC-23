import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../providers/profile_provider.dart';
import '../profile_tags/tags_section.dart';
import 'verified_user.dart';

// =====================================================
// PROFILE CARD
// =====================================================
class ProfileCard extends StatefulWidget {
  const ProfileCard({super.key});

  @override
  State<ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<ProfileCard> {
  BoxDecoration _glassDecoration() {
    return BoxDecoration(
      color: Colors.white.withOpacity(0.74),
      borderRadius: BorderRadius.circular(32),
      border: Border.all(color: Colors.white.withOpacity(0.55), width: 1.2),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.08),
          blurRadius: 24,
          offset: const Offset(0, 16),
        ),
        BoxShadow(
          color: Colors.white.withOpacity(0.55),
          blurRadius: 0,
          spreadRadius: 1,
          offset: const Offset(-2, -2),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(32),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24),
          decoration: _glassDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _ProfileStat(
                      icon: Icons.emoji_food_beverage_outlined,
                      label: 'Dietary',
                      value: '${profile.dietaryTags.length}',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _ProfileStat(
                      icon: Icons.star_outline,
                      label: 'Interest',
                      value: '${profile.interestTags.length}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Center(child: VerifiedUser(fontSize: 22)),
              const SizedBox(height: 4),
              Text(
                profile.userName.isNotEmpty
                    ? '@${profile.userName}'
                    : '@no_username',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Colors.grey[700]),
              ),
              // const SizedBox(height: 6),
              // Text(
              //   profile.email,
              //   textAlign: TextAlign.center,
              //   style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              // ),
              // const SizedBox(height: 10),
              Text(
                '📍 Community Member',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurface.withOpacity(0.75),
                ),
              ),
              const SizedBox(height: 16),
              TagsSection(
                dietaryTags: profile.dietaryTags,
                interestTags: profile.interestTags,
                onDietaryChanged: (tags) {
                  profile.setDietaryTags(tags);
                },
                onInterestChanged: (tags) {
                  profile.setInterestTags(tags);
                },
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileStat({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.65), width: 1.1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, size: 20, color: colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: colorScheme.onSurface.withOpacity(0.75),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
