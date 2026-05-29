import 'dart:convert';
import 'dart:ui';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'location_view_modal.dart';

import '../../models/post_model.dart';
import '../../providers/pantry_provider.dart';
import '../../providers/profile_provider.dart';
import '../../providers/location_provider.dart'; // adjust path
import '../../theme/app_colors.dart';
import '../../utils/distance.dart';
import 'qr/qr_generator_screen.dart';
import 'qr/qr_scanner_screen.dart';

class CommunityPantryScreen extends StatefulWidget {
  const CommunityPantryScreen({super.key});

  @override
  State<CommunityPantryScreen> createState() => _CommunityPantryScreenState();
}

class _CommunityPantryScreenState extends State<CommunityPantryScreen> {
  bool _filterByRadius = false;
  bool _filterByTags = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PantryProvider>().fetchPosts();
    });
  }

  // =====================================================
  // FILTERED + SORTED POSTS
  // =====================================================
  List<PantryPost> _filteredPosts(
    List<PantryPost> posts,
    LocationProvider location,
    ProfileProvider profile,
  ) {
    List<PantryPost> filtered = [...posts];

    // =========================================
    // STRICT TAG FILTER
    // =========================================
    if (_filterByTags) {
      final userTags = profile.allTags;

      filtered = filtered.where((post) {
        if (userTags.isEmpty) return true; // NOT false

        return post.tags.any((tag) => userTags.contains(tag));
      }).toList();
    }

    // =========================================
    // OPTIONAL RADIUS FILTER
    // =========================================
    if (_filterByRadius && location.hasLocation) {
      final radius = profile.discoveryRadiusKm.toDouble();

      final withDistance =
          filtered
              .map((p) {
                final d = DistanceUtils.haversine(
                  lat1: location.latitude!,
                  lon1: location.longitude!,
                  lat2: p.latitude,
                  lon2: p.longitude,
                );

                return (post: p, distance: d);
              })
              .where((e) => e.distance <= radius)
              .toList()
            ..sort((a, b) => a.distance.compareTo(b.distance));

      filtered = withDistance.map((e) => e.post).toList();
    } else {
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }

    return filtered;
  }

  BoxDecoration _glassDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: Colors.white.withValues(alpha: 0.62),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(
        color: Colors.white.withValues(alpha: 0.48),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: colorScheme.primary.withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 14),
        ),
        BoxShadow(
          color: Colors.white.withValues(alpha: 0.65),
          blurRadius: 0,
          spreadRadius: 1,
          offset: const Offset(-2, -2),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pantryProvider = context.watch<PantryProvider>();
    final locationProvider = context.watch<LocationProvider>();
    final profileProvider = context.watch<ProfileProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    final filteredPosts = _filteredPosts(
      pantryProvider.communityPosts,
      locationProvider,
      profileProvider,
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: AppColors.cream.withValues(alpha: 0.22),
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
        title: const Text('Community Pantry'),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.blushLight, AppColors.cream, Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
            ),
          ),

          Positioned(
            top: 40,
            left: -20,
            child: _BackgroundOrb(
              size: 180,
              color: colorScheme.primary.withValues(alpha: 0.22),
            ),
          ),

          Positioned(
            bottom: 0,
            right: -40,
            child: _BackgroundOrb(
              size: 220,
              color: colorScheme.secondary.withValues(alpha: 0.18),
            ),
          ),

          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // =====================================================
                // HEADER (non-scrolling)
                // =====================================================
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Community Pantry',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Browse surplus food shared by nearby community members.',
                        style: TextStyle(
                          fontSize: 16,
                          color: colorScheme.onSurface.withValues(alpha: 0.85),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),

                // =====================================================
                // PROXIMITY FILTER BAR
                // =====================================================
                _ProximityFilterBar(
                  filterEnabled: _filterByRadius,
                  tagFilterEnabled: _filterByTags,
                  onToggle: (val) {
                    if (val && !locationProvider.hasLocation) {
                      locationProvider.fetchCurrentLocation();
                    }
                    setState(() => _filterByRadius = val);
                  },

                  onTagToggle: (val) {
                    setState(() => _filterByTags = val);
                  },

                  locationProvider: locationProvider,
                  profileProvider: profileProvider,
                ),

                const SizedBox(height: 4),

                // =====================================================
                // SCROLLABLE FEED
                // =====================================================
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                    children: [
                      // no results after filtering
                      if (_filterByRadius &&
                          locationProvider.hasLocation &&
                          filteredPosts.isEmpty &&
                          !pantryProvider.isLoading)
                        _GlassCard(
                          decoration: _glassDecoration(context),
                          child: _FeedMessage(
                            icon: Icons.radar,
                            title: 'Nothing nearby',
                            message:
                                'No pantry items found within ${profileProvider.discoveryRadiusKm} km. '
                                'Try increasing your discovery radius in Notification Settings.',
                          ),
                        )
                      else
                        _CommunityFeedSection(
                          posts: filteredPosts,
                          isLoading: pantryProvider.isLoading,
                          errorMessage: pantryProvider.errorMessage,
                          decoration: _glassDecoration(context),
                          locationProvider: locationProvider,
                        ),

                      const SizedBox(height: 18),

                      _RecipeSuggestionsCard(
                        recipes: pantryProvider.recipeSuggestions,
                        decoration: _glassDecoration(context),
                      ),
                    ],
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

