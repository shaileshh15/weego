// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tracking_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TrackingEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is TrackingEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TrackingEvent()';
  }
}

/// @nodoc
class $TrackingEventCopyWith<$Res> {
  $TrackingEventCopyWith(TrackingEvent _, $Res Function(TrackingEvent) __);
}

/// @nodoc

class _StartTracking implements TrackingEvent {
  const _StartTracking(this.tripId);

  final int tripId;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$StartTrackingCopyWith<_StartTracking> get copyWith =>
      __$StartTrackingCopyWithImpl<_StartTracking>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _StartTracking &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId);

  @override
  String toString() {
    return 'TrackingEvent.startTracking(tripId: $tripId)';
  }
}

/// @nodoc
abstract mixin class _$StartTrackingCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$StartTrackingCopyWith(
          _StartTracking value, $Res Function(_StartTracking) _then) =
      __$StartTrackingCopyWithImpl;
  @useResult
  $Res call({int tripId});
}

/// @nodoc
class __$StartTrackingCopyWithImpl<$Res>
    implements _$StartTrackingCopyWith<$Res> {
  __$StartTrackingCopyWithImpl(this._self, this._then);

  final _StartTracking _self;
  final $Res Function(_StartTracking) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tripId = null,
  }) {
    return _then(_StartTracking(
      null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _StopTracking implements TrackingEvent {
  const _StopTracking(this.tripId);

  final int tripId;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$StopTrackingCopyWith<_StopTracking> get copyWith =>
      __$StopTrackingCopyWithImpl<_StopTracking>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _StopTracking &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId);

  @override
  String toString() {
    return 'TrackingEvent.stopTracking(tripId: $tripId)';
  }
}

/// @nodoc
abstract mixin class _$StopTrackingCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$StopTrackingCopyWith(
          _StopTracking value, $Res Function(_StopTracking) _then) =
      __$StopTrackingCopyWithImpl;
  @useResult
  $Res call({int tripId});
}

/// @nodoc
class __$StopTrackingCopyWithImpl<$Res>
    implements _$StopTrackingCopyWith<$Res> {
  __$StopTrackingCopyWithImpl(this._self, this._then);

  final _StopTracking _self;
  final $Res Function(_StopTracking) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tripId = null,
  }) {
    return _then(_StopTracking(
      null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _FetchTripDetails implements TrackingEvent {
  const _FetchTripDetails(this.tripId, this.studentId);

  final int tripId;
  final int studentId;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FetchTripDetailsCopyWith<_FetchTripDetails> get copyWith =>
      __$FetchTripDetailsCopyWithImpl<_FetchTripDetails>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FetchTripDetails &&
            (identical(other.tripId, tripId) || other.tripId == tripId) &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId, studentId);

  @override
  String toString() {
    return 'TrackingEvent.fetchTripDetails(tripId: $tripId, studentId: $studentId)';
  }
}

/// @nodoc
abstract mixin class _$FetchTripDetailsCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$FetchTripDetailsCopyWith(
          _FetchTripDetails value, $Res Function(_FetchTripDetails) _then) =
      __$FetchTripDetailsCopyWithImpl;
  @useResult
  $Res call({int tripId, int studentId});
}

/// @nodoc
class __$FetchTripDetailsCopyWithImpl<$Res>
    implements _$FetchTripDetailsCopyWith<$Res> {
  __$FetchTripDetailsCopyWithImpl(this._self, this._then);

  final _FetchTripDetails _self;
  final $Res Function(_FetchTripDetails) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tripId = null,
    Object? studentId = null,
  }) {
    return _then(_FetchTripDetails(
      null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
      null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _LocationUpdated implements TrackingEvent {
  const _LocationUpdated(this.location);

  final Location location;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LocationUpdatedCopyWith<_LocationUpdated> get copyWith =>
      __$LocationUpdatedCopyWithImpl<_LocationUpdated>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LocationUpdated &&
            (identical(other.location, location) ||
                other.location == location));
  }

  @override
  int get hashCode => Object.hash(runtimeType, location);

  @override
  String toString() {
    return 'TrackingEvent.locationUpdated(location: $location)';
  }
}

/// @nodoc
abstract mixin class _$LocationUpdatedCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$LocationUpdatedCopyWith(
          _LocationUpdated value, $Res Function(_LocationUpdated) _then) =
      __$LocationUpdatedCopyWithImpl;
  @useResult
  $Res call({Location location});

  $LocationCopyWith<$Res> get location;
}

