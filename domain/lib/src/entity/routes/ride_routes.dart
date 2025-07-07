import 'package:freezed_annotation/freezed_annotation.dart';

import '../rides/stop.dart';

part 'ride_routes.freezed.dart';

part 'ride_routes.g.dart';

@freezed
sealed class RideRoutes with _$RideRoutes {
  const factory RideRoutes({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'start_latitude') @Default('') String startLatitude,
    @JsonKey(name: 'start_longitude') @Default('') String startLongitude,
    @JsonKey(name: 'end_latitude') @Default('') String endLatitude,
    @JsonKey(name: 'end_longitude') @Default('') String endLongitude,
    @JsonKey(name: 'stops') @Default([]) List<Stop> stops,
  }) = _RideRoutes;

  factory RideRoutes.fromJson(Map<String, Object?> json) =>
      _$RideRoutesFromJson(json);
}
//
// @freezed
// class Stops with _$Stops {
//   const factory Stops({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'latitude') @Default('') String latitude,
//     @JsonKey(name: 'longitude') @Default('') String longitude,
//     @JsonKey(name: 'student_ids') @Default([]) List<int> studentIds,
//     @JsonKey(name: 'students_count') @Default(0) int studentsCount,
//   }) = _Stops;
//
//   factory Stops.fromJson(Map<String, Object?> json) => _$StopsFromJson(json);
// }
