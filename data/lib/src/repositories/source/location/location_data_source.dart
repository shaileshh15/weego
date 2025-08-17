// data/lib/src/source/location/location_data_source.dart
import 'dart:async';
import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

abstract class LocationDataSource {
  Stream<Location> getLocationStream();
  Future<Location> getCurrentLocation();
}

@Injectable(as: LocationDataSource)
class LocationDataSourceImpl with LogMixin implements LocationDataSource {
  final distanceFilter = 0;  // 0 means no distance filter - update on any movement
 // final timeLimit = const Duration(seconds: 15);  // Reduced from 60 to 15 seconds


  LocationSettings getLocationSettings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: distanceFilter,
          forceLocationManager: true,
          //intervalDuration: const Duration(seconds: 10),
          //timeLimit: timeLimit,
          //(Optional) Set foreground notification config to keep the app alive
          //when going to the background
          foregroundNotificationConfig: const ForegroundNotificationConfig(
            notificationText:
                "Example app will continue to receive your location even when you aren't using it",
            notificationTitle: "Running in Background",
            enableWakeLock: true,
          ));
    } else if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      return AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.fitness,
        distanceFilter: distanceFilter,
        allowBackgroundLocationUpdates: true,
       // timeLimit: timeLimit,
        pauseLocationUpdatesAutomatically: true,
        // Only set to true if our app will be started up in the background.
        showBackgroundLocationIndicator: false,
      );
    } else if (kIsWeb) {
      return WebSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
        //timeLimit: timeLimit,
        maximumAge: Duration(minutes: 5),
      );
    } else {
      return LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
        //timeLimit: timeLimit
      );
    }
  }

  @override
  Stream<Location> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: getLocationSettings(),
    ).map((position) => Location(
          latitude: position.latitude,
          longitude: position.longitude,
          heading: position.heading.toString(),
          speed: position.speed.toString(),
          timestamp: DateTime.now().toIso8601String(),
        ));
  }

  @override
  Future<Location> getCurrentLocation() async {
    logD("getCurrentLocation fetching");
    
    try {
      // Check if location services are enabled
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        logE('Location services are disabled');
        throw Exception('Location services are disabled. Please enable location services and try again.');
      }

      // Check for location permissions
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          logE('Location permissions are denied');
          throw Exception('Location permissions are denied. Please grant location permission and try again.');
        }
      }
      
      if (permission == LocationPermission.deniedForever) {
        logE('Location permissions are permanently denied');
        throw Exception('Location permissions are permanently denied. Please enable location permission in settings.');
      }

      // Try to get high accuracy location first with shorter timeout
      try {
        logD("Attempting high accuracy location...");
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: getLocationSettings(),
        ).timeout(const Duration(seconds: 120));

        logD("High accuracy position: $position");
        return Location(
          latitude: position.latitude,
          longitude: position.longitude,
          heading: position.heading.toString(),
          speed: position.speed.toString(),
          timestamp: DateTime.now().toIso8601String(),
        );
      } on TimeoutException {
        logD("High accuracy location timed out, trying medium accuracy...");
        
        // Fallback to medium accuracy with shorter timeout
        Position position = await Geolocator.getCurrentPosition(
          locationSettings: LocationSettings(
            accuracy: LocationAccuracy.medium,
            distanceFilter: 0,
            timeLimit: const Duration(seconds: 60),
          ),
        ).timeout(const Duration(seconds: 60));
        
        logD("Medium accuracy position: $position");
        return Location(
          latitude: position.latitude,
          longitude: position.longitude,
          heading: position.heading.toString(),
          speed: position.speed.toString(),
          timestamp: DateTime.now().toIso8601String(),
        );
      }
    } catch (e) {
      logE("Error getting current location: $e");
      
      // Last resort: try to get last known position
      try {
        logD("Attempting to get last known position...");
        Position? lastKnown = await Geolocator.getLastKnownPosition();
        if (lastKnown != null) {
          logD("Using last known position: $lastKnown");
          return Location(
            latitude: lastKnown.latitude,
            longitude: lastKnown.longitude,
            heading: lastKnown.heading.toString(),
            speed: lastKnown.speed.toString(),
            timestamp: DateTime.now().toIso8601String(),
          );
        }
      } catch (lastKnownError) {
        logE("Failed to get last known position: $lastKnownError");
      }
      
      // If all fails, rethrow the original error
      rethrow;
    }
  }
}
