import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class LocationResult {
  final String name;
  final double latitude;
  final double longitude;

  const LocationResult({
    required this.name,
    required this.latitude,
    required this.longitude,
  });
}

class _Prediction {
  final String placeId;
  final String mainText;
  final String secondaryText;
  final double lat;
  final double lng;

  const _Prediction({
    required this.placeId,
    required this.mainText,
    required this.secondaryText,
    required this.lat,
    required this.lng,
  });
}

class LocationPickerModal extends StatefulWidget {
  final LocationResult? initial;

  const LocationPickerModal({super.key, this.initial});

  static Future<LocationResult?> show(
    BuildContext context, {
    LocationResult? initial,
  }) {
    return showModalBottomSheet<LocationResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LocationPickerModal(initial: initial),
    );
  }

  @override
  State<LocationPickerModal> createState() => _LocationPickerModalState();
}

class _LocationPickerModalState extends State<LocationPickerModal> {
  static const LatLng _uplb = LatLng(14.1673, 121.2436);
  static const String _userAgent = 'HatidApp/1.0';

  final TextEditingController _searchController = TextEditingController();
  final MapController _mapController = MapController();

  LatLng _pinLatLng = _uplb;
  String _displayName = 'UPLB Campus';

  List<_Prediction> _predictions = [];
  bool _showSuggestions = false;
  bool _isFetchingLocation = false;
  bool _isReverseGeocoding = false;

  Timer? _debounce;
  Timer? _reverseGeocodeDebounce;

  @override
  void initState() {
    super.initState();

    // prefill the picker when editing an existing pantry post
    final initialLocation = widget.initial;

    if (initialLocation != null) {
      _pinLatLng = LatLng(initialLocation.latitude, initialLocation.longitude);
      _displayName = initialLocation.name;
      _searchController.text = initialLocation.name;
    }
  }

  @override
  void dispose() {
    // clean up controllers and delayed search callbacks
    _searchController.dispose();
    _mapController.dispose();
    _debounce?.cancel();
    _reverseGeocodeDebounce?.cancel();
    super.dispose();
  }

  // debounce search input before asking nominatim for suggestions
  void _onSearchChanged(String query) {
    _debounce?.cancel();

    if (query.trim().length < 2) {
      setState(() {
        _predictions = [];
        _showSuggestions = false;
      });
      return;
    }

    _debounce = Timer(
      const Duration(milliseconds: 400),
      () => _fetchPredictions(query),
    );
  }

  // fetch place suggestions from openstreetmap nominatim
  Future<void> _fetchPredictions(String query) async {
    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/search'
      '?q=${Uri.encodeComponent(query)}'
      '&format=json'
      '&addressdetails=1'
      '&limit=5'
      '&countrycodes=ph',
    );

