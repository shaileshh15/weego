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

class _Initial implements TrackingEvent {
  const _Initial(this.tripeId);

  final int tripeId;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InitialCopyWith<_Initial> get copyWith =>
      __$InitialCopyWithImpl<_Initial>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Initial &&
            (identical(other.tripeId, tripeId) || other.tripeId == tripeId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripeId);

  @override
  String toString() {
    return 'TrackingEvent.initial(tripeId: $tripeId)';
  }
}

/// @nodoc
abstract mixin class _$InitialCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$InitialCopyWith(_Initial value, $Res Function(_Initial) _then) =
      __$InitialCopyWithImpl;
  @useResult
  $Res call({int tripeId});
}

/// @nodoc
class __$InitialCopyWithImpl<$Res> implements _$InitialCopyWith<$Res> {
  __$InitialCopyWithImpl(this._self, this._then);

  final _Initial _self;
  final $Res Function(_Initial) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tripeId = null,
  }) {
    return _then(_Initial(
      null == tripeId
          ? _self.tripeId
          : tripeId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _StartTracking implements TrackingEvent {
  const _StartTracking(this.tripeId, this.tripStatus);

  final int tripeId;
  final String tripStatus;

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
            (identical(other.tripeId, tripeId) || other.tripeId == tripeId) &&
            (identical(other.tripStatus, tripStatus) ||
                other.tripStatus == tripStatus));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripeId, tripStatus);

  @override
  String toString() {
    return 'TrackingEvent.startTracking(tripeId: $tripeId, tripStatus: $tripStatus)';
  }
}

/// @nodoc
abstract mixin class _$StartTrackingCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$StartTrackingCopyWith(
          _StartTracking value, $Res Function(_StartTracking) _then) =
      __$StartTrackingCopyWithImpl;
  @useResult
  $Res call({int tripeId, String tripStatus});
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
    Object? tripeId = null,
    Object? tripStatus = null,
  }) {
    return _then(_StartTracking(
      null == tripeId
          ? _self.tripeId
          : tripeId // ignore: cast_nullable_to_non_nullable
              as int,
      null == tripStatus
          ? _self.tripStatus
          : tripStatus // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _StopTracking implements TrackingEvent {
  const _StopTracking(this.tripeId, this.shouldEndTrip);

  final int tripeId;
  final bool shouldEndTrip;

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
            (identical(other.tripeId, tripeId) || other.tripeId == tripeId) &&
            (identical(other.shouldEndTrip, shouldEndTrip) ||
                other.shouldEndTrip == shouldEndTrip));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripeId, shouldEndTrip);

  @override
  String toString() {
    return 'TrackingEvent.stopTracking(tripeId: $tripeId, shouldEndTrip: $shouldEndTrip)';
  }
}

/// @nodoc
abstract mixin class _$StopTrackingCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$StopTrackingCopyWith(
          _StopTracking value, $Res Function(_StopTracking) _then) =
      __$StopTrackingCopyWithImpl;
  @useResult
  $Res call({int tripeId, bool shouldEndTrip});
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
    Object? tripeId = null,
    Object? shouldEndTrip = null,
  }) {
    return _then(_StopTracking(
      null == tripeId
          ? _self.tripeId
          : tripeId // ignore: cast_nullable_to_non_nullable
              as int,
      null == shouldEndTrip
          ? _self.shouldEndTrip
          : shouldEndTrip // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _FetchTripDetail implements TrackingEvent {
  const _FetchTripDetail(this.tripId);

  final int tripId;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FetchTripDetailCopyWith<_FetchTripDetail> get copyWith =>
      __$FetchTripDetailCopyWithImpl<_FetchTripDetail>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FetchTripDetail &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId);

  @override
  String toString() {
    return 'TrackingEvent.fetchTripDetail(tripId: $tripId)';
  }
}

/// @nodoc
abstract mixin class _$FetchTripDetailCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$FetchTripDetailCopyWith(
          _FetchTripDetail value, $Res Function(_FetchTripDetail) _then) =
      __$FetchTripDetailCopyWithImpl;
  @useResult
  $Res call({int tripId});
}

/// @nodoc
class __$FetchTripDetailCopyWithImpl<$Res>
    implements _$FetchTripDetailCopyWith<$Res> {
  __$FetchTripDetailCopyWithImpl(this._self, this._then);

  final _FetchTripDetail _self;
  final $Res Function(_FetchTripDetail) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tripId = null,
  }) {
    return _then(_FetchTripDetail(
      null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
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
  const _PlannedRouteLoaded(final List<Location> route) : _route = route;

  final List<Location> _route;
  List<Location> get route {
    if (_route is EqualUnmodifiableListView) return _route;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_route);
  }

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
            const DeepCollectionEquality().equals(other._route, _route));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, const DeepCollectionEquality().hash(_route));

  @override
  String toString() {
    return 'TrackingEvent.plannedRouteLoaded(route: $route)';
  }
}

