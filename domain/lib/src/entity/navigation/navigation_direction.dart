import 'package:freezed_annotation/freezed_annotation.dart';

part 'navigation_direction.freezed.dart';
part 'navigation_direction.g.dart';

@freezed
sealed class NavigationDirection with _$NavigationDirection {
  const factory NavigationDirection({
    @Default('') String instruction,
    @Default(0.0) double distance,
    @Default(0) int duration,
    @Default('') String maneuver,
    @JsonKey(name: 'start_location') NavigationLocation? startLocation,
    @JsonKey(name: 'end_location') NavigationLocation? endLocation,
  }) = _NavigationDirection;

  factory NavigationDirection.fromJson(Map<String, Object?> json) =>
      _$NavigationDirectionFromJson(json);
}

@freezed
sealed class NavigationLocation with _$NavigationLocation {
  const factory NavigationLocation({
    @Default(0.0) double lat,
    @Default(0.0) double lng,
  }) = _NavigationLocation;

  factory NavigationLocation.fromJson(Map<String, Object?> json) =>
      _$NavigationLocationFromJson(json);
}

@freezed
sealed class NavigationRoute with _$NavigationRoute {
  const factory NavigationRoute({
    @Default([]) List<NavigationDirection> steps,
    @Default([]) List<NavigationLocation> polylinePoints,
    @Default(0.0) double totalDistance,
    @Default(0) int totalDuration,
    @Default('') String summary,
  }) = _NavigationRoute;

  factory NavigationRoute.fromJson(Map<String, Object?> json) =>
      _$NavigationRouteFromJson(json);
}