    try {
      final response = await http.get(uri, headers: {'User-Agent': _userAgent});

      final data = jsonDecode(response.body) as List<dynamic>;

      if (!mounted) return;

      final suggestions = data.map((place) {
        final displayName = place['display_name'] as String? ?? '';
        final name = place['name'] as String?;

        final mainText = name != null && name.isNotEmpty
            ? name
            : displayName.split(',').first.trim();

        final secondaryText = displayName.contains(',')
            ? displayName.substring(displayName.indexOf(',') + 1).trim()
            : '';

        return _Prediction(
          placeId: place['place_id'].toString(),
          mainText: mainText,
          secondaryText: secondaryText,
          lat: double.parse(place['lat'] as String),
          lng: double.parse(place['lon'] as String),
        );
      }).toList();

      setState(() {
        _predictions = suggestions;
        _showSuggestions = suggestions.isNotEmpty;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _predictions = [];
        _showSuggestions = false;
      });
    }
  }

  // move the map pin to the selected search result
  void _selectPrediction(_Prediction prediction) {
    FocusScope.of(context).unfocus();

    final selectedLatLng = LatLng(prediction.lat, prediction.lng);

    setState(() {
      _pinLatLng = selectedLatLng;
      _displayName = prediction.mainText;
      _searchController.text = prediction.mainText;
      _showSuggestions = false;
      _predictions = [];
    });

    _mapController.move(selectedLatLng, 17);
  }

  // track the center of the map as the selected pickup point
  void _onPositionChanged(MapCamera camera, bool hasGesture) {
    _pinLatLng = camera.center;

    if (!hasGesture || _showSuggestions) return;

    _reverseGeocodeDebounce?.cancel();
    _reverseGeocodeDebounce = Timer(
      const Duration(milliseconds: 600),
      () => _reverseGeocode(_pinLatLng),
    );
  }

  // convert map coordinates back into a readable address
  Future<void> _reverseGeocode(LatLng latLng) async {
    setState(() => _isReverseGeocoding = true);

    final uri = Uri.parse(
      'https://nominatim.openstreetmap.org/reverse'
      '?lat=${latLng.latitude}&lon=${latLng.longitude}'
      '&format=json',
    );

    try {
      final response = await http.get(uri, headers: {'User-Agent': _userAgent});

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final displayName = data['display_name'] as String?;

      if (!mounted) return;

      if (displayName != null && displayName.isNotEmpty) {
        setState(() => _displayName = displayName);
      }
    } catch (_) {
      // keep the previous display name if reverse geocoding fails
    }

    if (mounted) {
      setState(() => _isReverseGeocoding = false);
    }
  }

  // ask permission and move the pin to the user's current location
  Future<void> _goToCurrentLocation() async {
    setState(() => _isFetchingLocation = true);

    try {
      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();

        if (permission == LocationPermission.denied) {
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Location permission is permanently denied. Enable it in device settings.',
            ),
          ),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      final latLng = LatLng(position.latitude, position.longitude);

      if (!mounted) return;

      setState(() => _pinLatLng = latLng);
      _mapController.move(latLng, 17);

      await _reverseGeocode(latLng);
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not get current location.')),
      );
    } finally {
      if (mounted) {
        setState(() => _isFetchingLocation = false);
      }
    }
  }

  // close the picker and return the selected location
  void _confirmLocation() {
    Navigator.pop(
      context,
      LocationResult(
        name: _displayName,
        latitude: _pinLatLng.latitude,
        longitude: _pinLatLng.longitude,
      ),
    );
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
              // interactive map behind the search and confirm panels
              Positioned.fill(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                  child: FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(
                      initialCenter: _pinLatLng,
                      initialZoom: 16,
                      onPositionChanged: _onPositionChanged,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.seancastillo.hatid',
                      ),
                    ],
                  ),
                ),
              ),

              // fixed center pin represents the selected pickup point
              IgnorePointer(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 36),
                    child: Icon(
                      Icons.location_pin,
                      size: 52,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),

              // search bar and location controls
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 10, bottom: 6),
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.80),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Material(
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

                          const SizedBox(width: 8),

                          Expanded(
                            child: Material(
                              elevation: 4,
                              borderRadius: BorderRadius.circular(12),
                              child: TextField(
                                controller: _searchController,
                                onChanged: _onSearchChanged,
                                decoration: InputDecoration(
                                  hintText: 'Search for a place...',
                                  prefixIcon: const Icon(Icons.search),
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(Icons.close),
                                          onPressed: () {
                                            _searchController.clear();

                                            setState(() {
                                              _predictions = [];
                                              _showSuggestions = false;
                                            });
                                          },
                                        )
                                      : null,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          Material(
                            color: Colors.white,
                            elevation: 4,
                            borderRadius: BorderRadius.circular(12),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: _isFetchingLocation
                                  ? null
                                  : _goToCurrentLocation,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: _isFetchingLocation
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(Icons.my_location, size: 20),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_showSuggestions) ...[
                      const SizedBox(height: 4),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Material(
                          elevation: 4,
                          borderRadius: BorderRadius.circular(12),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: _predictions.length.clamp(0, 5),
                              separatorBuilder: (context, index) =>
                                  const Divider(height: 1, indent: 48),
                              itemBuilder: (context, index) {
                                final prediction = _predictions[index];

                                return ListTile(
                                  leading: const Icon(
                                    Icons.location_on_outlined,
                                    color: Colors.grey,
                                  ),
                                  title: Text(
                                    prediction.mainText,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  subtitle: prediction.secondaryText.isNotEmpty
                                      ? Text(
                                          prediction.secondaryText,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        )
                                      : null,
                                  onTap: () => _selectPrediction(prediction),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // selected address and confirm button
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
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _isReverseGeocoding
                                ? const Text(
                                    'Getting address...',
                                    style: TextStyle(color: Colors.grey),
                                  )
                                : Text(
                                    _displayName,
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

                      const SizedBox(height: 12),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _confirmLocation,
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Confirm Location',
                            style: TextStyle(fontSize: 16),
                          ),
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
