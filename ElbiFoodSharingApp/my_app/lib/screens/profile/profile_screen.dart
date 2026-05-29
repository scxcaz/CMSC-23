import 'package:flutter/material.dart';
import 'profile_settings/profile_settings_screen.dart';

// widgets
import 'widgets/profile/base_profile_layout.dart';
import 'widgets/profile/profile_card.dart';
import 'widgets/profile/profile_avatar.dart';
import 'widgets/profile/profile_nav_buttons.dart';
import 'widgets/profile/profile_floating_menu.dart';
import 'profile_pantry/profile_pantry_post_screen.dart';
import 'profile_settings/profile_settings_user_screen.dart';
import 'widgets/profile_pantry/pantry_section.dart';

import '../../theme/app_colors.dart';
import 'package:provider/provider.dart';
import '../../providers/profile_provider.dart';

// TODO:
// - user display name vs username (can't be changed!)
// - Dietary / Interest tags (actual filtering mechanics)
// - Pantry Tabs (Available / Looking for) (+ CRUD)
// - Firebase integration

// =====================================================
// PROFILE SCREEN
// =====================================================
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();

    // load the firestore profile once the profile screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      context.read<ProfileProvider>().loadProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const _ProfileBackground(),
          SafeArea(
            child: Stack(
              children: [
                // =====================================================
                // BASE CONTENT (Profile + Pantry area)
                // =====================================================
                BaseProfileLayout(
                  enableScroll: false,
                  child: Column(
                    children: const [
                      ProfileCard(),
                      Expanded(child: PantrySection()),
                    ],
                  ),
                ),

                // =====================================================
                // HEADER OVERLAYS
                // =====================================================
                SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: ProfileNavButtons(),
                  ),
                ),

                ProfileAvatar(),

                // =====================================================
                // FLOATING MENU
                // =====================================================
                Align(
                  alignment: Alignment.bottomRight,
                  child: ProfileFloatingMenu(
                    onCreatePost: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfilePantryPost(),
                        ),
                      );
                    },
                    onEditProfile: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const UserSettingsPage()),
                      );
                    },
                    onSettings: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const ProfileSettingsScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileBackground extends StatelessWidget {
  const _ProfileBackground();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.blushLight, AppColors.cream, Colors.white],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            left: -40,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.maroon.withOpacity(0.18), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            top: 100,
            right: -20,
            child: Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.brownMid.withOpacity(0.16), Colors.transparent],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [AppColors.brownDark.withOpacity(0.12), Colors.transparent],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
