part of 'rides_bloc.dart';

@freezed
sealed class RidesState with _$RidesState {
  const factory RidesState.initial() = _Initial;
}
