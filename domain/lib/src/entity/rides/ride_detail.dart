import 'package:domain/domain.dart';
import 'package:domain/src/entity/rides/stop.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'location.dart';

part 'ride_detail.freezed.dart';
part 'ride_detail.g.dart';

@freezed
sealed class RideDetail with _$RideDetail {
  const factory RideDetail({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'trip_type') @Default('') String tripType,
    @JsonKey(name: 'status') @Default('') String status,
    @JsonKey(name: 'scheduled_at') @Default(null) DateTime? scheduledAt,
    @JsonKey(name: 'started_at') @Default(null) DateTime? startedAt,
    @JsonKey(name: 'ended_at') @Default(null) DateTime? endedAt,
   // @JsonKey(name: 'route_name') @Default('') String routeName,
   // @JsonKey(name: 'driver_name') @Default('') String driverName,
    //@JsonKey(name: 'attendee_name') @Default('') String attendeeName,
   // @JsonKey(name: 'vehicle_name') @Default('') String vehicleName,
    @JsonKey(name: 'start_latitude') @Default('0.0') String? startLatitude,
    @JsonKey(name: 'start_longitude') @Default('0.0') String? startLongitude,
    @JsonKey(name: 'end_latitude') @Default('') String? endLatitude,
    @JsonKey(name: 'end_longitude') @Default('') String? endLongitude,
    @JsonKey(name: 'vehicle') @Default(null) Vehicle? vehicle,
    @JsonKey(name: 'route') @Default(null) Routes? route,
    @JsonKey(name: 'driver') @Default(null) Driver? driver,
    @JsonKey(name: 'attendee') @Default(null) Attendee? attendee,
    @JsonKey(name: 'trip_stops') @Default([]) List<Stop> stops,
    @JsonKey(name: 'trip_students') @Default([]) List<RideStudent> students,
    @JsonKey(name: 'trip_locations') @Default([]) List<Location> locations,
  }) = _RideDetail;

  factory RideDetail.fromJson(Map<String, Object?> json) => _$RideDetailFromJson(json);
}

extension RideDetailExtension on RideDetail {
  // get the current parent student pick up and  dropped_off_at list of Trip Student
  List<RideStudent> getCurrentParentStudent(int studentId) {
    return students
        .where((element) => element.student?.id == studentId)
        .toList();
  }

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
// @freezed
// class Locations with _$Locations {
//   const factory Locations({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'latitude') @Default('') String latitude,
//     @JsonKey(name: 'longitude') @Default('') String longitude,
//     @JsonKey(name: 'speed') @Default('') String speed,
//     @JsonKey(name: 'location_type') @Default('') String locationType,
//     @JsonKey(name: 'recorded_at') @Default('') String recordedAt,
//   }) = _Locations;
//
//   factory Locations.fromJson(Map<String, Object?> json) => _$LocationsFromJson(json);
// }

@freezed
sealed class RideStudent with _$RideStudent {
  const factory RideStudent({
    @JsonKey(name: 'status') @Default('') String status,
    @JsonKey(name: 'boarded_at') @Default('') String boardedAt,
    @JsonKey(name: 'dropped_off_at') @Default('') String droppedOffAt,
    @JsonKey(name: 'latitude') @Default('') String latitude,
    @JsonKey(name: 'longitude') @Default('') String longitude,
    @JsonKey(name: 'student') @Default(null) StudentInfo? student,
    @JsonKey(name: 'trip_stop') @Default(null) Stop? tripStop,
    @JsonKey(name: 'pickup_stop') @Default(null) Stop? pickupStop,
    @JsonKey(name: 'drop_off_stop') @Default(null) Stop? dropOffStop,
    @ignoreParam @Default(false) bool? isPickedUp,
  }) = _RideStudent;

  factory RideStudent.fromJson(Map<String, Object?> json) => _$RideStudentFromJson(json);
}

// @freezed
// class Stops with _$Stops {
//   const factory Stops({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'latitude') @Default('') String latitude,
//     @JsonKey(name: 'longitude') @Default('') String longitude,
//     @JsonKey(name: 'skip') @Default(false) bool skip,
//     @JsonKey(name: 'reached_at') @Default('') String reachedAt,
//     @JsonKey(name: 'student_ids') @Default([]) List<int> studentIds,
//     @JsonKey(name: 'students_count') @Default(0) int studentsCount,
//   }) = _Stops;
//
//   factory Stops.fromJson(Map<String, Object?> json) => _$StopsFromJson(json);
// }

