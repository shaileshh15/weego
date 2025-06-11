part of 'trip_bloc.dart';

@freezed
sealed class TripState with _$TripState {
  const factory TripState.initial() = Initial;
  const factory TripState.loading() = Loading;
  const factory TripState.loaded(Child child, RideDetail ride, Location location) = Loaded;
  const factory TripState.error(String message) = Error;
  const factory TripState.empty(String message) = Empty;
}