/// @nodoc
class __$LocationUpdatedCopyWithImpl<$Res>
    implements _$LocationUpdatedCopyWith<$Res> {
  __$LocationUpdatedCopyWithImpl(this._self, this._then);

  final _LocationUpdated _self;
  final $Res Function(_LocationUpdated) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? location = null,
  }) {
    return _then(_LocationUpdated(
      null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as Location,
    ));
  }

  /// Create a copy of TrackingEvent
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

class _ProgressUpdated implements TrackingEvent {
  const _ProgressUpdated(this.progress);

  final double progress;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ProgressUpdatedCopyWith<_ProgressUpdated> get copyWith =>
      __$ProgressUpdatedCopyWithImpl<_ProgressUpdated>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ProgressUpdated &&
            (identical(other.progress, progress) ||
                other.progress == progress));
  }

  @override
  int get hashCode => Object.hash(runtimeType, progress);

  @override
  String toString() {
    return 'TrackingEvent.progressUpdated(progress: $progress)';
  }
}

/// @nodoc
abstract mixin class _$ProgressUpdatedCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$ProgressUpdatedCopyWith(
          _ProgressUpdated value, $Res Function(_ProgressUpdated) _then) =
      __$ProgressUpdatedCopyWithImpl;
  @useResult
  $Res call({double progress});
}

/// @nodoc
class __$ProgressUpdatedCopyWithImpl<$Res>
    implements _$ProgressUpdatedCopyWith<$Res> {
  __$ProgressUpdatedCopyWithImpl(this._self, this._then);

  final _ProgressUpdated _self;
  final $Res Function(_ProgressUpdated) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? progress = null,
  }) {
    return _then(_ProgressUpdated(
      null == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _PlannedRouteLoaded implements TrackingEvent {
  const _PlannedRouteLoaded(final List<Location> route, this.tripId)
      : _route = route;

  final List<Location> _route;
  List<Location> get route {
    if (_route is EqualUnmodifiableListView) return _route;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_route);
  }

  final int tripId;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$PlannedRouteLoadedCopyWith<_PlannedRouteLoaded> get copyWith =>
      __$PlannedRouteLoadedCopyWithImpl<_PlannedRouteLoaded>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _PlannedRouteLoaded &&
            const DeepCollectionEquality().equals(other._route, _route) &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_route), tripId);

  @override
  String toString() {
    return 'TrackingEvent.plannedRouteLoaded(route: $route, tripId: $tripId)';
  }
}

/// @nodoc
abstract mixin class _$PlannedRouteLoadedCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$PlannedRouteLoadedCopyWith(
          _PlannedRouteLoaded value, $Res Function(_PlannedRouteLoaded) _then) =
      __$PlannedRouteLoadedCopyWithImpl;
  @useResult
  $Res call({List<Location> route, int tripId});
}

