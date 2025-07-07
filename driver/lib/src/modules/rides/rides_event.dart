part of 'rides_bloc.dart';

@freezed
class RidesEvent with _$RidesEvent {
  const factory RidesEvent.started() = _Started;
}
