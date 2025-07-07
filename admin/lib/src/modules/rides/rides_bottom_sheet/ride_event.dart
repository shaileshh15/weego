part of 'ride_bloc.dart';

@freezed
sealed class RideEvent with _$RideEvent {
  const factory RideEvent.fetchRide({required int rideId}) = _FetchRide;
  const factory RideEvent.updateRideStatus({required String status}) = _UpdateRideStatus;
  const factory RideEvent.pickupStudent({
    required String stopId,
    required String studentId
  }) = _PickupStudent;
  const factory RideEvent.completeStop({required String stopId}) = _CompleteStop;
}
