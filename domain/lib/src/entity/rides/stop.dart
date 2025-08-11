// File: lib/models/stop.dart
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import '../students/student_info.dart';
import 'location.dart';

part 'stop.g.dart';

part 'stop.freezed.dart';

@freezed
sealed class Stop with _$Stop {
  const factory Stop({
    //required int stopNumber,
    @JsonKey(name: 'name') @Default("") String name,
    // required Location location,
    // required List<StudentInfo> students,
    DateTime? scheduledArrival,
    DateTime? actualArrival,
    DateTime? confirmed,
    @Default(false) bool isCompleted,
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'latitude', fromJson: parseDouble) @Default(0.0) double latitude,
    @JsonKey(name: 'longitude', fromJson: parseDouble) @Default(0.0) double longitude,
    @JsonKey(name: 'position') @Default(0) int position,
    @JsonKey(name: 'address') @Default('') String address,
    @JsonKey(name: 'skip') @Default(false) bool skip,
    @JsonKey(name: 'completed') @Default(false) bool completed,
    @JsonKey(name: 'reached_at') @Default(null) DateTime? reachedAt,
    @JsonKey(name: 'student_ids') @Default([]) List<int> studentIds,
    @JsonKey(name: 'students_count') @Default(0) int studentsCount,
    @JsonKey(name: 'students') @Default([]) List<RideStudent> students,

    // @JsonKey(name: 'id') @Default(0) int id,
    // @JsonKey(name: 'latitude') @Default('') String latitude,
    // @JsonKey(name: 'longitude') @Default('') String longitude,
  }) = _Stop;

  factory Stop.fromJson(Map<String, dynamic> json) => _$StopFromJson(json);
}

extension StopExtension on Stop {
  // check the student Id in the studentId adn define it is pickUp
  bool isPickUp(int studentId) {
    return studentIds?.contains(studentId) ?? false;
  }
}
