part of 'trip_bloc.dart';

@freezed
sealed class TripEvent with _$TripEvent {
  // const factory TripEvent.started() = _Started;
  const factory TripEvent.fetchTripDetails(int studentId) = _FetchTripDetails;
}
