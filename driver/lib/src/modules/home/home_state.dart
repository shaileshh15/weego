part of 'home_bloc.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState.initial() = _Initial;
  const factory HomeState.loading() = _Loading;
  const factory HomeState.loaded({
    required String driverName,
    required String busId,
    required int completedTrips,
    required double rating,
    Ride? todayRide,
    Ride? upcomingRide,
  }) = _Loaded;
  const factory HomeState.error({required String message}) = _Error;
}
