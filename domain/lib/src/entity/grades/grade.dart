import 'package:freezed_annotation/freezed_annotation.dart';

part 'grade.freezed.dart';

part 'grade.g.dart';

@freezed
class Grade with _$Grade {
  const factory Grade({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'grade') @Default('') String grade,
    @JsonKey(name: 'section') @Default('') String section,
    @JsonKey(name: 'label') @Default('') String label,
    @JsonKey(name: 'schedule_id') @Default(0) int scheduleId,
    @JsonKey(name: 'schedule_name') @Default('') String scheduleName,
    @JsonKey(name: 'schedule_label') @Default('') String scheduleLabel,
    @JsonKey(name: 'schedule') Schedule? schedule,
  }) = _Grade;

  factory Grade.fromJson(Map<String, Object?> json) => _$GradeFromJson(json);

  const Grade._();
}

@freezed
class Schedule with _$Schedule {
  const factory Schedule({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'start_time') @Default('') String startTime,
    @JsonKey(name: 'end_time') @Default('') String endTime,
  }) = _Schedule;

  factory Schedule.fromJson(Map<String, Object?> json) =>
      _$ScheduleFromJson(json);

  const Schedule._();
}