/// @nodoc
class __$PlannedRouteLoadedCopyWithImpl<$Res>
    implements _$PlannedRouteLoadedCopyWith<$Res> {
  __$PlannedRouteLoadedCopyWithImpl(this._self, this._then);

  final _PlannedRouteLoaded _self;
  final $Res Function(_PlannedRouteLoaded) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? route = null,
    Object? tripId = null,
  }) {
    return _then(_PlannedRouteLoaded(
      null == route
          ? _self._route
          : route // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _ErrorOccurred implements TrackingEvent {
  const _ErrorOccurred(this.message);

  final String message;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ErrorOccurredCopyWith<_ErrorOccurred> get copyWith =>
      __$ErrorOccurredCopyWithImpl<_ErrorOccurred>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ErrorOccurred &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() {
    return 'TrackingEvent.errorOccurred(message: $message)';
  }
}

/// @nodoc
abstract mixin class _$ErrorOccurredCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$ErrorOccurredCopyWith(
          _ErrorOccurred value, $Res Function(_ErrorOccurred) _then) =
      __$ErrorOccurredCopyWithImpl;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$ErrorOccurredCopyWithImpl<$Res>
    implements _$ErrorOccurredCopyWith<$Res> {
  __$ErrorOccurredCopyWithImpl(this._self, this._then);

  final _ErrorOccurred _self;
  final $Res Function(_ErrorOccurred) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? message = null,
  }) {
    return _then(_ErrorOccurred(
      null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _MapControllerCreated implements TrackingEvent {
  const _MapControllerCreated(this.controller, this.tripId, this.studentId);

  final GoogleMapController controller;
  final int tripId;
  final int studentId;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$MapControllerCreatedCopyWith<_MapControllerCreated> get copyWith =>
      __$MapControllerCreatedCopyWithImpl<_MapControllerCreated>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _MapControllerCreated &&
            (identical(other.controller, controller) ||
                other.controller == controller) &&
            (identical(other.tripId, tripId) || other.tripId == tripId) &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, controller, tripId, studentId);

  @override
  String toString() {
    return 'TrackingEvent.mapControllerCreated(controller: $controller, tripId: $tripId, studentId: $studentId)';
  }
}

/// @nodoc
abstract mixin class _$MapControllerCreatedCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$MapControllerCreatedCopyWith(_MapControllerCreated value,
          $Res Function(_MapControllerCreated) _then) =
      __$MapControllerCreatedCopyWithImpl;
  @useResult
  $Res call({GoogleMapController controller, int tripId, int studentId});
}

/// @nodoc
class __$MapControllerCreatedCopyWithImpl<$Res>
    implements _$MapControllerCreatedCopyWith<$Res> {
  __$MapControllerCreatedCopyWithImpl(this._self, this._then);

  final _MapControllerCreated _self;
  final $Res Function(_MapControllerCreated) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? controller = null,
    Object? tripId = null,
    Object? studentId = null,
  }) {
    return _then(_MapControllerCreated(
      null == controller
          ? _self.controller
          : controller // ignore: cast_nullable_to_non_nullable
              as GoogleMapController,
      null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
      null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _SocketStatusChanged implements TrackingEvent {
  const _SocketStatusChanged(this.status);

  final WebSocketStatus status;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SocketStatusChangedCopyWith<_SocketStatusChanged> get copyWith =>
      __$SocketStatusChangedCopyWithImpl<_SocketStatusChanged>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SocketStatusChanged &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, status);

  @override
  String toString() {
    return 'TrackingEvent.socketStatusChanged(status: $status)';
  }
}

/// @nodoc
abstract mixin class _$SocketStatusChangedCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$SocketStatusChangedCopyWith(_SocketStatusChanged value,
          $Res Function(_SocketStatusChanged) _then) =
      __$SocketStatusChangedCopyWithImpl;
  @useResult
  $Res call({WebSocketStatus status});
}

/// @nodoc
class __$SocketStatusChangedCopyWithImpl<$Res>
    implements _$SocketStatusChangedCopyWith<$Res> {
  __$SocketStatusChangedCopyWithImpl(this._self, this._then);

  final _SocketStatusChanged _self;
  final $Res Function(_SocketStatusChanged) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? status = null,
  }) {
    return _then(_SocketStatusChanged(
      null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as WebSocketStatus,
    ));
  }
}

