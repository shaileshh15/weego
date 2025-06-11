part of 'home_bloc.dart';

@freezed
class HomeState with _$HomeState {
  const factory HomeState.initial() = Initial;
  const factory HomeState.loading() = Loading;
  const factory HomeState.loaded({
    required String driverName,
    required String busId,
    required int completedTrips,
    required double rating,
    Ride? todayRide,
    Ride? upcomingRide,
  }) = Loaded;
  const factory HomeState.error({required String message}) = Error;
}
