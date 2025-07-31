// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'progressive_navigation_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ProgressiveNavigationEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProgressiveNavigationEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ProgressiveNavigationEvent()';
  }
}

/// @nodoc
class $ProgressiveNavigationEventCopyWith<$Res> {
  $ProgressiveNavigationEventCopyWith(ProgressiveNavigationEvent _,
      $Res Function(ProgressiveNavigationEvent) __);
}

/// @nodoc

class _InitializeProgressiveNavigation implements ProgressiveNavigationEvent {
  const _InitializeProgressiveNavigation({required this.tripId});

  final int tripId;

  /// Create a copy of ProgressiveNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InitializeProgressiveNavigationCopyWith<_InitializeProgressiveNavigation>
      get copyWith => __$InitializeProgressiveNavigationCopyWithImpl<
          _InitializeProgressiveNavigation>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InitializeProgressiveNavigation &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId);

  @override
  String toString() {
    return 'ProgressiveNavigationEvent.initializeProgressiveNavigation(tripId: $tripId)';
  }
}

/// @nodoc
abstract mixin class _$InitializeProgressiveNavigationCopyWith<$Res>
    implements $ProgressiveNavigationEventCopyWith<$Res> {
  factory _$InitializeProgressiveNavigationCopyWith(
          _InitializeProgressiveNavigation value,
          $Res Function(_InitializeProgressiveNavigation) _then) =
      __$InitializeProgressiveNavigationCopyWithImpl;
  @useResult
  $Res call({int tripId});
}

/// @nodoc
class __$InitializeProgressiveNavigationCopyWithImpl<$Res>
    implements _$InitializeProgressiveNavigationCopyWith<$Res> {
  __$InitializeProgressiveNavigationCopyWithImpl(this._self, this._then);

  final _InitializeProgressiveNavigation _self;
  final $Res Function(_InitializeProgressiveNavigation) _then;

  /// Create a copy of ProgressiveNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tripId = null,
  }) {
    return _then(_InitializeProgressiveNavigation(
      tripId: null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _StartProgressiveTrip implements ProgressiveNavigationEvent {
  const _StartProgressiveTrip();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _StartProgressiveTrip);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ProgressiveNavigationEvent.startProgressiveTrip()';
  }
}

/// @nodoc

class _UpdateVehicleLocation implements ProgressiveNavigationEvent {
  const _UpdateVehicleLocation({required this.location});

  final Location location;

  /// Create a copy of ProgressiveNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdateVehicleLocationCopyWith<_UpdateVehicleLocation> get copyWith =>
      __$UpdateVehicleLocationCopyWithImpl<_UpdateVehicleLocation>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdateVehicleLocation &&
            (identical(other.location, location) ||
                other.location == location));
  }

  @override
  int get hashCode => Object.hash(runtimeType, location);

  @override
  String toString() {
    return 'ProgressiveNavigationEvent.updateVehicleLocation(location: $location)';
  }
}

/// @nodoc
abstract mixin class _$UpdateVehicleLocationCopyWith<$Res>
    implements $ProgressiveNavigationEventCopyWith<$Res> {
  factory _$UpdateVehicleLocationCopyWith(_UpdateVehicleLocation value,
          $Res Function(_UpdateVehicleLocation) _then) =
      __$UpdateVehicleLocationCopyWithImpl;
  @useResult
  $Res call({Location location});

  $LocationCopyWith<$Res> get location;
}

/// @nodoc
class __$UpdateVehicleLocationCopyWithImpl<$Res>
    implements _$UpdateVehicleLocationCopyWith<$Res> {
  __$UpdateVehicleLocationCopyWithImpl(this._self, this._then);

  final _UpdateVehicleLocation _self;
  final $Res Function(_UpdateVehicleLocation) _then;

  /// Create a copy of ProgressiveNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? location = null,
  }) {
    return _then(_UpdateVehicleLocation(
      location: null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as Location,
    ));
  }

  /// Create a copy of ProgressiveNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get location {
    return $LocationCopyWith<$Res>(_self.location, (value) {
      return _then(_self.copyWith(location: value));
    });
  }
}

