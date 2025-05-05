part of 'home_bloc.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState.initial() = _Initial;
  const factory HomeState.loading() = _Loading;
  const factory HomeState.loaded({
    required BusLocation busLocation,
    required List<StudentInfo> children,
    required int totalTrips,
    required int arrivalTime,
  }) = _Loaded;
  const factory HomeState.error(String message) = _Error;
}