/// @nodoc
abstract mixin class _$PlannedRouteLoadedCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$PlannedRouteLoadedCopyWith(
          _PlannedRouteLoaded value, $Res Function(_PlannedRouteLoaded) _then) =
      __$PlannedRouteLoadedCopyWithImpl;
  @useResult
  $Res call({List<Location> route});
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
  }) {
    return _then(_PlannedRouteLoaded(
      null == route
          ? _self._route
          : route // ignore: cast_nullable_to_non_nullable
              as List<Location>,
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
  const _MapControllerCreated(this.controller, this.tripId);

  final GoogleMapController controller;
  final int tripId;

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
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, controller, tripId);

  @override
  String toString() {
    return 'TrackingEvent.mapControllerCreated(controller: $controller, tripId: $tripId)';
  }
}

/// @nodoc
abstract mixin class _$MapControllerCreatedCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$MapControllerCreatedCopyWith(_MapControllerCreated value,
          $Res Function(_MapControllerCreated) _then) =
      __$MapControllerCreatedCopyWithImpl;
  @useResult
  $Res call({GoogleMapController controller, int tripId});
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
    ));
  }
}

/// @nodoc

class _ToggleDirectionMode implements TrackingEvent {
  const _ToggleDirectionMode();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ToggleDirectionMode);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TrackingEvent.toggleDirectionMode()';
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

class _RecalculateRoute implements TrackingEvent {
  const _RecalculateRoute(this.currentPosition);

  final LatLng currentPosition;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RecalculateRouteCopyWith<_RecalculateRoute> get copyWith =>
      __$RecalculateRouteCopyWithImpl<_RecalculateRoute>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _RecalculateRoute &&
            (identical(other.currentPosition, currentPosition) ||
                other.currentPosition == currentPosition));
  }

  @override
  int get hashCode => Object.hash(runtimeType, currentPosition);

  @override
  String toString() {
    return 'TrackingEvent.recalculateRoute(currentPosition: $currentPosition)';
  }
}

/// @nodoc
abstract mixin class _$RecalculateRouteCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$RecalculateRouteCopyWith(
          _RecalculateRoute value, $Res Function(_RecalculateRoute) _then) =
      __$RecalculateRouteCopyWithImpl;
  @useResult
  $Res call({LatLng currentPosition});
}

/// @nodoc
class __$RecalculateRouteCopyWithImpl<$Res>
    implements _$RecalculateRouteCopyWith<$Res> {
  __$RecalculateRouteCopyWithImpl(this._self, this._then);

  final _RecalculateRoute _self;
  final $Res Function(_RecalculateRoute) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? currentPosition = null,
  }) {
    return _then(_RecalculateRoute(
      null == currentPosition
          ? _self.currentPosition
          : currentPosition // ignore: cast_nullable_to_non_nullable
              as LatLng,
    ));
  }
}

/// @nodoc

class _ArrivedAtStop implements TrackingEvent {
  const _ArrivedAtStop(this.stop);

  final Stop stop;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ArrivedAtStopCopyWith<_ArrivedAtStop> get copyWith =>
      __$ArrivedAtStopCopyWithImpl<_ArrivedAtStop>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ArrivedAtStop &&
            (identical(other.stop, stop) || other.stop == stop));
  }

  @override
  int get hashCode => Object.hash(runtimeType, stop);

  @override
  String toString() {
    return 'TrackingEvent.arrivedAtStop(stop: $stop)';
  }
}

/// @nodoc
abstract mixin class _$ArrivedAtStopCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$ArrivedAtStopCopyWith(
          _ArrivedAtStop value, $Res Function(_ArrivedAtStop) _then) =
      __$ArrivedAtStopCopyWithImpl;
  @useResult
  $Res call({Stop stop});

  $StopCopyWith<$Res> get stop;
}

/// @nodoc
class __$ArrivedAtStopCopyWithImpl<$Res>
    implements _$ArrivedAtStopCopyWith<$Res> {
  __$ArrivedAtStopCopyWithImpl(this._self, this._then);

  final _ArrivedAtStop _self;
  final $Res Function(_ArrivedAtStop) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? stop = null,
  }) {
    return _then(_ArrivedAtStop(
      null == stop
          ? _self.stop
          : stop // ignore: cast_nullable_to_non_nullable
              as Stop,
    ));
  }

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StopCopyWith<$Res> get stop {
    return $StopCopyWith<$Res>(_self.stop, (value) {
      return _then(_self.copyWith(stop: value));
    });
  }
}

/// @nodoc

class _ToggleStudentPickup implements TrackingEvent {
  const _ToggleStudentPickup(this.student);

  final RideStudent student;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ToggleStudentPickupCopyWith<_ToggleStudentPickup> get copyWith =>
      __$ToggleStudentPickupCopyWithImpl<_ToggleStudentPickup>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ToggleStudentPickup &&
            (identical(other.student, student) || other.student == student));
  }

  @override
  int get hashCode => Object.hash(runtimeType, student);

  @override
  String toString() {
    return 'TrackingEvent.toggleStudentPickup(student: $student)';
  }
}

/// @nodoc
abstract mixin class _$ToggleStudentPickupCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$ToggleStudentPickupCopyWith(_ToggleStudentPickup value,
          $Res Function(_ToggleStudentPickup) _then) =
      __$ToggleStudentPickupCopyWithImpl;
  @useResult
  $Res call({RideStudent student});

  $RideStudentCopyWith<$Res> get student;
}

/// @nodoc
class __$ToggleStudentPickupCopyWithImpl<$Res>
    implements _$ToggleStudentPickupCopyWith<$Res> {
  __$ToggleStudentPickupCopyWithImpl(this._self, this._then);

  final _ToggleStudentPickup _self;
  final $Res Function(_ToggleStudentPickup) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? student = null,
  }) {
    return _then(_ToggleStudentPickup(
      null == student
          ? _self.student
          : student // ignore: cast_nullable_to_non_nullable
              as RideStudent,
    ));
  }

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RideStudentCopyWith<$Res> get student {
    return $RideStudentCopyWith<$Res>(_self.student, (value) {
      return _then(_self.copyWith(student: value));
    });
  }
}