/// @nodoc

class _CompleteCurrentStop implements ProgressiveNavigationEvent {
  const _CompleteCurrentStop();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _CompleteCurrentStop);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ProgressiveNavigationEvent.completeCurrentStop()';
  }
}

/// @nodoc

class _EndProgressiveTrip implements ProgressiveNavigationEvent {
  const _EndProgressiveTrip();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _EndProgressiveTrip);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ProgressiveNavigationEvent.endProgressiveTrip()';
  }
}

/// @nodoc
mixin _$ProgressiveNavigationState {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is ProgressiveNavigationState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ProgressiveNavigationState()';
  }
}

/// @nodoc
class $ProgressiveNavigationStateCopyWith<$Res> {
  $ProgressiveNavigationStateCopyWith(ProgressiveNavigationState _,
      $Res Function(ProgressiveNavigationState) __);
}

/// @nodoc

class Initial implements ProgressiveNavigationState {
  const Initial();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is Initial);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ProgressiveNavigationState.initial()';
  }
}

/// @nodoc

class Loading implements ProgressiveNavigationState {
  const Loading();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is Loading);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'ProgressiveNavigationState.loading()';
  }
}

/// @nodoc

class Loaded implements ProgressiveNavigationState {
  const Loaded(
      {required this.rideDetail,
      required this.currentLocation,
      required final List<RouteSegment> routeSegments,
      required this.activeSegmentIndex,
      required final Set<gmaps.Polyline> polylines,
      required final Set<gmaps.Marker> markers,
      required this.vehiclePosition,
      required this.totalDistance,
      required this.estimatedDuration,
      required this.isNavigationActive,
      required this.vehicleSpeed,
      required this.distanceToNextStop,
      required this.currentLane,
      this.isStartingTrip = false,
      this.hasArrivedAtCurrentStop = false,
      this.allStopsCompleted = false})
      : _routeSegments = routeSegments,
        _polylines = polylines,
        _markers = markers;

