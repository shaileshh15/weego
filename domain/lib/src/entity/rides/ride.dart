import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'ride.freezed.dart';
part 'ride.g.dart';

@freezed
class Ride with _$Ride {
  const factory Ride({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'trip_type') @Default('') String tripType,
    @JsonKey(name: 'status') @Default('') String status,
    @JsonKey(name: 'scheduled_at') DateTime? scheduledAt,
    @JsonKey(name: 'started_at') DateTime? startedAt,
    @JsonKey(name: 'ended_at') DateTime? endedAt,
    @JsonKey(name: 'total_stops') @Default(0) int totalStops,
    @JsonKey(name: 'total_students') @Default(0) int totalStudents,
    @JsonKey(name: 'route') Routes? route,
    @JsonKey(name: 'vehicle') Vehicle? vehicle,
    @JsonKey(name: 'driver') Driver? driver,
    @JsonKey(name: 'attendee') Attendee? attendee,
  }) = _Ride;

  factory Ride.fromJson(Map<String, Object?> json) => _$RideFromJson(json);
}
