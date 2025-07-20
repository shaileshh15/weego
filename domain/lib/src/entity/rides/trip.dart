import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip.freezed.dart';

part 'trip.g.dart';

@freezed
sealed class Trip with _$Trip {
  const factory Trip({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'trip_type') @Default('') String tripType,
    @JsonKey(name: 'status') @Default('') String status,
    @JsonKey(name: 'scheduled_at') DateTime? scheduledAt,
    @JsonKey(name: 'started_at') DateTime? startedAt,
    @JsonKey(name: 'ended_at') DateTime? endedAt,
    @JsonKey(name: 'start_latitude') @Default('') String startLatitude,
    @JsonKey(name: 'start_longitude') @Default('') String startLongitude,
    @JsonKey(name: 'end_latitude') @Default('') String endLatitude,
    @JsonKey(name: 'end_longitude') @Default('') String endLongitude,
    @JsonKey(name: 'total_stops') @Default(0) int totalStops,
    @JsonKey(name: 'total_students') @Default(0) int totalStudents,
    @JsonKey(name: 'route') Routes? route,
    @JsonKey(name: 'vehicle') Vehicle? vehicle,
    @JsonKey(name: 'driver') Driver? driver,
    @JsonKey(name: 'attendee') Attendee? attendee,
    String? timing,
    @Default(true) bool canStartRide,
  }) = _Ride;

  factory Trip.fromJson(Map<String, Object?> json) => _$RideFromJson(json);
}

extension TripInfoExtension on Trip {
  // Custom toJson with condition
  Map<String, dynamic> toFilteredJson({bool ignoreId = false}) {
    final data = toJson();
    if (ignoreId) {
      data.remove('id'); // Remove sensitive field based on condition
    }
    return data;
  }
}
//
// // trip stop object
// @freezed
// class TripStops with _$TripStops {
//   const factory TripStops({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'latitude') @Default('') String latitude,
//     @JsonKey(name: 'longitude') @Default('') String longitude,
//     @JsonKey(name: 'skip') @Default(false) bool skip,
//     @JsonKey(name: 'reached_at') @Default('') String reachedAt,
//     @JsonKey(name: 'student_ids') List<int>? studentIds,
//     @JsonKey(name: 'students_count') @Default(0) int studentsCount,
//   }) = _TripStops;
//
//   factory TripStops.fromJson(Map<String, Object?> json) =>
//       _$TripStopsFromJson(json);
// }
//
// extension TripStopsExtension on TripStops {
//   // check the student Id in the studentId adn define it is pickUp
//   bool isPickUp(int studentId) {
//     return studentIds?.contains(studentId) ?? false;
//   }
// }
//
// @freezed
// class TripLocation with _$TripLocation {
//   const factory TripLocation({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'latitude') @Default('') String latitude,
//     @JsonKey(name: 'longitude') @Default('') String longitude,
//     @JsonKey(name: 'speed') String? speed,
//     @JsonKey(name: 'location_type') String? locationType,
//     @JsonKey(name: 'recorded_at') String? recordedAt,
//   }) = _TripLocation;
//
//   factory TripLocation.fromJson(Map<String, Object?> json) =>
//       _$TripLocationFromJson(json);
// }
//
// @freezed
// class TripStudent with _$TripStudent {
//   const factory TripStudent({
//     @JsonKey(name: 'status') @Default('') String status,
//     @JsonKey(name: 'boarded_at') @Default('') String boardedAt,
//     @JsonKey(name: 'dropped_off_at') @Default('') String droppedOffAt,
//     @JsonKey(name: 'latitude') @Default('') String latitude,
//     @JsonKey(name: 'longitude') @Default('') String longitude,
//     @JsonKey(name: 'trip_stop_id') @Default(0) int tripStopId,
//     @JsonKey(name: 'student') @Default(null) StudentInfo? student,
//   }) = _TripStudent;
//
//   factory TripStudent.fromJson(Map<String, Object?> json) =>
//       _$TripStudentFromJson(json);
// }
