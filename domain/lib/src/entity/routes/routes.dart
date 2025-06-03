import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../grades/schedule.dart';

part 'routes.freezed.dart';

part 'routes.g.dart';

@freezed
sealed class Routes with _$Routes {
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
    @JsonKey(name: 'stops') @Default([]) List<Stop> stops,
    @JsonKey(name: 'Schedule') @Default(null) Schedule? schedule,
    @JsonKey(name: 'students') @Default([]) List<StudentInfo> students,
    @JsonKey(name: 'remaining_capacity') @Default(0) int remainingCapacity,
  }) = _Routes;

  factory Routes.fromJson(Map<String, Object?> json) => _$RoutesFromJson(json);
}
//
// @freezed
// class Schedule with _$Schedule {
//   const factory Schedule({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'name') @Default('') String name,
//     @JsonKey(name: 'start_time') @Default('') String startTime,
//     @JsonKey(name: 'end_time') @Default('') String endTime,
//   }) = _Schedule;
//
//   factory Schedule.fromJson(Map<String, Object?> json) => _$ScheduleFromJson(json);
// }


//
// {
//     "id": 0,
//     "name": "string",
//     "depot_latitude": "string",
//     "depot_longitude": "string",
//     "total_distance_text": "string",
//     "total_duration_text": "string",
//     "total_stops": 0,
//     "total_students": 0,
//     "remaining_capacity": 0,
//     "vehicle": {
//         "id": 0,
//         "name": "string",
//         "vehicle_type": "string",
//         "number_plate": "string",
//         "model": "string",
//         "capacity": 0
//     },
//     "schedule": {
//         "id": 0,
//         "name": "string",
//         "start_time": "string",
//         "end_time": "string"
//     },
//     "stops": [
//         {
//           "id": 0,
//           "latitude": "string",
//           "longitude": "string",
//           "student_ids": [
//           0
//           ],
//           "students_count": 0
//           }
//     ],
//     "students": [
//         {
//             "id": 0,
//             "full_name": "string",
//             "date_of_birth": "string",
//             "age": 0,
//             "roll_number": "string",
//             "gender": "string",
//             "latitude": "string",
//             "longitude": "string",
//             "grade_section_label": "string",
//             "stop_id": 0
//         }
//     ],
//     "driver": {
//         "id": 0,
//         "full_name": "string",
//         "email": "string",
//         "phone_number": "string",
//         "profile_picture_urls": {
//             "original": "string",
//             "medium": "string",
//             "thumb": "string"
//         },
//         "date_of_birth": "string",
//         "age": 0,
//         "license_number": "string",
//         "aadhar_number": "string",
//         "pan_number": "string",
//         "license_validity_upto": "string",
//         "emergency_contact_name": "string",
//         "emergency_contact_phone_number": "string"
//         },
//     "attendee": {
//           "id": 0,
//           "full_name": "string",
//           "email": "string",
//           "phone_number": "string",
//           "profile_picture_urls": {
//           "original": "string",
//           "medium": "string",
//           "thumb": "string"
//     },
//     "date_of_birth": "string",
//     "age": 0,
//     "aadhar_number": "string",
//     "pan_number": "string",
//     "emergency_contact_name": "string",
//     "emergency_contact_phone_number": "string"
//     }
// }