/// @nodoc

class _ToggleStopDetails implements TrackingEvent {
  const _ToggleStopDetails();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ToggleStopDetails);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TrackingEvent.toggleStopDetails()';
  }
}

/// @nodoc

class _CompleteStop implements TrackingEvent {
  const _CompleteStop(this.stop);

  final Stop stop;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CompleteStopCopyWith<_CompleteStop> get copyWith =>
      __$CompleteStopCopyWithImpl<_CompleteStop>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CompleteStop &&
            (identical(other.stop, stop) || other.stop == stop));
  }

  @override
  int get hashCode => Object.hash(runtimeType, stop);

  @override
  String toString() {
    return 'TrackingEvent.completeStop(stop: $stop)';
  }
}

/// @nodoc
abstract mixin class _$CompleteStopCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$CompleteStopCopyWith(
          _CompleteStop value, $Res Function(_CompleteStop) _then) =
      __$CompleteStopCopyWithImpl;
  @useResult
  $Res call({Stop stop});

  $StopCopyWith<$Res> get stop;
}

/// @nodoc
class __$CompleteStopCopyWithImpl<$Res>
    implements _$CompleteStopCopyWith<$Res> {
  __$CompleteStopCopyWithImpl(this._self, this._then);

  final _CompleteStop _self;
  final $Res Function(_CompleteStop) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? stop = null,
  }) {
    return _then(_CompleteStop(
      null == stop
          ? _self.stop
          : stop // ignore: cast_nullable_to_non_nullable
              as Stop,
    ));
  }

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StopCopyWith<$Res> get stop {
    return $StopCopyWith<$Res>(_self.stop, (value) {
      return _then(_self.copyWith(stop: value));
    });
  }
}

/// @nodoc

class _ToggleNavigationPanel implements TrackingEvent {
  const _ToggleNavigationPanel();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ToggleNavigationPanel);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TrackingEvent.toggleNavigationPanel()';
  }
}

/// @nodoc

class _UpdateNavigationInstruction implements TrackingEvent {
  const _UpdateNavigationInstruction(
      this.instruction, this.distance, this.roadName);

  final String instruction;
  final double? distance;
  final String? roadName;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdateNavigationInstructionCopyWith<_UpdateNavigationInstruction>
      get copyWith => __$UpdateNavigationInstructionCopyWithImpl<
          _UpdateNavigationInstruction>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdateNavigationInstruction &&
            (identical(other.instruction, instruction) ||
                other.instruction == instruction) &&
            (identical(other.distance, distance) ||
                other.distance == distance) &&
            (identical(other.roadName, roadName) ||
                other.roadName == roadName));
  }

  @override
  int get hashCode => Object.hash(runtimeType, instruction, distance, roadName);

  @override
  String toString() {
    return 'TrackingEvent.updateNavigationInstruction(instruction: $instruction, distance: $distance, roadName: $roadName)';
  }
}

/// @nodoc
abstract mixin class _$UpdateNavigationInstructionCopyWith<$Res>
    implements $TrackingEventCopyWith<$Res> {
  factory _$UpdateNavigationInstructionCopyWith(
          _UpdateNavigationInstruction value,
          $Res Function(_UpdateNavigationInstruction) _then) =
      __$UpdateNavigationInstructionCopyWithImpl;
  @useResult
  $Res call({String instruction, double? distance, String? roadName});
}