/// @nodoc
mixin _$TrackingState {
  bool get isLoading;
  List<Location> get locationHistory;
  Location? get currentLocation;
  Set<Marker> get markers;
  Set<Polyline> get polylines;
  double get progress;
  String? get error;
  List<Location> get plannedRoute;
  GoogleMapController? get mapController;
  WebSocketStatus get socketStatus;
  Child? get child;
  RideDetail? get ride;

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TrackingStateCopyWith<TrackingState> get copyWith =>
      _$TrackingStateCopyWithImpl<TrackingState>(
          this as TrackingState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TrackingState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            const DeepCollectionEquality()
                .equals(other.locationHistory, locationHistory) &&
            (identical(other.currentLocation, currentLocation) ||
                other.currentLocation == currentLocation) &&
            const DeepCollectionEquality().equals(other.markers, markers) &&
            const DeepCollectionEquality().equals(other.polylines, polylines) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.error, error) || other.error == error) &&
            const DeepCollectionEquality()
                .equals(other.plannedRoute, plannedRoute) &&
            (identical(other.mapController, mapController) ||
                other.mapController == mapController) &&
            (identical(other.socketStatus, socketStatus) ||
                other.socketStatus == socketStatus) &&
            (identical(other.child, child) || other.child == child) &&
            (identical(other.ride, ride) || other.ride == ride));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      const DeepCollectionEquality().hash(locationHistory),
      currentLocation,
      const DeepCollectionEquality().hash(markers),
      const DeepCollectionEquality().hash(polylines),
      progress,
      error,
      const DeepCollectionEquality().hash(plannedRoute),
      mapController,
      socketStatus,
      child,
      ride);

  @override
  String toString() {
    return 'TrackingState(isLoading: $isLoading, locationHistory: $locationHistory, currentLocation: $currentLocation, markers: $markers, polylines: $polylines, progress: $progress, error: $error, plannedRoute: $plannedRoute, mapController: $mapController, socketStatus: $socketStatus, child: $child, ride: $ride)';
  }
}

/// @nodoc
abstract mixin class $TrackingStateCopyWith<$Res> {
  factory $TrackingStateCopyWith(
          TrackingState value, $Res Function(TrackingState) _then) =
      _$TrackingStateCopyWithImpl;
  @useResult
  $Res call(
      {bool isLoading,
      List<Location> locationHistory,
      Location? currentLocation,
      Set<Marker> markers,
      Set<Polyline> polylines,
      double progress,
      String? error,
      List<Location> plannedRoute,
      GoogleMapController? mapController,
      WebSocketStatus socketStatus,
      Child? child,
      RideDetail? ride});

  $LocationCopyWith<$Res>? get currentLocation;
  $ChildCopyWith<$Res>? get child;
  $RideDetailCopyWith<$Res>? get ride;
}

