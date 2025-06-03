

// lib/models/bus_location.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

part 'bus_location.freezed.dart';
part 'bus_location.g.dart';

class LatLngConverter implements JsonConverter<LatLng, Map<String, dynamic>> {
  const LatLngConverter();

  @override
  LatLng fromJson(Map<String, dynamic> json) {
    return LatLng(json['latitude'] as double, json['longitude'] as double);
  }

  @override
  Map<String, dynamic> toJson(LatLng latLng) {
    return {
      'latitude': latLng.latitude,
      'longitude': latLng.longitude,
    };
  }
}

@freezed
sealed class BusLocation with _$BusLocation {
  const factory BusLocation({
    required String busId,
    @LatLngConverter() required LatLng position,
    required int estimatedArrivalTime,
  }) = _BusLocation;

  factory BusLocation.fromJson(Map<String, dynamic> json) => _$BusLocationFromJson(json);
}