  final RideDetail rideDetail;
  final Location currentLocation;
  final List<RouteSegment> _routeSegments;
  List<RouteSegment> get routeSegments {
    if (_routeSegments is EqualUnmodifiableListView) return _routeSegments;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_routeSegments);
  }

  final int activeSegmentIndex;
  final Set<gmaps.Polyline> _polylines;
  Set<gmaps.Polyline> get polylines {
    if (_polylines is EqualUnmodifiableSetView) return _polylines;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(_polylines);
  }

  final Set<gmaps.Marker> _markers;
  Set<gmaps.Marker> get markers {
    if (_markers is EqualUnmodifiableSetView) return _markers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(_markers);
  }

  final gmaps.LatLng vehiclePosition;
  final double totalDistance;
  final int estimatedDuration;
  final bool isNavigationActive;
  final double vehicleSpeed;
  final double distanceToNextStop;
  final String currentLane;
  @JsonKey()
  final bool isStartingTrip;
  @JsonKey()
  final bool hasArrivedAtCurrentStop;
  @JsonKey()
  final bool allStopsCompleted;

  /// Create a copy of ProgressiveNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $LoadedCopyWith<Loaded> get copyWith =>
      _$LoadedCopyWithImpl<Loaded>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Loaded &&
            (identical(other.rideDetail, rideDetail) ||
                other.rideDetail == rideDetail) &&
            (identical(other.currentLocation, currentLocation) ||
                other.currentLocation == currentLocation) &&
            const DeepCollectionEquality()
                .equals(other._routeSegments, _routeSegments) &&
            (identical(other.activeSegmentIndex, activeSegmentIndex) ||
                other.activeSegmentIndex == activeSegmentIndex) &&
            const DeepCollectionEquality()
                .equals(other._polylines, _polylines) &&
            const DeepCollectionEquality().equals(other._markers, _markers) &&
            (identical(other.vehiclePosition, vehiclePosition) ||
                other.vehiclePosition == vehiclePosition) &&
            (identical(other.totalDistance, totalDistance) ||
                other.totalDistance == totalDistance) &&
            (identical(other.estimatedDuration, estimatedDuration) ||
                other.estimatedDuration == estimatedDuration) &&
            (identical(other.isNavigationActive, isNavigationActive) ||
                other.isNavigationActive == isNavigationActive) &&
            (identical(other.vehicleSpeed, vehicleSpeed) ||
                other.vehicleSpeed == vehicleSpeed) &&
            (identical(other.distanceToNextStop, distanceToNextStop) ||
                other.distanceToNextStop == distanceToNextStop) &&
            (identical(other.currentLane, currentLane) ||
                other.currentLane == currentLane) &&
            (identical(other.isStartingTrip, isStartingTrip) ||
                other.isStartingTrip == isStartingTrip) &&
            (identical(
                    other.hasArrivedAtCurrentStop, hasArrivedAtCurrentStop) ||
                other.hasArrivedAtCurrentStop == hasArrivedAtCurrentStop) &&
            (identical(other.allStopsCompleted, allStopsCompleted) ||
                other.allStopsCompleted == allStopsCompleted));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      rideDetail,
      currentLocation,
      const DeepCollectionEquality().hash(_routeSegments),
      activeSegmentIndex,
      const DeepCollectionEquality().hash(_polylines),
      const DeepCollectionEquality().hash(_markers),
      vehiclePosition,
      totalDistance,
      estimatedDuration,
      isNavigationActive,
      vehicleSpeed,
      distanceToNextStop,
      currentLane,
      isStartingTrip,
      hasArrivedAtCurrentStop,
      allStopsCompleted);

  @override
  String toString() {
    return 'ProgressiveNavigationState.loaded(rideDetail: $rideDetail, currentLocation: $currentLocation, routeSegments: $routeSegments, activeSegmentIndex: $activeSegmentIndex, polylines: $polylines, markers: $markers, vehiclePosition: $vehiclePosition, totalDistance: $totalDistance, estimatedDuration: $estimatedDuration, isNavigationActive: $isNavigationActive, vehicleSpeed: $vehicleSpeed, distanceToNextStop: $distanceToNextStop, currentLane: $currentLane, isStartingTrip: $isStartingTrip, hasArrivedAtCurrentStop: $hasArrivedAtCurrentStop, allStopsCompleted: $allStopsCompleted)';
  }
}

/// @nodoc
abstract mixin class $LoadedCopyWith<$Res>
    implements $ProgressiveNavigationStateCopyWith<$Res> {
  factory $LoadedCopyWith(Loaded value, $Res Function(Loaded) _then) =
      _$LoadedCopyWithImpl;
  @useResult
  $Res call(
      {RideDetail rideDetail,
      Location currentLocation,
      List<RouteSegment> routeSegments,
      int activeSegmentIndex,
      Set<gmaps.Polyline> polylines,
      Set<gmaps.Marker> markers,
      gmaps.LatLng vehiclePosition,
      double totalDistance,
      int estimatedDuration,
      bool isNavigationActive,
      double vehicleSpeed,
      double distanceToNextStop,
      String currentLane,
      bool isStartingTrip,
      bool hasArrivedAtCurrentStop,
      bool allStopsCompleted});

  $RideDetailCopyWith<$Res> get rideDetail;
  $LocationCopyWith<$Res> get currentLocation;
}

/// @nodoc
class _$LoadedCopyWithImpl<$Res> implements $LoadedCopyWith<$Res> {
  _$LoadedCopyWithImpl(this._self, this._then);

  final Loaded _self;
  final $Res Function(Loaded) _then;