// =====================================================
// PROXIMITY FILTER BAR
// =====================================================
class _ProximityFilterBar extends StatelessWidget {
  final bool filterEnabled;
  final ValueChanged<bool> onToggle;
  final bool tagFilterEnabled;
  final ValueChanged<bool> onTagToggle;
  final LocationProvider locationProvider;
  final ProfileProvider profileProvider;

  const _ProximityFilterBar({
    required this.filterEnabled,
    required this.onToggle,
    required this.tagFilterEnabled,
    required this.onTagToggle,
    required this.locationProvider,
    required this.profileProvider,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final radius = profileProvider.discoveryRadiusKm;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.6),
        border: Border.symmetric(
          horizontal: BorderSide(color: Colors.grey.shade200),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // =========================================
                // MATCHES TOGGLE
                // =========================================
                Icon(
                  Icons.sell_outlined,
                  size: 16,
                  color: tagFilterEnabled ? colorScheme.primary : Colors.grey,
                ),

                const SizedBox(width: 4),

                Text(
                  'Matches',
                  style: TextStyle(
                    fontSize: 12,
                    color: tagFilterEnabled ? colorScheme.primary : Colors.grey,
                  ),
                ),

                Transform.scale(
                  scale: 0.75,
                  child: Switch(
                    value: tagFilterEnabled,
                    onChanged: onTagToggle,
                  ),
                ),

                const SizedBox(width: 12),

                // =========================================
                // NEARBY TOGGLE
                // =========================================
                Icon(
                  Icons.radar,
                  size: 16,
                  color: filterEnabled ? colorScheme.primary : Colors.grey,
                ),

                const SizedBox(width: 4),

                Text(
                  'Within $radius km',
                  style: TextStyle(
                    fontSize: 12,
                    color: filterEnabled ? colorScheme.primary : Colors.grey,
                  ),
                ),

                Transform.scale(
                  scale: 0.75,
                  child: Switch(
                    value: filterEnabled,
                    onChanged: (value) async {
                      // User is enabling nearby filter
                      if (value && !locationProvider.hasLocation) {
                        await locationProvider.fetchCurrentLocation();

                        // only enable if permission/location succeeded
                        if (locationProvider.hasLocation) {
                          onToggle(true);
                        }

                        return;
                      }

                      onToggle(value);
                    },
                  ),
                ),

                const SizedBox(width: 4),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// FEED SECTION (now receives locationProvider)
// =====================================================
class _CommunityFeedSection extends StatelessWidget {
  final List<PantryPost> posts;
  final bool isLoading;
  final String? errorMessage;
  final BoxDecoration decoration;
  final LocationProvider locationProvider;

  const _CommunityFeedSection({
    required this.posts,
    required this.isLoading,
    required this.errorMessage,
    required this.decoration,
    required this.locationProvider,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && posts.isEmpty) {
      return _GlassCard(
        decoration: decoration,
        child: const Center(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: CircularProgressIndicator(),
          ),
        ),
      );
    }

    if (errorMessage != null) {
      return _GlassCard(
        decoration: decoration,
        child: _FeedMessage(
          icon: Icons.error_outline,
          title: 'Unable to load pantry items',
          message: errorMessage!,
        ),
      );
    }

    if (posts.isEmpty) {
      return _GlassCard(
        decoration: decoration,
        child: const _FeedMessage(
          icon: Icons.storefront_outlined,
          title: 'No pantry items yet',
          message:
              'Once community members share available food, their posts will appear here.',
        ),
      );
    }

    return Column(
      children: posts
          .map(
            (post) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _CommunityPantryItemCard(
                post: post,
                decoration: decoration,
                locationProvider: locationProvider,
              ),
            ),
          )
          .toList(),
    );
  }
}

// =====================================================
// PANTRY ITEM CARD (now shows distance badge)
// =====================================================
class _CommunityPantryItemCard extends StatelessWidget {
  final PantryPost post;
  final BoxDecoration decoration;
  final LocationProvider locationProvider;

