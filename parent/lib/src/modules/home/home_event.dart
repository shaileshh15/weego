part of 'home_bloc.dart';

@freezed
sealed class HomeEvent with _$HomeEvent {
  const factory HomeEvent.started() = _Started;
  const factory HomeEvent.loadBusData() = _LoadBusData;
  const factory HomeEvent.loadChildren() = _LoadChildren;
}
