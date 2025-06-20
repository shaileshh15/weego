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

  LocationSettings getLocationSettings() {
    if (defaultTargetPlatform == TargetPlatform.android) {
      return AndroidSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 100,
          forceLocationManager: true,
          intervalDuration: const Duration(seconds: 10),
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
        distanceFilter: 100,
        pauseLocationUpdatesAutomatically: true,
        // Only set to true if our app will be started up in the background.
        showBackgroundLocationIndicator: false,
      );
    } else if (kIsWeb) {
      return WebSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
        maximumAge: Duration(minutes: 5),
      );
    } else {
      return LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 100,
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
    Position position = await Geolocator.getCurrentPosition(
        locationSettings: getLocationSettings());

    return Location(
      latitude: position.latitude.toString(),
      longitude: position.longitude.toString(),
      heading: position.heading.toString(),
      speed: position.speed.toString(),
      timestamp: DateTime.now().toIso8601String(),
    );
  }
}
