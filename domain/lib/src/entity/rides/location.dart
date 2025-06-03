import 'package:freezed_annotation/freezed_annotation.dart';

part 'location.g.dart';

part 'location.freezed.dart';

@freezed
sealed class Location with _$Location {
  const factory Location({
    // required double latitude,
    // required double longitude,
    // required String address,
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'latitude') @Default('') String latitude,
    @JsonKey(name: 'longitude') @Default('') String longitude,
    @JsonKey(name: 'heading') @Default('') String heading,
    @JsonKey(name: 'timestamp') @Default('') String timestamp,
    @JsonKey(name: 'speed') @Default('') String speed,
    @JsonKey(name: 'location_type') @Default('') String locationType,
    @JsonKey(name: 'recorded_at') @Default('') String recordedAt,
  }) = _Location;

  factory Location.fromJson(Map<String, dynamic> json) =>
      _$LocationFromJson(json);
}
