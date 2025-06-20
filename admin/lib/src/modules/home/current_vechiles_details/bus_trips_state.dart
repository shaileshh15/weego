// presentation/bloc/bus_trips/bus_trips_state.dart
part of 'bus_trips_bloc.dart';

@freezed
class BusTripsState with _$BusTripsState {
  const factory BusTripsState.initial() = Initial;
  const factory BusTripsState.empty() = Empty;
  const factory BusTripsState.loading() = Loading;
  const factory BusTripsState.loaded(List<Trip> trips) = Loaded;
  const factory BusTripsState.error(String message) = Error;
}