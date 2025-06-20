part of 'home_bloc.dart';

@freezed
sealed class HomeState with _$HomeState {
  const factory HomeState.initial() = Initial;
  const factory HomeState.loading() = Loading;
  const factory HomeState.loaded({
    required User userInfo,
    required BusLocation busLocation,
    required List<Child> children,
    required List<Child> trips,
    required int totalTrips,
    required int arrivalTime,
  }) = Loaded;
  const factory HomeState.error(String message) = Error;
}
