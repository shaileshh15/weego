part of 'progressive_navigation_bloc.dart';

@freezed
class ProgressiveNavigationEvent with _$ProgressiveNavigationEvent {
  /// Initialize the progressive navigation system with trip details
  const factory ProgressiveNavigationEvent.initializeProgressiveNavigation({
    required int tripId,
  }) = _InitializeProgressiveNavigation;

  /// Start the progressive trip and begin navigation
  const factory ProgressiveNavigationEvent.startProgressiveTrip() = _StartProgressiveTrip;

  /// Update vehicle location with smooth animation
  const factory ProgressiveNavigationEvent.updateVehicleLocation({
    required Location location,
  }) = _UpdateVehicleLocation;

  /// Complete current stop and activate next route segment
  const factory ProgressiveNavigationEvent.completeCurrentStop() = _CompleteCurrentStop;

  /// End the progressive trip
  const factory ProgressiveNavigationEvent.endProgressiveTrip() = _EndProgressiveTrip;
}