/// @nodoc
class _$TrackingStateCopyWithImpl<$Res>
    implements $TrackingStateCopyWith<$Res> {
  _$TrackingStateCopyWithImpl(this._self, this._then);

  final TrackingState _self;
  final $Res Function(TrackingState) _then;

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? locationHistory = null,
    Object? currentLocation = freezed,
    Object? markers = null,
    Object? polylines = null,
    Object? progress = null,
    Object? error = freezed,
    Object? plannedRoute = null,
    Object? mapController = freezed,
    Object? socketStatus = null,
    Object? child = freezed,
    Object? ride = freezed,
  }) {
    return _then(_self.copyWith(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      locationHistory: null == locationHistory
          ? _self.locationHistory
          : locationHistory // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      currentLocation: freezed == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location?,
      markers: null == markers
          ? _self.markers
          : markers // ignore: cast_nullable_to_non_nullable
              as Set<Marker>,
      polylines: null == polylines
          ? _self.polylines
          : polylines // ignore: cast_nullable_to_non_nullable
              as Set<Polyline>,
      progress: null == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      plannedRoute: null == plannedRoute
          ? _self.plannedRoute
          : plannedRoute // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      mapController: freezed == mapController
          ? _self.mapController
          : mapController // ignore: cast_nullable_to_non_nullable
              as GoogleMapController?,
      socketStatus: null == socketStatus
          ? _self.socketStatus
          : socketStatus // ignore: cast_nullable_to_non_nullable
              as WebSocketStatus,
      child: freezed == child
          ? _self.child
          : child // ignore: cast_nullable_to_non_nullable
              as Child?,
      ride: freezed == ride
          ? _self.ride
          : ride // ignore: cast_nullable_to_non_nullable
              as RideDetail?,
    ));
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res>? get currentLocation {
    if (_self.currentLocation == null) {
      return null;
    }

    return $LocationCopyWith<$Res>(_self.currentLocation!, (value) {
      return _then(_self.copyWith(currentLocation: value));
    });
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ChildCopyWith<$Res>? get child {
    if (_self.child == null) {
      return null;
    }

    return $ChildCopyWith<$Res>(_self.child!, (value) {
      return _then(_self.copyWith(child: value));
    });
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RideDetailCopyWith<$Res>? get ride {
    if (_self.ride == null) {
      return null;
    }

    return $RideDetailCopyWith<$Res>(_self.ride!, (value) {
      return _then(_self.copyWith(ride: value));
    });
  }
}

/// @nodoc

class _TrackingState implements TrackingState {
  const _TrackingState(
      {this.isLoading = false,
      final List<Location> locationHistory = const [],
      this.currentLocation,
      final Set<Marker> markers = const {},
      final Set<Polyline> polylines = const {},
      this.progress = 0.0,
      this.error = null,
      final List<Location> plannedRoute = const [],
      this.mapController,
      this.socketStatus = WebSocketStatus.disconnected,
      this.child,
      this.ride})
      : _locationHistory = locationHistory,
        _markers = markers,
        _polylines = polylines,
        _plannedRoute = plannedRoute;

  @override
  @JsonKey()
  final bool isLoading;
  final List<Location> _locationHistory;
  @override
  @JsonKey()
  List<Location> get locationHistory {
    if (_locationHistory is EqualUnmodifiableListView) return _locationHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_locationHistory);
  }

  @override
  final Location? currentLocation;
  final Set<Marker> _markers;
  @override
  @JsonKey()
  Set<Marker> get markers {
    if (_markers is EqualUnmodifiableSetView) return _markers;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(_markers);
  }

  final Set<Polyline> _polylines;
  @override
  @JsonKey()
  Set<Polyline> get polylines {
    if (_polylines is EqualUnmodifiableSetView) return _polylines;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableSetView(_polylines);
  }

  @override
  @JsonKey()
  final double progress;
  @override
  @JsonKey()
  final String? error;
  final List<Location> _plannedRoute;
  @override
  @JsonKey()
  List<Location> get plannedRoute {
    if (_plannedRoute is EqualUnmodifiableListView) return _plannedRoute;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_plannedRoute);
  }

  @override
  final GoogleMapController? mapController;
  @override
  @JsonKey()
  final WebSocketStatus socketStatus;
  @override
  final Child? child;
  @override
  final RideDetail? ride;

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$TrackingStateCopyWith<_TrackingState> get copyWith =>
      __$TrackingStateCopyWithImpl<_TrackingState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _TrackingState &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            const DeepCollectionEquality()
                .equals(other._locationHistory, _locationHistory) &&
            (identical(other.currentLocation, currentLocation) ||
                other.currentLocation == currentLocation) &&
            const DeepCollectionEquality().equals(other._markers, _markers) &&
            const DeepCollectionEquality()
                .equals(other._polylines, _polylines) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.error, error) || other.error == error) &&
            const DeepCollectionEquality()
                .equals(other._plannedRoute, _plannedRoute) &&
            (identical(other.mapController, mapController) ||
                other.mapController == mapController) &&
            (identical(other.socketStatus, socketStatus) ||
                other.socketStatus == socketStatus) &&
            (identical(other.child, child) || other.child == child) &&
            (identical(other.ride, ride) || other.ride == ride));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      const DeepCollectionEquality().hash(_locationHistory),
      currentLocation,
      const DeepCollectionEquality().hash(_markers),
      const DeepCollectionEquality().hash(_polylines),
      progress,
      error,
      const DeepCollectionEquality().hash(_plannedRoute),
      mapController,
      socketStatus,
      child,
      ride);

  @override
  String toString() {
    return 'TrackingState(isLoading: $isLoading, locationHistory: $locationHistory, currentLocation: $currentLocation, markers: $markers, polylines: $polylines, progress: $progress, error: $error, plannedRoute: $plannedRoute, mapController: $mapController, socketStatus: $socketStatus, child: $child, ride: $ride)';
  }
}

