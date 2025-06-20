// bloc/trip_summary_state.dart
part of 'trip_summary_bloc.dart';

@freezed
class TripSummaryState with _$TripSummaryState {
  const factory TripSummaryState.initial() = Initial;
  const factory TripSummaryState.loading() = Loading;
  const factory TripSummaryState.empty() = Empty;
  const factory TripSummaryState.loaded({
    required String driverName,
    required String busId,
    required List<Trip> trips,
    required LatLng currentLocation,
    required int expandedTripIndex,
  }) = Loaded;
  const factory TripSummaryState.error(String message) = Error;
}