/// @nodoc
class __$UpdateNavigationInstructionCopyWithImpl<$Res>
    implements _$UpdateNavigationInstructionCopyWith<$Res> {
  __$UpdateNavigationInstructionCopyWithImpl(this._self, this._then);

  final _UpdateNavigationInstruction _self;
  final $Res Function(_UpdateNavigationInstruction) _then;

  /// Create a copy of TrackingEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? instruction = null,
    Object? distance = freezed,
    Object? roadName = freezed,
  }) {
    return _then(_UpdateNavigationInstruction(
      null == instruction
          ? _self.instruction
          : instruction // ignore: cast_nullable_to_non_nullable
              as String,
      freezed == distance
          ? _self.distance
          : distance // ignore: cast_nullable_to_non_nullable
              as double?,
      freezed == roadName
          ? _self.roadName
          : roadName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
mixin _$TrackingState {
  String? get toastMessage;
  Set<Marker> get markers;
  Set<Polyline> get polylines;
  List<Location> get locationHistory;
  double get progress;
  bool get isLoading;
  bool get directionMode;
  Stop? get nextStop;
  List<Stop>? get allStops;
  String? get nextTurnInstruction;
  String? get estimatedTimeOfArrival;
  String? get estimatedArrivalTime;
  String? get distanceToDestination;
  WebSocketStatus get socketStatus;
  Location? get currentLocation;
  String? get error;
  GoogleMapController? get mapController;
  RideDetail? get rideDetail; // New fields for student management
  List<RideStudent> get studentsAtCurrentStop;
  List<RideStudent> get allStudents;
  bool get showStopDetails;
  bool get isAtStop;
  Stop? get currentStop;
  int get completedStopsCount;
  List<Stop> get completedStops;
  bool get showNavigationPanel;
  String? get currentInstruction;
  double? get distanceToNextTurn;
  String? get nextRoadName;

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
            (identical(other.toastMessage, toastMessage) ||
                other.toastMessage == toastMessage) &&
            const DeepCollectionEquality().equals(other.markers, markers) &&
            const DeepCollectionEquality().equals(other.polylines, polylines) &&
            const DeepCollectionEquality()
                .equals(other.locationHistory, locationHistory) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.directionMode, directionMode) ||
                other.directionMode == directionMode) &&
            (identical(other.nextStop, nextStop) ||
                other.nextStop == nextStop) &&
            const DeepCollectionEquality().equals(other.allStops, allStops) &&
            (identical(other.nextTurnInstruction, nextTurnInstruction) ||
                other.nextTurnInstruction == nextTurnInstruction) &&
            (identical(other.estimatedTimeOfArrival, estimatedTimeOfArrival) ||
                other.estimatedTimeOfArrival == estimatedTimeOfArrival) &&
            (identical(other.estimatedArrivalTime, estimatedArrivalTime) ||
                other.estimatedArrivalTime == estimatedArrivalTime) &&
            (identical(other.distanceToDestination, distanceToDestination) ||
                other.distanceToDestination == distanceToDestination) &&
            (identical(other.socketStatus, socketStatus) ||
                other.socketStatus == socketStatus) &&
            (identical(other.currentLocation, currentLocation) ||
                other.currentLocation == currentLocation) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.mapController, mapController) ||
                other.mapController == mapController) &&
            (identical(other.rideDetail, rideDetail) ||
                other.rideDetail == rideDetail) &&
            const DeepCollectionEquality()
                .equals(other.studentsAtCurrentStop, studentsAtCurrentStop) &&
            const DeepCollectionEquality()
                .equals(other.allStudents, allStudents) &&
            (identical(other.showStopDetails, showStopDetails) ||
                other.showStopDetails == showStopDetails) &&
            (identical(other.isAtStop, isAtStop) ||
                other.isAtStop == isAtStop) &&
            (identical(other.currentStop, currentStop) ||
                other.currentStop == currentStop) &&
            (identical(other.completedStopsCount, completedStopsCount) ||
                other.completedStopsCount == completedStopsCount) &&
            const DeepCollectionEquality()
                .equals(other.completedStops, completedStops) &&
            (identical(other.showNavigationPanel, showNavigationPanel) ||
                other.showNavigationPanel == showNavigationPanel) &&
            (identical(other.currentInstruction, currentInstruction) ||
                other.currentInstruction == currentInstruction) &&
            (identical(other.distanceToNextTurn, distanceToNextTurn) ||
                other.distanceToNextTurn == distanceToNextTurn) &&
            (identical(other.nextRoadName, nextRoadName) ||
                other.nextRoadName == nextRoadName));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        toastMessage,
        const DeepCollectionEquality().hash(markers),
        const DeepCollectionEquality().hash(polylines),
        const DeepCollectionEquality().hash(locationHistory),
        progress,
        isLoading,
        directionMode,
        nextStop,
        const DeepCollectionEquality().hash(allStops),
        nextTurnInstruction,
        estimatedTimeOfArrival,
        estimatedArrivalTime,
        distanceToDestination,
        socketStatus,
        currentLocation,
        error,
        mapController,
        rideDetail,
        const DeepCollectionEquality().hash(studentsAtCurrentStop),
        const DeepCollectionEquality().hash(allStudents),
        showStopDetails,
        isAtStop,
        currentStop,
        completedStopsCount,
        const DeepCollectionEquality().hash(completedStops),
        showNavigationPanel,
        currentInstruction,
        distanceToNextTurn,
        nextRoadName
      ]);

  @override
  String toString() {
    return 'TrackingState(toastMessage: $toastMessage, markers: $markers, polylines: $polylines, locationHistory: $locationHistory, progress: $progress, isLoading: $isLoading, directionMode: $directionMode, nextStop: $nextStop, allStops: $allStops, nextTurnInstruction: $nextTurnInstruction, estimatedTimeOfArrival: $estimatedTimeOfArrival, estimatedArrivalTime: $estimatedArrivalTime, distanceToDestination: $distanceToDestination, socketStatus: $socketStatus, currentLocation: $currentLocation, error: $error, mapController: $mapController, rideDetail: $rideDetail, studentsAtCurrentStop: $studentsAtCurrentStop, allStudents: $allStudents, showStopDetails: $showStopDetails, isAtStop: $isAtStop, currentStop: $currentStop, completedStopsCount: $completedStopsCount, completedStops: $completedStops, showNavigationPanel: $showNavigationPanel, currentInstruction: $currentInstruction, distanceToNextTurn: $distanceToNextTurn, nextRoadName: $nextRoadName)';
  }
}

