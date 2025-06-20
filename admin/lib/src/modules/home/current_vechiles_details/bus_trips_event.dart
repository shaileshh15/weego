// presentation/bloc/bus_trips/bus_trips_event.dart
part of 'bus_trips_bloc.dart';

@freezed
class BusTripsEvent with _$BusTripsEvent {
  const factory BusTripsEvent.started() = _Started;
  const factory BusTripsEvent.refreshRequested() = _RefreshRequested;
  const factory BusTripsEvent.tripsReceived(List<Trip> trips) = _TripsReceived;
  const factory BusTripsEvent.streamSubscriptionRequested() = _StreamSubscriptionRequested;
}