  const _CommunityPantryItemCard({
    required this.post,
    required this.decoration,
    required this.locationProvider,
  });

  String get _formattedExpirationDate {
    final month = post.expirationDate.month.toString().padLeft(2, '0');
    final day = post.expirationDate.day.toString().padLeft(2, '0');
    final year = post.expirationDate.year;
    return '$month/$day/$year';
  }

  double? get _distanceKm {
    if (!locationProvider.hasLocation) return null;
    return DistanceUtils.haversine(
      lat1: locationProvider.latitude!,
      lon1: locationProvider.longitude!,
      lat2: post.latitude,
      lon2: post.longitude,
    );
  }

  Future<void> _handleRequest(BuildContext context, User currentUser) async {
    final requesterName = currentUser.displayName?.trim().isNotEmpty == true
        ? currentUser.displayName!.trim()
        : currentUser.email ?? 'Community member';

    try {
      await context.read<PantryProvider>().requestPost(
        postId: post.id,
        requesterId: currentUser.uid,
        requesterName: requesterName,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Request sent successfully.')),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to request this item.')),
      );
    }
  }

  Future<void> _handleReserve(BuildContext context) async {
    final requesterId = post.requesterId;
    if (requesterId == null || requesterId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No requester found for this item.')),
      );
      return;
    }
    try {
      await context.read<PantryProvider>().reservePost(
        postId: post.id,
        requesterId: requesterId,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Item marked as reserved.')));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to reserve this item.')),
      );
    }
  }

  void _openQrGenerator(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => QrGeneratorScreen(post: post)),
    );
  }

  void _openQrScanner(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const QrScannerScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final colorScheme = Theme.of(context).colorScheme;
    final hasImage = post.imageBase64.trim().isNotEmpty;
    final status = post.status.toLowerCase();

    final isOwner = currentUser?.uid == post.ownerUid;
    final isRequester = currentUser?.uid == post.requesterId;
    final isReservedUser = currentUser?.uid == post.reservedByUid;

    final distance = _distanceKm;

    return _GlassCard(
      decoration: decoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasImage) ...[
            InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: InteractiveViewer(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.memory(
                          base64Decode(post.imageBase64),
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),
                );
              },
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.memory(
                    base64Decode(post.imageBase64),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const _ImageFallback(),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // title row + status badge + distance badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  post.title,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              // distance badge (only when location is available)
              if (distance != null) ...[
                const SizedBox(width: 8),
                _DistanceBadge(distanceKm: distance),
                const SizedBox(width: 6),
              ],
              _StatusBadge(status: post.status),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            post.description,
            style: TextStyle(
              fontSize: 15,
              color: colorScheme.onSurface.withValues(alpha: 0.82),
            ),
          ),

          const SizedBox(height: 10),

          _TagsDropdown(tags: post.tags),

          const SizedBox(height: 14),

          const SizedBox(height: 14),

          _PostDetailRow(
            icon: Icons.calendar_today_outlined,
            label: 'Expires on $_formattedExpirationDate',
          ),

          const SizedBox(height: 8),

          _PostDetailRow(
            icon: Icons.person_outline,
            label: post.ownerName.trim().isEmpty
                ? 'Shared by community member'
                : 'Shared by ${post.ownerName}',
          ),

          if (post.pickupLocationName.trim().isNotEmpty) ...[
            const SizedBox(height: 8),

            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () {
                  LocationViewModal.show(
                    context,
                    locationName: post.pickupLocationName,
                    latitude: post.latitude,
                    longitude: post.longitude,
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          post.pickupLocationName,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Icon(
                        Icons.chevron_right,
                        size: 16,
                        color: colorScheme.primary.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          if (post.requesterName?.trim().isNotEmpty == true) ...[
            const SizedBox(height: 8),
            _PostDetailRow(
              icon: Icons.volunteer_activism_outlined,
              label: 'Requested by ${post.requesterName}',
            ),
          ],

          if (post.exchangeCompleted) ...[
            const SizedBox(height: 8),
            const _PostDetailRow(
              icon: Icons.verified_outlined,
              label: 'Exchange completed',
            ),
          ],

          const SizedBox(height: 18),

          _PantryActionButton(
            status: status,
            isOwner: isOwner,
            isRequester: isRequester,
            isReservedUser: isReservedUser,
            currentUser: currentUser,
            onRequest: currentUser == null
                ? null
                : () => _handleRequest(context, currentUser),
            onReserve: () => _handleReserve(context),
            onGenerateQr: () => _openQrGenerator(context),
            onScanQr: () => _openQrScanner(context),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// DISTANCE BADGE
// =====================================================
class _DistanceBadge extends StatelessWidget {
  final double distanceKm;

  const _DistanceBadge({required this.distanceKm});

  Color get _color {
    if (distanceKm <= 2) return Colors.green;
    if (distanceKm <= 10) return Colors.orange;
    return Colors.grey;
  }

  String get _label {
    if (distanceKm < 1) return '${(distanceKm * 1000).round()} m';
    if (distanceKm < 10) return '${distanceKm.toStringAsFixed(1)} km';
    return '${distanceKm.round()} km';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withOpacity(0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.near_me, size: 10, color: _color),
          const SizedBox(width: 3),
          Text(
            _label,
            style: TextStyle(
              fontSize: 11,
              color: _color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// ALL UNCHANGED WIDGETS BELOW
// =====================================================

class _PantryActionButton extends StatelessWidget {
  final String status;
  final bool isOwner;
  final bool isRequester;
  final bool isReservedUser;
  final User? currentUser;
  final VoidCallback? onRequest;
  final VoidCallback onReserve;
  final VoidCallback onGenerateQr;
  final VoidCallback onScanQr;

  const _PantryActionButton({
    required this.status,
    required this.isOwner,
    required this.isRequester,
    required this.isReservedUser,
    required this.currentUser,
    required this.onRequest,
    required this.onReserve,
    required this.onGenerateQr,
    required this.onScanQr,
  });

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const _DisabledActionMessage(
        icon: Icons.login_outlined,
        message: 'Log in to request this item.',
      );
    }

    if (isOwner && status == 'requested') {
      return _PrimaryActionButton(
        icon: Icons.check_circle_outline,
        label: 'Accept and reserve item',
        onPressed: onReserve,
      );
    }

    if (isOwner && status == 'reserved') {
      return _PrimaryActionButton(
        icon: Icons.qr_code_2_outlined,
        label: 'Generate exchange QR',
        onPressed: onGenerateQr,
      );
    }

    if (isOwner && status == 'completed') {
      return const _DisabledActionMessage(
        icon: Icons.verified_outlined,
        message: 'This exchange has been completed.',
      );
    }

    if (isOwner) {
      return const _DisabledActionMessage(
        icon: Icons.inventory_2_outlined,
        message: 'This is your pantry item.',
      );
    }

    if (status == 'available') {
      return _PrimaryActionButton(
        icon: Icons.volunteer_activism_outlined,
        label: 'Request item',
        onPressed: onRequest,
      );
    }

    if (status == 'requested' && isRequester) {
      return const _DisabledActionMessage(
        icon: Icons.schedule_outlined,
        message: 'Request sent. Waiting for owner approval.',
      );
    }

    if (status == 'requested') {
      return const _DisabledActionMessage(
        icon: Icons.hourglass_top_outlined,
        message: 'This item has already been requested.',
      );
    }

    if (status == 'reserved' && isReservedUser) {
      return _PrimaryActionButton(
        icon: Icons.qr_code_scanner_outlined,
        label: 'Scan exchange QR',
        onPressed: onScanQr,
      );
    }

    if (status == 'reserved') {
      return const _DisabledActionMessage(
        icon: Icons.lock_outline,
        message: 'This item is already reserved.',
      );
    }

    if (status == 'completed') {
      return const _DisabledActionMessage(
        icon: Icons.verified_outlined,
        message: 'This exchange has been completed.',
      );
    }

    return const _DisabledActionMessage(
      icon: Icons.info_outline,
      message: 'This item is not available right now.',
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  const _PrimaryActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon),
        label: Text(label),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      ),
    );
  }
}

class _DisabledActionMessage extends StatelessWidget {
  final IconData icon;
  final String message;

  const _DisabledActionMessage({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: colorScheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.78),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final normalizedStatus = status.toLowerCase();

    final Color badgeColor = normalizedStatus == 'completed'
        ? Colors.green
        : normalizedStatus == 'reserved'
        ? Colors.brown
        : normalizedStatus == 'requested'
        ? Colors.orange
        : colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: badgeColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: badgeColor,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _PostDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _PostDetailRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 18, color: colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface.withValues(alpha: 0.78),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _FeedMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;

  const _FeedMessage({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Icon(icon, size: 46, color: colorScheme.primary),
        const SizedBox(height: 14),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 15,
            color: colorScheme.onSurface.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}

class _ImageFallback extends StatelessWidget {
  const _ImageFallback();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      height: 150,
      width: double.infinity,
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Icon(
        Icons.fastfood_outlined,
        size: 42,
        color: colorScheme.primary,
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final Widget child;
  final BoxDecoration decoration;

  const _GlassCard({required this.child, required this.decoration});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: decoration,
          padding: const EdgeInsets.all(22),
          child: child,
        ),
      ),
    );
  }
}

class _RecipeSuggestionsCard extends StatelessWidget {
  final List<String> recipes;
  final BoxDecoration decoration;

  const _RecipeSuggestionsCard({
    required this.recipes,
    required this.decoration,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return _GlassCard(
      decoration: decoration.copyWith(
        color: AppColors.blushLight.withValues(alpha: 0.6),
        border: Border.all(
          color: AppColors.blushLight.withValues(alpha: 0.8),
          width: 1.2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.restaurant_menu, color: colorScheme.primary),
              const SizedBox(width: 8),
              const Text(
                'Recipe Suggestions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Suggested recipes based on available pantry items.',
            style: TextStyle(
              color: colorScheme.onSurface.withValues(alpha: 0.78),
            ),
          ),
          const SizedBox(height: 12),
          ...recipes.map(
            (recipe) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(Icons.arrow_right, color: colorScheme.primary),
                  Expanded(child: Text(recipe)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackgroundOrb extends StatelessWidget {
  final double size;
  final Color color;

  const _BackgroundOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [color, Colors.transparent]),
      ),
    );
  }
}

class _TagsDropdown extends StatelessWidget {
  final List<String> tags;

  const _TagsDropdown({required this.tags});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (tags.isEmpty) return const SizedBox.shrink();

    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      childrenPadding: const EdgeInsets.only(top: 6),
      visualDensity: VisualDensity.compact,
      dense: true,
      title: Row(
        children: [
          Icon(
            Icons.local_offer_outlined,
            size: 16,
            color: colorScheme.primary,
          ),
          const SizedBox(width: 6),
          const Text(
            "Tags",
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999), // pill shape
                ),
                child: Text(
                  tag,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.primary,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
