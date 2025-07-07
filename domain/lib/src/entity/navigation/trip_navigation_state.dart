import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:domain/domain.dart';

import 'navigation_direction.dart';

part 'trip_navigation_state.freezed.dart';
part 'trip_navigation_state.g.dart';

@freezed
sealed class TripNavigationState with _$TripNavigationState {
  const factory TripNavigationState({
    @Default(TripStatus.notStarted) TripStatus status,
    @Default(0) int currentStopIndex,
    @Default(null) Stop? currentStop,
    @Default(null) Stop? nextStop,
    @Default(0.0) double distanceToNextStop,
    @Default(0) int estimatedTimeToNextStop,
    @Default(null) Location? currentLocation,
    @Default(null) NavigationRoute? route,
    @Default([]) List<Location> breadcrumbs,
    @Default(false) bool isNavigating,
    @Default('') String currentInstruction,
  }) = _TripNavigationState;

  factory TripNavigationState.fromJson(Map<String, Object?> json) =>
      _$TripNavigationStateFromJson(json);
}

