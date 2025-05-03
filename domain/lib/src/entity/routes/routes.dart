import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'routes.freezed.dart';

part 'routes.g.dart';

@freezed
class Routes with _$Routes {
  const factory Routes({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'depot_latitude') @Default('') String depotLatitude,
    @JsonKey(name: 'depot_longitude') @Default('') String depotLongitude,
    @JsonKey(name: 'schedule_id') @Default(0) int scheduleId,
    @JsonKey(name: 'schedule_name') @Default('') String scheduleName,
    @JsonKey(name: 'vehicle_id') @Default(0) int vehicleId,
    @JsonKey(name: 'vehicle_name') @Default('') String vehicleName,
    @JsonKey(name: 'total_distance_text') @Default("") String totalDistanceText,
    @JsonKey(name: 'total_duration_text') @Default('') String totalDurationText,
    @JsonKey(name: 'total_stops') @Default(0) int totalStops,
    @JsonKey(name: 'total_students') @Default(0) int totalStudents,
    @JsonKey(name: 'driver') @Default(null) Driver? driver,
    @JsonKey(name: 'vehicle') @Default(null) Vehicle? vehicle,
    @JsonKey(name: 'attendee') @Default(null) Attendee? attendee,
    //@JsonKey(name: 'schedule') @Default(null) Attendee? schedule,
  }) = _Routes;

  factory Routes.fromJson(Map<String, Object?> json) => _$RoutesFromJson(json);
}
