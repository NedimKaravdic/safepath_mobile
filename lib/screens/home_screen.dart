import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _authService = AuthService();
  final _locationService = LocationService();
  bool _isTrackingLocation = false;
  Position? _currentPosition;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeLocationTracking();
  }

  @override
  void dispose() {
    _locationService.dispose();
    super.dispose();
  }

  Future<void> _initializeLocationTracking() async {
    try {
      setState(() {
        _isTrackingLocation = false;
        _errorMessage = null;
      });

      await _locationService.startLocationTracking();

      setState(() {
        _isTrackingLocation = true;
        _currentPosition = _locationService.lastPosition;
      });

      // Update UI with location changes
      _startLocationUpdates();
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isTrackingLocation = false;
      });
    }
  }

  void _startLocationUpdates() {
    // Update UI every few seconds with current location
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && _isTrackingLocation) {
        setState(() {
          _currentPosition = _locationService.lastPosition;
        });
        _startLocationUpdates();
      }
    });
  }

  Future<void> _toggleLocationTracking() async {
    if (_isTrackingLocation) {
      _locationService.stopLocationTracking();
      setState(() {
        _isTrackingLocation = false;
      });
    } else {
      await _initializeLocationTracking();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('SafePath Mobile'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              _locationService.stopLocationTracking();
              await _authService.signOut();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/phone-login');
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Icon(
                _isTrackingLocation ? Icons.location_on : Icons.location_off,
                size: 100,
                color: _isTrackingLocation ? Colors.green : Colors.grey,
              ),
              const SizedBox(height: 24),
              const Text(
                'Welcome to SafePath!',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'User ID: ${user?.id ?? "Unknown"}',
                style: const TextStyle(fontSize: 14),
                textAlign: TextAlign.center,
              ),
              if (user?.phone != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Phone: ${user!.phone}',
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
              if (user?.email != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Email: ${user!.email}',
                  style: const TextStyle(fontSize: 14),
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 32),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isTrackingLocation
                                ? Icons.gps_fixed
                                : Icons.gps_off,
                            color: _isTrackingLocation
                                ? Colors.green
                                : Colors.grey,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Location Tracking',
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      if (_errorMessage != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.red.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.error, color: Colors.red),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      if (_currentPosition != null) ...[
                        _buildLocationInfo(
                          'Latitude',
                          _currentPosition!.latitude.toStringAsFixed(6),
                        ),
                        _buildLocationInfo(
                          'Longitude',
                          _currentPosition!.longitude.toStringAsFixed(6),
                        ),
                        _buildLocationInfo(
                          'Accuracy',
                          '${_currentPosition!.accuracy.toStringAsFixed(1)}m',
                        ),
                        _buildLocationInfo(
                          'Last Updated',
                          _formatTimestamp(_currentPosition!.timestamp),
                        ),
                      ] else if (_isTrackingLocation) ...[
                        const Center(child: CircularProgressIndicator()),
                        const SizedBox(height: 8),
                        const Text(
                          'Getting location...',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ] else ...[
                        const Text(
                          'Location tracking is disabled',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _toggleLocationTracking,
                        icon: Icon(
                          _isTrackingLocation ? Icons.stop : Icons.play_arrow,
                        ),
                        label: Text(
                          _isTrackingLocation
                              ? 'Stop Tracking'
                              : 'Start Tracking',
                        ),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: _isTrackingLocation
                              ? Colors.red
                              : Colors.green,
                          foregroundColor: Colors.white,
                        ),
                      ),
                      if (_isTrackingLocation) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.shade50,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                color: Colors.green,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Location is being updated every 30 seconds',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Your location is securely shared with SafePath to provide emergency alerts and safety updates.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationInfo(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          Text(value),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inSeconds < 60) {
      return '${difference.inSeconds}s ago';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else {
      return '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }
}
