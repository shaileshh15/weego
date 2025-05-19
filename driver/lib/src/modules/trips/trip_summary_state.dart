// bloc/trip_summary_state.dart
part of 'trip_summary_bloc.dart';

@freezed
class TripSummaryState with _$TripSummaryState {
  const factory TripSummaryState.initial() = _Initial;
  const factory TripSummaryState.loading() = _Loading;
  const factory TripSummaryState.empty() = _Empty;
  const factory TripSummaryState.loaded({
    required String driverName,
    required String busId,
    required List<Ride> trips,
    required LatLng currentLocation,
  }) = _Loaded;
  const factory TripSummaryState.error(String message) = _Error;
}