  /// Create a copy of ProgressiveNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? rideDetail = null,
    Object? currentLocation = null,
    Object? routeSegments = null,
    Object? activeSegmentIndex = null,
    Object? polylines = null,
    Object? markers = null,
    Object? vehiclePosition = null,
    Object? totalDistance = null,
    Object? estimatedDuration = null,
    Object? isNavigationActive = null,
    Object? vehicleSpeed = null,
    Object? distanceToNextStop = null,
    Object? currentLane = null,
    Object? isStartingTrip = null,
    Object? hasArrivedAtCurrentStop = null,
    Object? allStopsCompleted = null,
  }) {
    return _then(Loaded(
      rideDetail: null == rideDetail
          ? _self.rideDetail
          : rideDetail // ignore: cast_nullable_to_non_nullable
              as RideDetail,
      currentLocation: null == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location,
      routeSegments: null == routeSegments
          ? _self._routeSegments
          : routeSegments // ignore: cast_nullable_to_non_nullable
              as List<RouteSegment>,
      activeSegmentIndex: null == activeSegmentIndex
          ? _self.activeSegmentIndex
          : activeSegmentIndex // ignore: cast_nullable_to_non_nullable
              as int,
      polylines: null == polylines
          ? _self._polylines
          : polylines // ignore: cast_nullable_to_non_nullable
              as Set<gmaps.Polyline>,
      markers: null == markers
          ? _self._markers
          : markers // ignore: cast_nullable_to_non_nullable
              as Set<gmaps.Marker>,
      vehiclePosition: null == vehiclePosition
          ? _self.vehiclePosition
          : vehiclePosition // ignore: cast_nullable_to_non_nullable
              as gmaps.LatLng,
      totalDistance: null == totalDistance
          ? _self.totalDistance
          : totalDistance // ignore: cast_nullable_to_non_nullable
              as double,
      estimatedDuration: null == estimatedDuration
          ? _self.estimatedDuration
          : estimatedDuration // ignore: cast_nullable_to_non_nullable
              as int,
      isNavigationActive: null == isNavigationActive
          ? _self.isNavigationActive
          : isNavigationActive // ignore: cast_nullable_to_non_nullable
              as bool,
      vehicleSpeed: null == vehicleSpeed
          ? _self.vehicleSpeed
          : vehicleSpeed // ignore: cast_nullable_to_non_nullable
              as double,
      distanceToNextStop: null == distanceToNextStop
          ? _self.distanceToNextStop
          : distanceToNextStop // ignore: cast_nullable_to_non_nullable
              as double,
      currentLane: null == currentLane
          ? _self.currentLane
          : currentLane // ignore: cast_nullable_to_non_nullable
              as String,
      isStartingTrip: null == isStartingTrip
          ? _self.isStartingTrip
          : isStartingTrip // ignore: cast_nullable_to_non_nullable
              as bool,
      hasArrivedAtCurrentStop: null == hasArrivedAtCurrentStop
          ? _self.hasArrivedAtCurrentStop
          : hasArrivedAtCurrentStop // ignore: cast_nullable_to_non_nullable
              as bool,
      allStopsCompleted: null == allStopsCompleted
          ? _self.allStopsCompleted
          : allStopsCompleted // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }

  /// Create a copy of ProgressiveNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RideDetailCopyWith<$Res> get rideDetail {
    return $RideDetailCopyWith<$Res>(_self.rideDetail, (value) {
      return _then(_self.copyWith(rideDetail: value));
    });
  }

  /// Create a copy of ProgressiveNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get currentLocation {
    return $LocationCopyWith<$Res>(_self.currentLocation, (value) {
      return _then(_self.copyWith(currentLocation: value));
    });
  }
}

/// @nodoc

class Error implements ProgressiveNavigationState {
  const Error(this.message);

  final String message;

  /// Create a copy of ProgressiveNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $ErrorCopyWith<Error> get copyWith =>
      _$ErrorCopyWithImpl<Error>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Error &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() {
    return 'ProgressiveNavigationState.error(message: $message)';
  }
}

/// @nodoc
abstract mixin class $ErrorCopyWith<$Res>
    implements $ProgressiveNavigationStateCopyWith<$Res> {
  factory $ErrorCopyWith(Error value, $Res Function(Error) _then) =
      _$ErrorCopyWithImpl;
  @useResult
  $Res call({String message});
}

/// @nodoc
class _$ErrorCopyWithImpl<$Res> implements $ErrorCopyWith<$Res> {
  _$ErrorCopyWithImpl(this._self, this._then);

  final Error _self;
  final $Res Function(Error) _then;

  /// Create a copy of ProgressiveNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? message = null,
  }) {
    return _then(Error(
      null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