/// @nodoc
abstract mixin class _$TrackingStateCopyWith<$Res>
    implements $TrackingStateCopyWith<$Res> {
  factory _$TrackingStateCopyWith(
          _TrackingState value, $Res Function(_TrackingState) _then) =
      __$TrackingStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      List<Location> locationHistory,
      Location? currentLocation,
      Set<Marker> markers,
      Set<Polyline> polylines,
      double progress,
      String? error,
      List<Location> plannedRoute,
      GoogleMapController? mapController,
      WebSocketStatus socketStatus,
      Child? child,
      RideDetail? ride});

  @override
  $LocationCopyWith<$Res>? get currentLocation;
  @override
  $ChildCopyWith<$Res>? get child;
  @override
  $RideDetailCopyWith<$Res>? get ride;
}

/// @nodoc
class __$TrackingStateCopyWithImpl<$Res>
    implements _$TrackingStateCopyWith<$Res> {
  __$TrackingStateCopyWithImpl(this._self, this._then);

  final _TrackingState _self;
  final $Res Function(_TrackingState) _then;

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoading = null,
    Object? locationHistory = null,
    Object? currentLocation = freezed,
    Object? markers = null,
    Object? polylines = null,
    Object? progress = null,
    Object? error = freezed,
    Object? plannedRoute = null,
    Object? mapController = freezed,
    Object? socketStatus = null,
    Object? child = freezed,
    Object? ride = freezed,
  }) {
    return _then(_TrackingState(
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      locationHistory: null == locationHistory
          ? _self._locationHistory
          : locationHistory // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      currentLocation: freezed == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location?,
      markers: null == markers
          ? _self._markers
          : markers // ignore: cast_nullable_to_non_nullable
              as Set<Marker>,
      polylines: null == polylines
          ? _self._polylines
          : polylines // ignore: cast_nullable_to_non_nullable
              as Set<Polyline>,
      progress: null == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      plannedRoute: null == plannedRoute
          ? _self._plannedRoute
          : plannedRoute // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      mapController: freezed == mapController
          ? _self.mapController
          : mapController // ignore: cast_nullable_to_non_nullable
              as GoogleMapController?,
      socketStatus: null == socketStatus
          ? _self.socketStatus
          : socketStatus // ignore: cast_nullable_to_non_nullable
              as WebSocketStatus,
      child: freezed == child
          ? _self.child
          : child // ignore: cast_nullable_to_non_nullable
              as Child?,
      ride: freezed == ride
          ? _self.ride
          : ride // ignore: cast_nullable_to_non_nullable
              as RideDetail?,
    ));
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res>? get currentLocation {
    if (_self.currentLocation == null) {
      return null;
    }

    return $LocationCopyWith<$Res>(_self.currentLocation!, (value) {
      return _then(_self.copyWith(currentLocation: value));
    });
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ChildCopyWith<$Res>? get child {
    if (_self.child == null) {
      return null;
    }

    return $ChildCopyWith<$Res>(_self.child!, (value) {
      return _then(_self.copyWith(child: value));
    });
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RideDetailCopyWith<$Res>? get ride {
    if (_self.ride == null) {
      return null;
    }

    return $RideDetailCopyWith<$Res>(_self.ride!, (value) {
      return _then(_self.copyWith(ride: value));
    });
  }
}

// dart format on
