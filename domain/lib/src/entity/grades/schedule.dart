import 'package:freezed_annotation/freezed_annotation.dart';


part 'schedule.freezed.dart';

part 'schedule.g.dart';


@freezed
sealed class Schedule with _$Schedule {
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