/// @nodoc
abstract mixin class $TrackingStateCopyWith<$Res> {
  factory $TrackingStateCopyWith(
          TrackingState value, $Res Function(TrackingState) _then) =
      _$TrackingStateCopyWithImpl;
  @useResult
  $Res call(
      {String? toastMessage,
      Set<Marker> markers,
      Set<Polyline> polylines,
      List<Location> locationHistory,
      double progress,
      bool isLoading,
      bool directionMode,
      Stop? nextStop,
      List<Stop>? allStops,
      String? nextTurnInstruction,
      String? estimatedTimeOfArrival,
      String? estimatedArrivalTime,
      String? distanceToDestination,
      WebSocketStatus socketStatus,
      Location? currentLocation,
      String? error,
      GoogleMapController? mapController,
      RideDetail? rideDetail,
      List<RideStudent> studentsAtCurrentStop,
      List<RideStudent> allStudents,
      bool showStopDetails,
      bool isAtStop,
      Stop? currentStop,
      int completedStopsCount,
      List<Stop> completedStops,
      bool showNavigationPanel,
      String? currentInstruction,
      double? distanceToNextTurn,
      String? nextRoadName});

  $StopCopyWith<$Res>? get nextStop;
  $LocationCopyWith<$Res>? get currentLocation;
  $RideDetailCopyWith<$Res>? get rideDetail;
  $StopCopyWith<$Res>? get currentStop;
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
    Object? toastMessage = freezed,
    Object? markers = null,
    Object? polylines = null,
    Object? locationHistory = null,
    Object? progress = null,
    Object? isLoading = null,
    Object? directionMode = null,
    Object? nextStop = freezed,
    Object? allStops = freezed,
    Object? nextTurnInstruction = freezed,
    Object? estimatedTimeOfArrival = freezed,
    Object? estimatedArrivalTime = freezed,
    Object? distanceToDestination = freezed,
    Object? socketStatus = null,
    Object? currentLocation = freezed,
    Object? error = freezed,
    Object? mapController = freezed,
    Object? rideDetail = freezed,
    Object? studentsAtCurrentStop = null,
    Object? allStudents = null,
    Object? showStopDetails = null,
    Object? isAtStop = null,
    Object? currentStop = freezed,
    Object? completedStopsCount = null,
    Object? completedStops = null,
    Object? showNavigationPanel = null,
    Object? currentInstruction = freezed,
    Object? distanceToNextTurn = freezed,
    Object? nextRoadName = freezed,
  }) {
    return _then(_self.copyWith(
      toastMessage: freezed == toastMessage
          ? _self.toastMessage
          : toastMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      markers: null == markers
          ? _self.markers
          : markers // ignore: cast_nullable_to_non_nullable
              as Set<Marker>,
      polylines: null == polylines
          ? _self.polylines
          : polylines // ignore: cast_nullable_to_non_nullable
              as Set<Polyline>,
      locationHistory: null == locationHistory
          ? _self.locationHistory
          : locationHistory // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      progress: null == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      directionMode: null == directionMode
          ? _self.directionMode
          : directionMode // ignore: cast_nullable_to_non_nullable
              as bool,
      nextStop: freezed == nextStop
          ? _self.nextStop
          : nextStop // ignore: cast_nullable_to_non_nullable
              as Stop?,
      allStops: freezed == allStops
          ? _self.allStops
          : allStops // ignore: cast_nullable_to_non_nullable
              as List<Stop>?,
      nextTurnInstruction: freezed == nextTurnInstruction
          ? _self.nextTurnInstruction
          : nextTurnInstruction // ignore: cast_nullable_to_non_nullable
              as String?,
      estimatedTimeOfArrival: freezed == estimatedTimeOfArrival
          ? _self.estimatedTimeOfArrival
          : estimatedTimeOfArrival // ignore: cast_nullable_to_non_nullable
              as String?,
      estimatedArrivalTime: freezed == estimatedArrivalTime
          ? _self.estimatedArrivalTime
          : estimatedArrivalTime // ignore: cast_nullable_to_non_nullable
              as String?,
      distanceToDestination: freezed == distanceToDestination
          ? _self.distanceToDestination
          : distanceToDestination // ignore: cast_nullable_to_non_nullable
              as String?,
      socketStatus: null == socketStatus
          ? _self.socketStatus
          : socketStatus // ignore: cast_nullable_to_non_nullable
              as WebSocketStatus,
      currentLocation: freezed == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location?,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      mapController: freezed == mapController
          ? _self.mapController
          : mapController // ignore: cast_nullable_to_non_nullable
              as GoogleMapController?,
      rideDetail: freezed == rideDetail
          ? _self.rideDetail
          : rideDetail // ignore: cast_nullable_to_non_nullable
              as RideDetail?,
      studentsAtCurrentStop: null == studentsAtCurrentStop
          ? _self.studentsAtCurrentStop
          : studentsAtCurrentStop // ignore: cast_nullable_to_non_nullable
              as List<RideStudent>,
      allStudents: null == allStudents
          ? _self.allStudents
          : allStudents // ignore: cast_nullable_to_non_nullable
              as List<RideStudent>,
      showStopDetails: null == showStopDetails
          ? _self.showStopDetails
          : showStopDetails // ignore: cast_nullable_to_non_nullable
              as bool,
      isAtStop: null == isAtStop
          ? _self.isAtStop
          : isAtStop // ignore: cast_nullable_to_non_nullable
              as bool,
      currentStop: freezed == currentStop
          ? _self.currentStop
          : currentStop // ignore: cast_nullable_to_non_nullable
              as Stop?,
      completedStopsCount: null == completedStopsCount
          ? _self.completedStopsCount
          : completedStopsCount // ignore: cast_nullable_to_non_nullable
              as int,
      completedStops: null == completedStops
          ? _self.completedStops
          : completedStops // ignore: cast_nullable_to_non_nullable
              as List<Stop>,
      showNavigationPanel: null == showNavigationPanel
          ? _self.showNavigationPanel
          : showNavigationPanel // ignore: cast_nullable_to_non_nullable
              as bool,
      currentInstruction: freezed == currentInstruction
          ? _self.currentInstruction
          : currentInstruction // ignore: cast_nullable_to_non_nullable
              as String?,
      distanceToNextTurn: freezed == distanceToNextTurn
          ? _self.distanceToNextTurn
          : distanceToNextTurn // ignore: cast_nullable_to_non_nullable
              as double?,
      nextRoadName: freezed == nextRoadName
          ? _self.nextRoadName
          : nextRoadName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StopCopyWith<$Res>? get nextStop {
    if (_self.nextStop == null) {
      return null;
    }

    return $StopCopyWith<$Res>(_self.nextStop!, (value) {
      return _then(_self.copyWith(nextStop: value));
    });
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
  $RideDetailCopyWith<$Res>? get rideDetail {
    if (_self.rideDetail == null) {
      return null;
    }

    return $RideDetailCopyWith<$Res>(_self.rideDetail!, (value) {
      return _then(_self.copyWith(rideDetail: value));
    });
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StopCopyWith<$Res>? get currentStop {
    if (_self.currentStop == null) {
      return null;
    }

    return $StopCopyWith<$Res>(_self.currentStop!, (value) {
      return _then(_self.copyWith(currentStop: value));
    });
  }
}

/// @nodoc

class _TrackingState implements TrackingState {
  const _TrackingState(
      {this.toastMessage,
      final Set<Marker> markers = const {},
      final Set<Polyline> polylines = const {},
      final List<Location> locationHistory = const [],
      this.progress = 0.0,
      this.isLoading = false,
      this.directionMode = false,
      this.nextStop,
      final List<Stop>? allStops,
      this.nextTurnInstruction,
      this.estimatedTimeOfArrival,
      this.estimatedArrivalTime,
      this.distanceToDestination,
      this.socketStatus = WebSocketStatus.disconnected,
      this.currentLocation,
      this.error,
      this.mapController,
      this.rideDetail,
      final List<RideStudent> studentsAtCurrentStop = const [],
      final List<RideStudent> allStudents = const [],
      this.showStopDetails = false,
      this.isAtStop = false,
      this.currentStop,
      this.completedStopsCount = 0,
      final List<Stop> completedStops = const [],
      this.showNavigationPanel = false,
      this.currentInstruction,
      this.distanceToNextTurn,
      this.nextRoadName})
      : _markers = markers,
        _polylines = polylines,
        _locationHistory = locationHistory,
        _allStops = allStops,
        _studentsAtCurrentStop = studentsAtCurrentStop,
        _allStudents = allStudents,
        _completedStops = completedStops;

  @override
  final String? toastMessage;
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

  final List<Location> _locationHistory;
  @override
  @JsonKey()
  List<Location> get locationHistory {
    if (_locationHistory is EqualUnmodifiableListView) return _locationHistory;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_locationHistory);
  }

  @override
  @JsonKey()
  final double progress;
  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool directionMode;
  @override
  final Stop? nextStop;
  final List<Stop>? _allStops;
  @override
  List<Stop>? get allStops {
    final value = _allStops;
    if (value == null) return null;
    if (_allStops is EqualUnmodifiableListView) return _allStops;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(value);
  }

  @override
  final String? nextTurnInstruction;
  @override
  final String? estimatedTimeOfArrival;
  @override
  final String? estimatedArrivalTime;
  @override
  final String? distanceToDestination;
  @override
  @JsonKey()
  final WebSocketStatus socketStatus;
  @override
  final Location? currentLocation;
  @override
  final String? error;
  @override
  final GoogleMapController? mapController;
  @override
  final RideDetail? rideDetail;
// New fields for student management
  final List<RideStudent> _studentsAtCurrentStop;
// New fields for student management
  @override
  @JsonKey()
  List<RideStudent> get studentsAtCurrentStop {
    if (_studentsAtCurrentStop is EqualUnmodifiableListView)
      return _studentsAtCurrentStop;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_studentsAtCurrentStop);
  }

  final List<RideStudent> _allStudents;
  @override
  @JsonKey()
  List<RideStudent> get allStudents {
    if (_allStudents is EqualUnmodifiableListView) return _allStudents;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_allStudents);
  }

  @override
  @JsonKey()
  final bool showStopDetails;
  @override
  @JsonKey()
  final bool isAtStop;
  @override
  final Stop? currentStop;
  @override
  @JsonKey()
  final int completedStopsCount;
  final List<Stop> _completedStops;
  @override
  @JsonKey()
  List<Stop> get completedStops {
    if (_completedStops is EqualUnmodifiableListView) return _completedStops;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_completedStops);
  }

  @override
  @JsonKey()
  final bool showNavigationPanel;
  @override
  final String? currentInstruction;
  @override
  final double? distanceToNextTurn;
  @override
  final String? nextRoadName;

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
            (identical(other.toastMessage, toastMessage) ||
                other.toastMessage == toastMessage) &&
            const DeepCollectionEquality().equals(other._markers, _markers) &&
            const DeepCollectionEquality()
                .equals(other._polylines, _polylines) &&
            const DeepCollectionEquality()
                .equals(other._locationHistory, _locationHistory) &&
            (identical(other.progress, progress) ||
                other.progress == progress) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.directionMode, directionMode) ||
                other.directionMode == directionMode) &&
            (identical(other.nextStop, nextStop) ||
                other.nextStop == nextStop) &&
            const DeepCollectionEquality().equals(other._allStops, _allStops) &&
            (identical(other.nextTurnInstruction, nextTurnInstruction) ||
                other.nextTurnInstruction == nextTurnInstruction) &&
            (identical(other.estimatedTimeOfArrival, estimatedTimeOfArrival) ||
                other.estimatedTimeOfArrival == estimatedTimeOfArrival) &&
            (identical(other.estimatedArrivalTime, estimatedArrivalTime) ||
                other.estimatedArrivalTime == estimatedArrivalTime) &&
            (identical(other.distanceToDestination, distanceToDestination) ||
                other.distanceToDestination == distanceToDestination) &&
            (identical(other.socketStatus, socketStatus) ||
                other.socketStatus == socketStatus) &&
            (identical(other.currentLocation, currentLocation) ||
                other.currentLocation == currentLocation) &&
            (identical(other.error, error) || other.error == error) &&
            (identical(other.mapController, mapController) ||
                other.mapController == mapController) &&
            (identical(other.rideDetail, rideDetail) ||
                other.rideDetail == rideDetail) &&
            const DeepCollectionEquality()
                .equals(other._studentsAtCurrentStop, _studentsAtCurrentStop) &&
            const DeepCollectionEquality()
                .equals(other._allStudents, _allStudents) &&
            (identical(other.showStopDetails, showStopDetails) ||
                other.showStopDetails == showStopDetails) &&
            (identical(other.isAtStop, isAtStop) ||
                other.isAtStop == isAtStop) &&
            (identical(other.currentStop, currentStop) ||
                other.currentStop == currentStop) &&
            (identical(other.completedStopsCount, completedStopsCount) ||
                other.completedStopsCount == completedStopsCount) &&
            const DeepCollectionEquality()
                .equals(other._completedStops, _completedStops) &&
            (identical(other.showNavigationPanel, showNavigationPanel) ||
                other.showNavigationPanel == showNavigationPanel) &&
            (identical(other.currentInstruction, currentInstruction) ||
                other.currentInstruction == currentInstruction) &&
            (identical(other.distanceToNextTurn, distanceToNextTurn) ||
                other.distanceToNextTurn == distanceToNextTurn) &&
            (identical(other.nextRoadName, nextRoadName) ||
                other.nextRoadName == nextRoadName));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        toastMessage,
        const DeepCollectionEquality().hash(_markers),
        const DeepCollectionEquality().hash(_polylines),
        const DeepCollectionEquality().hash(_locationHistory),
        progress,
        isLoading,
        directionMode,
        nextStop,
        const DeepCollectionEquality().hash(_allStops),
        nextTurnInstruction,
        estimatedTimeOfArrival,
        estimatedArrivalTime,
        distanceToDestination,
        socketStatus,
        currentLocation,
        error,
        mapController,
        rideDetail,
        const DeepCollectionEquality().hash(_studentsAtCurrentStop),
        const DeepCollectionEquality().hash(_allStudents),
        showStopDetails,
        isAtStop,
        currentStop,
        completedStopsCount,
        const DeepCollectionEquality().hash(_completedStops),
        showNavigationPanel,
        currentInstruction,
        distanceToNextTurn,
        nextRoadName
      ]);

  @override
  String toString() {
    return 'TrackingState(toastMessage: $toastMessage, markers: $markers, polylines: $polylines, locationHistory: $locationHistory, progress: $progress, isLoading: $isLoading, directionMode: $directionMode, nextStop: $nextStop, allStops: $allStops, nextTurnInstruction: $nextTurnInstruction, estimatedTimeOfArrival: $estimatedTimeOfArrival, estimatedArrivalTime: $estimatedArrivalTime, distanceToDestination: $distanceToDestination, socketStatus: $socketStatus, currentLocation: $currentLocation, error: $error, mapController: $mapController, rideDetail: $rideDetail, studentsAtCurrentStop: $studentsAtCurrentStop, allStudents: $allStudents, showStopDetails: $showStopDetails, isAtStop: $isAtStop, currentStop: $currentStop, completedStopsCount: $completedStopsCount, completedStops: $completedStops, showNavigationPanel: $showNavigationPanel, currentInstruction: $currentInstruction, distanceToNextTurn: $distanceToNextTurn, nextRoadName: $nextRoadName)';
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
      {String? toastMessage,
      Set<Marker> markers,
      Set<Polyline> polylines,
      List<Location> locationHistory,
      double progress,
      bool isLoading,
      bool directionMode,
      Stop? nextStop,
      List<Stop>? allStops,
      String? nextTurnInstruction,
      String? estimatedTimeOfArrival,
      String? estimatedArrivalTime,
      String? distanceToDestination,
      WebSocketStatus socketStatus,
      Location? currentLocation,
      String? error,
      GoogleMapController? mapController,
      RideDetail? rideDetail,
      List<RideStudent> studentsAtCurrentStop,
      List<RideStudent> allStudents,
      bool showStopDetails,
      bool isAtStop,
      Stop? currentStop,
      int completedStopsCount,
      List<Stop> completedStops,
      bool showNavigationPanel,
      String? currentInstruction,
      double? distanceToNextTurn,
      String? nextRoadName});

  @override
  $StopCopyWith<$Res>? get nextStop;
  @override
  $LocationCopyWith<$Res>? get currentLocation;
  @override
  $RideDetailCopyWith<$Res>? get rideDetail;
  @override
  $StopCopyWith<$Res>? get currentStop;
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
    Object? toastMessage = freezed,
    Object? markers = null,
    Object? polylines = null,
    Object? locationHistory = null,
    Object? progress = null,
    Object? isLoading = null,
    Object? directionMode = null,
    Object? nextStop = freezed,
    Object? allStops = freezed,
    Object? nextTurnInstruction = freezed,
    Object? estimatedTimeOfArrival = freezed,
    Object? estimatedArrivalTime = freezed,
    Object? distanceToDestination = freezed,
    Object? socketStatus = null,
    Object? currentLocation = freezed,
    Object? error = freezed,
    Object? mapController = freezed,
    Object? rideDetail = freezed,
    Object? studentsAtCurrentStop = null,
    Object? allStudents = null,
    Object? showStopDetails = null,
    Object? isAtStop = null,
    Object? currentStop = freezed,
    Object? completedStopsCount = null,
    Object? completedStops = null,
    Object? showNavigationPanel = null,
    Object? currentInstruction = freezed,
    Object? distanceToNextTurn = freezed,
    Object? nextRoadName = freezed,
  }) {
    return _then(_TrackingState(
      toastMessage: freezed == toastMessage
          ? _self.toastMessage
          : toastMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      markers: null == markers
          ? _self._markers
          : markers // ignore: cast_nullable_to_non_nullable
              as Set<Marker>,
      polylines: null == polylines
          ? _self._polylines
          : polylines // ignore: cast_nullable_to_non_nullable
              as Set<Polyline>,
      locationHistory: null == locationHistory
          ? _self._locationHistory
          : locationHistory // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      progress: null == progress
          ? _self.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      directionMode: null == directionMode
          ? _self.directionMode
          : directionMode // ignore: cast_nullable_to_non_nullable
              as bool,
      nextStop: freezed == nextStop
          ? _self.nextStop
          : nextStop // ignore: cast_nullable_to_non_nullable
              as Stop?,
      allStops: freezed == allStops
          ? _self._allStops
          : allStops // ignore: cast_nullable_to_non_nullable
              as List<Stop>?,
      nextTurnInstruction: freezed == nextTurnInstruction
          ? _self.nextTurnInstruction
          : nextTurnInstruction // ignore: cast_nullable_to_non_nullable
              as String?,
      estimatedTimeOfArrival: freezed == estimatedTimeOfArrival
          ? _self.estimatedTimeOfArrival
          : estimatedTimeOfArrival // ignore: cast_nullable_to_non_nullable
              as String?,
      estimatedArrivalTime: freezed == estimatedArrivalTime
          ? _self.estimatedArrivalTime
          : estimatedArrivalTime // ignore: cast_nullable_to_non_nullable
              as String?,
      distanceToDestination: freezed == distanceToDestination
          ? _self.distanceToDestination
          : distanceToDestination // ignore: cast_nullable_to_non_nullable
              as String?,
      socketStatus: null == socketStatus
          ? _self.socketStatus
          : socketStatus // ignore: cast_nullable_to_non_nullable
              as WebSocketStatus,
      currentLocation: freezed == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location?,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      mapController: freezed == mapController
          ? _self.mapController
          : mapController // ignore: cast_nullable_to_non_nullable
              as GoogleMapController?,
      rideDetail: freezed == rideDetail
          ? _self.rideDetail
          : rideDetail // ignore: cast_nullable_to_non_nullable
              as RideDetail?,
      studentsAtCurrentStop: null == studentsAtCurrentStop
          ? _self._studentsAtCurrentStop
          : studentsAtCurrentStop // ignore: cast_nullable_to_non_nullable
              as List<RideStudent>,
      allStudents: null == allStudents
          ? _self._allStudents
          : allStudents // ignore: cast_nullable_to_non_nullable
              as List<RideStudent>,
      showStopDetails: null == showStopDetails
          ? _self.showStopDetails
          : showStopDetails // ignore: cast_nullable_to_non_nullable
              as bool,
      isAtStop: null == isAtStop
          ? _self.isAtStop
          : isAtStop // ignore: cast_nullable_to_non_nullable
              as bool,
      currentStop: freezed == currentStop
          ? _self.currentStop
          : currentStop // ignore: cast_nullable_to_non_nullable
              as Stop?,
      completedStopsCount: null == completedStopsCount
          ? _self.completedStopsCount
          : completedStopsCount // ignore: cast_nullable_to_non_nullable
              as int,
      completedStops: null == completedStops
          ? _self._completedStops
          : completedStops // ignore: cast_nullable_to_non_nullable
              as List<Stop>,
      showNavigationPanel: null == showNavigationPanel
          ? _self.showNavigationPanel
          : showNavigationPanel // ignore: cast_nullable_to_non_nullable
              as bool,
      currentInstruction: freezed == currentInstruction
          ? _self.currentInstruction
          : currentInstruction // ignore: cast_nullable_to_non_nullable
              as String?,
      distanceToNextTurn: freezed == distanceToNextTurn
          ? _self.distanceToNextTurn
          : distanceToNextTurn // ignore: cast_nullable_to_non_nullable
              as double?,
      nextRoadName: freezed == nextRoadName
          ? _self.nextRoadName
          : nextRoadName // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StopCopyWith<$Res>? get nextStop {
    if (_self.nextStop == null) {
      return null;
    }

    return $StopCopyWith<$Res>(_self.nextStop!, (value) {
      return _then(_self.copyWith(nextStop: value));
    });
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
  $RideDetailCopyWith<$Res>? get rideDetail {
    if (_self.rideDetail == null) {
      return null;
    }

    return $RideDetailCopyWith<$Res>(_self.rideDetail!, (value) {
      return _then(_self.copyWith(rideDetail: value));
    });
  }

  /// Create a copy of TrackingState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StopCopyWith<$Res>? get currentStop {
    if (_self.currentStop == null) {
      return null;
    }

    return $StopCopyWith<$Res>(_self.currentStop!, (value) {
      return _then(_self.copyWith(currentStop: value));
    });
  }
}

// dart format on
