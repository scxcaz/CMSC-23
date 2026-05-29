import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class LocationViewModal extends StatefulWidget {
  final String locationName;
  final double latitude;
  final double longitude;

  const LocationViewModal({
    super.key,
    required this.locationName,
    required this.latitude,
    required this.longitude,
  });

  static Future<void> show(
    BuildContext context, {
    required String locationName,
    required double latitude,
    required double longitude,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LocationViewModal(
        locationName: locationName,
        latitude: latitude,
        longitude: longitude,
      ),
    );
  }

  @override
  State<LocationViewModal> createState() => _LocationViewModalState();
}

class _LocationViewModalState extends State<LocationViewModal> {
  late final MapController _mapController;
  late final LatLng _center;

  @override
  void initState() {
    super.initState();

    // prepare the map controller and initial pin position
    _mapController = MapController();
    _center = LatLng(widget.latitude, widget.longitude);
  }

  @override
  void dispose() {
    // release map resources when the modal closes
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DraggableScrollableSheet(
      initialChildSize: 0.93,
      minChildSize: 0.6,
      maxChildSize: 0.93,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Stack(
            children: [
              // full-screen interactive map preview
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _center,
                      initialZoom: 16,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.seancastillo.hatid',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _center,
                            width: 48,
                            height: 48,
                            rotate: true,
                            child: Icon(
                              Icons.location_pin,
                              color: colorScheme.primary,
                              size: 48,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // close button for dismissing the modal
              Positioned(
                top: 12,
                left: 12,
                child: Material(
                  color: Colors.white,
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.pop(context),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.close, size: 20),
                    ),
                  ),
                ),
              ),

              // recenter button returns the map to the saved pickup location
              Positioned(
                right: 12,
                bottom: 140,
                child: Material(
                  color: Colors.white,
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _mapController.move(_center, 16),
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Icon(Icons.center_focus_strong, size: 20),
                    ),
                  ),
                ),
              ),

              // bottom label displays the selected pickup location name
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    16,
                    16,
                    MediaQuery.of(context).padding.bottom + 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.10),
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: Colors.red,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.locationName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
