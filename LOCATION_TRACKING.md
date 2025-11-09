# Location Tracking Feature

## Overview

The SafePath Mobile app now includes **continuous location tracking** that automatically updates your location to the backend server for emergency monitoring and safety alerts.

## How It Works

### Automatic Tracking

- **Starts automatically** when you log in
- **Updates every 30 seconds** via timer
- **Real-time updates** when you move more than 10 meters
- **Runs in background** (on supported platforms)

### Location Data Sent

Each location update includes:

- **Latitude & Longitude**: Your GPS coordinates
- **Accuracy**: How precise the location is (in meters)
- **Altitude**: Height above sea level
- **Heading**: Direction of movement
- **Speed**: Current speed
- **Timestamp**: When the location was captured
- **Address**: Human-readable address via Google Geocoding API

### API Integration

**Endpoint**: `https://ggvinfwbpiujqmvrdiwt.supabase.co/functions/v1/update-user-location`

**Headers**:

- `Content-Type: application/json`
- `Authorization: Bearer {user_id}`
- `apikey: {access_token}`

**Body**:

```json
{
  "latitude": 37.7749,
  "longitude": -122.4194,
  "accuracy": 5.0,
  "altitude": 10.5,
  "heading": 45.0,
  "speed": 2.5,
  "timestamp": "2025-11-09T12:34:56.789Z",
  "address": "123 Main St, San Francisco, CA 94102"
}
```

## Permissions

### iOS

Required permissions in `Info.plist`:

- `NSLocationWhenInUseUsageDescription`: For foreground location
- `NSLocationAlwaysAndWhenInUseUsageDescription`: For background location
- `NSLocationAlwaysUsageDescription`: For continuous location
- Background modes: `location`, `fetch`

### Android

Required permissions in `AndroidManifest.xml`:

- `ACCESS_FINE_LOCATION`: Precise location
- `ACCESS_COARSE_LOCATION`: Approximate location
- `ACCESS_BACKGROUND_LOCATION`: Background location
- `INTERNET`: Network communication

## User Interface

The home screen displays:

- **Location Icon**: Green when tracking, grey when stopped
- **Current Coordinates**: Latitude and longitude
- **Accuracy**: Precision of location in meters
- **Last Updated**: Time since last update
- **Start/Stop Button**: Toggle tracking on/off
- **Status Indicator**: Visual feedback of tracking state

## Features

✅ **Automatic Start**: Begins tracking immediately after login
✅ **Periodic Updates**: Every 30 seconds
✅ **Movement Detection**: Updates on 10+ meter movement
✅ **Geocoding**: Converts coordinates to addresses
✅ **Error Handling**: Graceful handling of permission denials
✅ **Background Support**: Continues when app is in background
✅ **Low Battery Impact**: Optimized update intervals
✅ **Privacy Aware**: Clear UI indicators when tracking

## Usage

### Programmatic Control

```dart
// Import the service
import '../services/location_service.dart';

// Create instance
final locationService = LocationService();

// Start tracking
await locationService.startLocationTracking();

// Stop tracking
locationService.stopLocationTracking();

// Get current position
final position = await locationService.getCurrentPosition();

// Check if tracking
bool isActive = locationService.isTracking;

// Get last known position
Position? last = locationService.lastPosition;
```

## Google Geocoding API

**API Key**: `AIzaSyCeRvkRg8pVq3NJnpMnQuFgaG7jyLZAPCA`

Used to convert GPS coordinates to human-readable addresses:

- **Endpoint**: `https://maps.googleapis.com/maps/api/geocode/json`
- **Rate Limit**: Consider API quota limits
- **Fallback**: Location updates work without geocoding if API fails

## Security

- **Authentication Required**: All location updates require valid Supabase session
- **Encrypted Transport**: HTTPS for all API calls
- **User Control**: Users can stop tracking at any time
- **Permission Based**: Requires explicit user permission grant

## Testing

1. **Run the app**: `flutter run`
2. **Login** with any account
3. **Grant location permission** when prompted
4. **Watch the home screen** update with location data
5. **Move around** to see real-time updates
6. **Check server logs** to verify updates are received

## Troubleshooting

### Location Not Updating

- Check if location services are enabled on device
- Verify app has location permissions granted
- Check network connectivity
- Review console logs for error messages

### Permission Denied

- Go to device Settings → App Permissions
- Enable Location permission for SafePath
- Grant "Always" permission for background tracking

### API Errors

- Verify Supabase function URL is correct
- Check authentication token is valid
- Review server-side logs for errors
- Ensure user has valid session

## Configuration

### Update Intervals

Modify in `location_service.dart`:

```dart
static const int updateIntervalSeconds = 30; // Change as needed
```

### Movement Threshold

Modify in `location_service.dart`:

```dart
const locationSettings = LocationSettings(
  accuracy: LocationAccuracy.high,
  distanceFilter: 10, // Change distance in meters
);
```

## Future Enhancements

- [ ] Battery-aware tracking intervals
- [ ] Offline location queue
- [ ] Geofencing alerts
- [ ] Location history visualization
- [ ] Emergency SOS with location
- [ ] Share location with contacts
- [ ] Custom tracking intervals per user preference

---

**Note**: This feature is essential for the SafePath emergency alert system. Keep location permissions enabled for best protection.
