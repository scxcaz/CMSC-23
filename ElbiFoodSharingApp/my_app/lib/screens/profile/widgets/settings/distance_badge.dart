import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../providers/profile_provider.dart';
import '../../../../providers/location_provider.dart'; // adjust path

class ProximityFilterBar extends StatelessWidget {
  final bool filterEnabled;
  final ValueChanged<bool> onToggle;

  const ProximityFilterBar({
    super.key,
    required this.filterEnabled,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileProvider>();
    final location = context.watch<LocationProvider>();
    final radius = profile.discoveryRadiusKm;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          // radius chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: filterEnabled
                  ? theme.colorScheme.primary.withOpacity(0.1)
                  : Colors.grey.shade100,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: filterEnabled
                    ? theme.colorScheme.primary.withOpacity(0.4)
                    : Colors.grey.shade300,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.radar,
                  size: 14,
                  color: filterEnabled
                      ? theme.colorScheme.primary
                      : Colors.grey,
                ),
                const SizedBox(width: 4),
                Text(
                  'Within $radius km',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: filterEnabled
                        ? theme.colorScheme.primary
                        : Colors.grey,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // location status
          if (location.isLoading)
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (!location.hasLocation)
            GestureDetector(
              onTap: () =>
                  context.read<LocationProvider>().fetchCurrentLocation(),
              child: Row(
                children: [
                  Icon(
                    Icons.location_off,
                    size: 14,
                    color: Colors.orange.shade700,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Tap to enable location',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
            )
          else
            Row(
              children: [
                Icon(Icons.location_on, size: 14, color: Colors.green.shade600),
                const SizedBox(width: 4),
                Text(
                  'Location active',
                  style: TextStyle(fontSize: 12, color: Colors.green.shade600),
                ),
              ],
            ),

          const Spacer(),

          // toggle
          Transform.scale(
            scale: 0.8,
            child: Switch(
              value: filterEnabled,
              onChanged: location.hasLocation ? onToggle : null,
            ),
          ),
        ],
      ),
    );
  }
}
