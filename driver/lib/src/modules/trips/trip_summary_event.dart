
part of 'trip_summary_bloc.dart';

@freezed
class TripSummaryEvent with _$TripSummaryEvent {
  const factory TripSummaryEvent.fetchTrips() = _FetchTrips;
  const factory TripSummaryEvent.startRide(int tripId) = _StartRide;
  const factory TripSummaryEvent.expandTrip(int index) = _ExpandTrip;
}