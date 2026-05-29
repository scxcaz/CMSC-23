import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

class LocationProvider extends ChangeNotifier {
  double? latitude;
  double? longitude;
  bool isLoading = false;
  String? error;

  bool get hasLocation => latitude != null && longitude != null;

  Future<void> fetchCurrentLocation() async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        error = "Location permission denied.";
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );

      latitude = pos.latitude;
      longitude = pos.longitude;
    } catch (e) {
      error = "Could not get location.";
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
