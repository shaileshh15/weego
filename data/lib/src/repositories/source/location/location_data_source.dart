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
  // final LocationSettings _locationSettings = const LocationSettings(
  //   accuracy: LocationAccuracy.high,
  //   distanceFilter: 10,
  // );
  final distanceFilter = 0;
  final timeLimit = const Duration(seconds: 60);


  LocationSettings getLocationSettings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: distanceFilter,
          forceLocationManager: true,
          //intervalDuration: const Duration(seconds: 10),
          timeLimit: timeLimit,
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
        timeLimit: timeLimit,
        pauseLocationUpdatesAutomatically: true,
        // Only set to true if our app will be started up in the background.
        showBackgroundLocationIndicator: false,
      );
    } else if (kIsWeb) {
      return WebSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
        timeLimit: timeLimit,
        maximumAge: Duration(minutes: 5),
      );
    } else {
      return LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: distanceFilter,
        timeLimit: timeLimit
      );
    }
  }

  @override
  Stream<Location> getLocationStream() {
    return Geolocator.getPositionStream(
      locationSettings: getLocationSettings(),
    ).map((position) => Location(
          latitude: position.latitude.toString(),
          longitude: position.longitude.toString(),
          heading: position.heading.toString(),
          speed: position.speed.toString(),
          timestamp: DateTime.now().toIso8601String(),
        ));
  }

  @override
  Future<Location> getCurrentLocation() async {
    logD("getCurrentLocation fetching");
    Position position = await Geolocator.getCurrentPosition(
        locationSettings: getLocationSettings());
    logD("psosition $position");
    return Location(
      latitude: position.latitude.toString(),
      longitude: position.longitude.toString(),
      heading: position.heading.toString(),
      speed: position.speed.toString(),
      timestamp: DateTime.now().toIso8601String(),
    );
  }
}
