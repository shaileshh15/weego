// data/lib/src/source/location/location_data_source.dart
import 'dart:async';
import 'package:domain/domain.dart';
import 'package:geolocator/geolocator.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

abstract class LocationDataSource {
  Stream<Location> getLocationStream();
  Future<Location> getCurrentLocation();
}

@Injectable(as: LocationDataSource)
class LocationDataSourceImpl with LogMixin implements LocationDataSource {
  final LocationSettings _locationSettings = const LocationSettings(
    accuracy: LocationAccuracy.high,
    distanceFilter: 10,
  );

  @override
  Stream<Location> getLocationStream() {
    return Geolocator.getPositionStream(locationSettings: _locationSettings, )
      .map((position) => Location(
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
      desiredAccuracy: LocationAccuracy.high
    );

    return Location(
      latitude: position.latitude.toString(),
      longitude: position.longitude.toString(),
      heading: position.heading.toString(),
      speed: position.speed.toString(),
      timestamp: DateTime.now().toIso8601String(),
    );
  }
}