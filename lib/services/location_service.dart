import 'dart:async';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:supabase_flutter/supabase_flutter.dart';

class LocationService {
  final SupabaseClient _supabase = Supabase.instance.client;
  static const String updateLocationUrl = '***********************************';
  static const String googleApiKey = '****************************';

  Timer? _locationUpdateTimer;
  Position? _lastPosition;
  StreamSubscription<Position>? _positionStream;

  // Update interval in seconds
  static const int updateIntervalSeconds = 30;

  // Check if location permission is granted
  Future<bool> checkLocationPermission() async {
    final status = await Permission.location.status;
    return status.isGranted;
  }

  // Request location permission
  Future<bool> requestLocationPermission() async {
    final status = await Permission.location.request();

    if (status.isDenied) {
      return false;
    }

    if (status.isPermanentlyDenied) {
      // Open app settings
      await openAppSettings();
      return false;
    }

    return status.isGranted;
  }

  // Get current position
  Future<Position?> getCurrentPosition() async {
    try {
      final hasPermission = await checkLocationPermission();
      if (!hasPermission) {
        final granted = await requestLocationPermission();
        if (!granted) return null;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _lastPosition = position;
      return position;
    } catch (e) {
      print('Error getting position: $e');
      return null;
    }
  }

  // Get address from coordinates using Google Geocoding API
  Future<Map<String, dynamic>?> getAddressFromCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json?latlng=$latitude,$longitude&key=$googleApiKey',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'OK' && data['results'].isNotEmpty) {
          final result = data['results'][0];
          return {
            'formatted_address': result['formatted_address'],
            'address_components': result['address_components'],
          };
        }
      }
      return null;
    } catch (e) {
      print('Error getting address: $e');
      return null;
    }
  }

  // Update location to Supabase
  Future<bool> updateLocationToServer(Position position) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        print('No authenticated user');
        return false;
      }

      // Get address from coordinates
      final addressData = await getAddressFromCoordinates(
        position.latitude,
        position.longitude,
      );

      final body = {
        'latitude': position.latitude,
        'longitude': position.longitude,
        'accuracy': position.accuracy,
        'altitude': position.altitude,
        'heading': position.heading,
        'speed': position.speed,
        'timestamp': position.timestamp.toIso8601String(),
        if (addressData != null) 'address': addressData['formatted_address'],
      };

      final response = await http.post(
        Uri.parse(updateLocationUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${user.id}',
          'apikey': _supabase.auth.currentSession?.accessToken ?? '',
        },
        body: json.encode(body),
      );

      if (response.statusCode == 200) {
        print('Location updated successfully');
        return true;
      } else {
        print(
          'Failed to update location: ${response.statusCode} - ${response.body}',
        );
        return false;
      }
    } catch (e) {
      print('Error updating location: $e');
      return false;
    }
  }

  // Start continuous location tracking
  Future<void> startLocationTracking() async {
    // Stop any existing tracking
    stopLocationTracking();

    final hasPermission = await checkLocationPermission();
    if (!hasPermission) {
      final granted = await requestLocationPermission();
      if (!granted) {
        throw Exception('Location permission not granted');
      }
    }

    // Check if location services are enabled
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw Exception('Location services are disabled');
    }

    // Get initial position and update
    final position = await getCurrentPosition();
    if (position != null) {
      await updateLocationToServer(position);
    }

    // Set up periodic updates
    _locationUpdateTimer = Timer.periodic(
      const Duration(seconds: updateIntervalSeconds),
      (timer) async {
        final position = await getCurrentPosition();
        if (position != null) {
          await updateLocationToServer(position);
        }
      },
    );

    // Also listen to position changes for more real-time updates
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10, // Update every 10 meters
    );

    _positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) {
            _lastPosition = position;
            // Update immediately on significant movement
            updateLocationToServer(position);
          },
        );

    print('Location tracking started');
  }

  // Stop location tracking
  void stopLocationTracking() {
    _locationUpdateTimer?.cancel();
    _locationUpdateTimer = null;
    _positionStream?.cancel();
    _positionStream = null;
    print('Location tracking stopped');
  }

  // Get last known position
  Position? get lastPosition => _lastPosition;

  // Check if tracking is active
  bool get isTracking => _locationUpdateTimer != null;

  // Dispose
  void dispose() {
    stopLocationTracking();
  }
}
