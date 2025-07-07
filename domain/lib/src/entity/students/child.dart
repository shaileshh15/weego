import 'package:domain/src/entity/rides/trip.dart';
import 'package:domain/src/entity/students/student_info.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'child.freezed.dart';
part 'child.g.dart';

@freezed
sealed class Child with _$Child {
  const factory Child({
    @JsonKey(name: 'status') @Default('') String status,
    @JsonKey(name: 'boarded_at') @Default('') String boardedAt,
    @JsonKey(name: 'dropped_off_at') @Default('') String droppedOffAt,
    @JsonKey(name: 'student') StudentInfo? student,
    @JsonKey(name: 'pickup_stop') TripStop? pickupStop,
    @JsonKey(name: 'drop_off_stop') TripStop? dropOffStop,
    @JsonKey(name: 'trip') Trip? trip,
    @JsonKey(name: 'trip_stop') TripStop? tripStop,
  }) = _Child;

  factory Child.fromJson(Map<String, Object?> json) => _$ChildFromJson(json);
}

@freezed
sealed class TripStop with _$TripStop {
  const factory TripStop({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'latitude') @Default('') String latitude,
    @JsonKey(name: 'longitude') @Default('') String longitude,
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'address') @Default('') String address,
    @JsonKey(name: 'position') @Default(0) int position,
  }) = _TripStop;

  factory TripStop.fromJson(Map<String, Object?> json) => _$TripStopFromJson(json);
}

// @freezed
// sealed class Trip with _$Trip {
//   const factory Trip({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'trip_type') @Default('') String tripType,
//     @JsonKey(name: 'status') @Default('') String status,
//     @JsonKey(name: 'scheduled_at') @Default('') String scheduledAt,
//     @JsonKey(name: 'started_at') @Default('') String startedAt,
//     @JsonKey(name: 'ended_at') @Default('') String endedAt,
//     @JsonKey(name: 'start_latitude') @Default('') String startLatitude,
//     @JsonKey(name: 'start_longitude') @Default('') String startLongitude,
//     @JsonKey(name: 'end_latitude') @Default('') String endLatitude,
//     @JsonKey(name: 'end_longitude') @Default('') String endLongitude,
//   }) = _Trip;
//
//   factory Trip.fromJson(Map<String, Object?> json) => _$TripFromJson(json);
// }
//
// @freezed
// class Student with _$Student {
//   const factory Student({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'full_name') @Default('') String fullName,
//     @JsonKey(name: 'date_of_birth') @Default('') String dateOfBirth,
//     @JsonKey(name: 'age') @Default(0) int age,
//     @JsonKey(name: 'roll_number') @Default('') String rollNumber,
//     @JsonKey(name: 'gender') @Default('') String gender,
//     @JsonKey(name: 'latitude') @Default('') String latitude,
//     @JsonKey(name: 'longitude') @Default('') String longitude,
//     @JsonKey(name: 'grade_section_label') @Default('') String gradeSectionLabel,
//     @JsonKey(name: 'stop_id') @Default(0) int stopId,
//   }) = _Student;
//
//   factory Student.fromJson(Map<String, Object?> json) => _$StudentFromJson(json);
// }
//
