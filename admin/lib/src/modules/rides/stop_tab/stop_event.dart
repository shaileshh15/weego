part of 'stop_bloc.dart';

@freezed
sealed class StopEvent with _$StopEvent {
  const factory StopEvent.started() = _Started;

  const factory StopEvent.fetchAllStop(
    int rideId,
  ) = _FetchAllStop;
  const factory StopEvent.withAllStops(
      List<Stop> stops,
      List<RideStudent> students,
      ) = _WithAllStops;
}
