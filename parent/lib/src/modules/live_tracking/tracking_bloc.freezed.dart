// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tracking_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$TrackingEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrackingEventCopyWith<$Res> {
  factory $TrackingEventCopyWith(
          TrackingEvent value, $Res Function(TrackingEvent) then) =
      _$TrackingEventCopyWithImpl<$Res, TrackingEvent>;
}

/// @nodoc
class _$TrackingEventCopyWithImpl<$Res, $Val extends TrackingEvent>
    implements $TrackingEventCopyWith<$Res> {
  _$TrackingEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$StartTrackingImplCopyWith<$Res> {
  factory _$$StartTrackingImplCopyWith(
          _$StartTrackingImpl value, $Res Function(_$StartTrackingImpl) then) =
      __$$StartTrackingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int tripId});
}

/// @nodoc
class __$$StartTrackingImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$StartTrackingImpl>
    implements _$$StartTrackingImplCopyWith<$Res> {
  __$$StartTrackingImplCopyWithImpl(
      _$StartTrackingImpl _value, $Res Function(_$StartTrackingImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tripId = null,
  }) {
    return _then(_$StartTrackingImpl(
      null == tripId
          ? _value.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$StartTrackingImpl implements _StartTracking {
  const _$StartTrackingImpl(this.tripId);

  @override
  final int tripId;

  @override
  String toString() {
    return 'TrackingEvent.startTracking(tripId: $tripId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StartTrackingImpl &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$StartTrackingImplCopyWith<_$StartTrackingImpl> get copyWith =>
      __$$StartTrackingImplCopyWithImpl<_$StartTrackingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return startTracking(tripId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return startTracking?.call(tripId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (startTracking != null) {
      return startTracking(tripId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return startTracking(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return startTracking?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (startTracking != null) {
      return startTracking(this);
    }
    return orElse();
  }
}

abstract class _StartTracking implements TrackingEvent {
  const factory _StartTracking(final int tripId) = _$StartTrackingImpl;

  int get tripId;
  @JsonKey(ignore: true)
  _$$StartTrackingImplCopyWith<_$StartTrackingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$StopTrackingImplCopyWith<$Res> {
  factory _$$StopTrackingImplCopyWith(
          _$StopTrackingImpl value, $Res Function(_$StopTrackingImpl) then) =
      __$$StopTrackingImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int tripId});
}

/// @nodoc
class __$$StopTrackingImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$StopTrackingImpl>
    implements _$$StopTrackingImplCopyWith<$Res> {
  __$$StopTrackingImplCopyWithImpl(
      _$StopTrackingImpl _value, $Res Function(_$StopTrackingImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? tripId = null,
  }) {
    return _then(_$StopTrackingImpl(
      null == tripId
          ? _value.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$StopTrackingImpl implements _StopTracking {
  const _$StopTrackingImpl(this.tripId);

  @override
  final int tripId;

  @override
  String toString() {
    return 'TrackingEvent.stopTracking(tripId: $tripId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$StopTrackingImpl &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$StopTrackingImplCopyWith<_$StopTrackingImpl> get copyWith =>
      __$$StopTrackingImplCopyWithImpl<_$StopTrackingImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return stopTracking(tripId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return stopTracking?.call(tripId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (stopTracking != null) {
      return stopTracking(tripId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return stopTracking(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return stopTracking?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (stopTracking != null) {
      return stopTracking(this);
    }
    return orElse();
  }
}

abstract class _StopTracking implements TrackingEvent {
  const factory _StopTracking(final int tripId) = _$StopTrackingImpl;

  int get tripId;
  @JsonKey(ignore: true)
  _$$StopTrackingImplCopyWith<_$StopTrackingImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$FetchTripDetailsImplCopyWith<$Res> {
  factory _$$FetchTripDetailsImplCopyWith(_$FetchTripDetailsImpl value,
          $Res Function(_$FetchTripDetailsImpl) then) =
      __$$FetchTripDetailsImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class __$$FetchTripDetailsImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$FetchTripDetailsImpl>
    implements _$$FetchTripDetailsImplCopyWith<$Res> {
  __$$FetchTripDetailsImplCopyWithImpl(_$FetchTripDetailsImpl _value,
      $Res Function(_$FetchTripDetailsImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
  }) {
    return _then(_$FetchTripDetailsImpl(
      null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$FetchTripDetailsImpl implements _FetchTripDetails {
  const _$FetchTripDetailsImpl(this.studentId);

  @override
  final int studentId;

  @override
  String toString() {
    return 'TrackingEvent.fetchTripDetails(studentId: $studentId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$FetchTripDetailsImpl &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$FetchTripDetailsImplCopyWith<_$FetchTripDetailsImpl> get copyWith =>
      __$$FetchTripDetailsImplCopyWithImpl<_$FetchTripDetailsImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return fetchTripDetails(studentId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return fetchTripDetails?.call(studentId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (fetchTripDetails != null) {
      return fetchTripDetails(studentId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return fetchTripDetails(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return fetchTripDetails?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (fetchTripDetails != null) {
      return fetchTripDetails(this);
    }
    return orElse();
  }
}

abstract class _FetchTripDetails implements TrackingEvent {
  const factory _FetchTripDetails(final int studentId) = _$FetchTripDetailsImpl;

  int get studentId;
  @JsonKey(ignore: true)
  _$$FetchTripDetailsImplCopyWith<_$FetchTripDetailsImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$LocationUpdatedImplCopyWith<$Res> {
  factory _$$LocationUpdatedImplCopyWith(_$LocationUpdatedImpl value,
          $Res Function(_$LocationUpdatedImpl) then) =
      __$$LocationUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({Location location});

  $LocationCopyWith<$Res> get location;
}

/// @nodoc
class __$$LocationUpdatedImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$LocationUpdatedImpl>
    implements _$$LocationUpdatedImplCopyWith<$Res> {
  __$$LocationUpdatedImplCopyWithImpl(
      _$LocationUpdatedImpl _value, $Res Function(_$LocationUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? location = null,
  }) {
    return _then(_$LocationUpdatedImpl(
      null == location
          ? _value.location
          : location // ignore: cast_nullable_to_non_nullable
              as Location,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get location {
    return $LocationCopyWith<$Res>(_value.location, (value) {
      return _then(_value.copyWith(location: value));
    });
  }
}

/// @nodoc

class _$LocationUpdatedImpl implements _LocationUpdated {
  const _$LocationUpdatedImpl(this.location);

  @override
  final Location location;

  @override
  String toString() {
    return 'TrackingEvent.locationUpdated(location: $location)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LocationUpdatedImpl &&
            (identical(other.location, location) ||
                other.location == location));
  }

  @override
  int get hashCode => Object.hash(runtimeType, location);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LocationUpdatedImplCopyWith<_$LocationUpdatedImpl> get copyWith =>
      __$$LocationUpdatedImplCopyWithImpl<_$LocationUpdatedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return locationUpdated(location);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return locationUpdated?.call(location);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (locationUpdated != null) {
      return locationUpdated(location);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return locationUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return locationUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (locationUpdated != null) {
      return locationUpdated(this);
    }
    return orElse();
  }
}

abstract class _LocationUpdated implements TrackingEvent {
  const factory _LocationUpdated(final Location location) =
      _$LocationUpdatedImpl;

  Location get location;
  @JsonKey(ignore: true)
  _$$LocationUpdatedImplCopyWith<_$LocationUpdatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ProgressUpdatedImplCopyWith<$Res> {
  factory _$$ProgressUpdatedImplCopyWith(_$ProgressUpdatedImpl value,
          $Res Function(_$ProgressUpdatedImpl) then) =
      __$$ProgressUpdatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({double progress});
}

/// @nodoc
class __$$ProgressUpdatedImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$ProgressUpdatedImpl>
    implements _$$ProgressUpdatedImplCopyWith<$Res> {
  __$$ProgressUpdatedImplCopyWithImpl(
      _$ProgressUpdatedImpl _value, $Res Function(_$ProgressUpdatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? progress = null,
  }) {
    return _then(_$ProgressUpdatedImpl(
      null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
    ));
  }
}

/// @nodoc

class _$ProgressUpdatedImpl implements _ProgressUpdated {
  const _$ProgressUpdatedImpl(this.progress);

  @override
  final double progress;

  @override
  String toString() {
    return 'TrackingEvent.progressUpdated(progress: $progress)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProgressUpdatedImpl &&
            (identical(other.progress, progress) ||
                other.progress == progress));
  }

  @override
  int get hashCode => Object.hash(runtimeType, progress);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ProgressUpdatedImplCopyWith<_$ProgressUpdatedImpl> get copyWith =>
      __$$ProgressUpdatedImplCopyWithImpl<_$ProgressUpdatedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return progressUpdated(progress);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return progressUpdated?.call(progress);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (progressUpdated != null) {
      return progressUpdated(progress);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return progressUpdated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return progressUpdated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (progressUpdated != null) {
      return progressUpdated(this);
    }
    return orElse();
  }
}

abstract class _ProgressUpdated implements TrackingEvent {
  const factory _ProgressUpdated(final double progress) = _$ProgressUpdatedImpl;

  double get progress;
  @JsonKey(ignore: true)
  _$$ProgressUpdatedImplCopyWith<_$ProgressUpdatedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$PlannedRouteLoadedImplCopyWith<$Res> {
  factory _$$PlannedRouteLoadedImplCopyWith(_$PlannedRouteLoadedImpl value,
          $Res Function(_$PlannedRouteLoadedImpl) then) =
      __$$PlannedRouteLoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({List<Location> route, int tripId});
}

/// @nodoc
class __$$PlannedRouteLoadedImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$PlannedRouteLoadedImpl>
    implements _$$PlannedRouteLoadedImplCopyWith<$Res> {
  __$$PlannedRouteLoadedImplCopyWithImpl(_$PlannedRouteLoadedImpl _value,
      $Res Function(_$PlannedRouteLoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? route = null,
    Object? tripId = null,
  }) {
    return _then(_$PlannedRouteLoadedImpl(
      null == route
          ? _value._route
          : route // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      null == tripId
          ? _value.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$PlannedRouteLoadedImpl implements _PlannedRouteLoaded {
  const _$PlannedRouteLoadedImpl(final List<Location> route, this.tripId)
      : _route = route;

  final List<Location> _route;
  @override
  List<Location> get route {
    if (_route is EqualUnmodifiableListView) return _route;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_route);
  }

  @override
  final int tripId;

  @override
  String toString() {
    return 'TrackingEvent.plannedRouteLoaded(route: $route, tripId: $tripId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$PlannedRouteLoadedImpl &&
            const DeepCollectionEquality().equals(other._route, _route) &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_route), tripId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$PlannedRouteLoadedImplCopyWith<_$PlannedRouteLoadedImpl> get copyWith =>
      __$$PlannedRouteLoadedImplCopyWithImpl<_$PlannedRouteLoadedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return plannedRouteLoaded(route, tripId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return plannedRouteLoaded?.call(route, tripId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (plannedRouteLoaded != null) {
      return plannedRouteLoaded(route, tripId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return plannedRouteLoaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return plannedRouteLoaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (plannedRouteLoaded != null) {
      return plannedRouteLoaded(this);
    }
    return orElse();
  }
}

abstract class _PlannedRouteLoaded implements TrackingEvent {
  const factory _PlannedRouteLoaded(
      final List<Location> route, final int tripId) = _$PlannedRouteLoadedImpl;

  List<Location> get route;
  int get tripId;
  @JsonKey(ignore: true)
  _$$PlannedRouteLoadedImplCopyWith<_$PlannedRouteLoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorOccurredImplCopyWith<$Res> {
  factory _$$ErrorOccurredImplCopyWith(
          _$ErrorOccurredImpl value, $Res Function(_$ErrorOccurredImpl) then) =
      __$$ErrorOccurredImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$ErrorOccurredImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$ErrorOccurredImpl>
    implements _$$ErrorOccurredImplCopyWith<$Res> {
  __$$ErrorOccurredImplCopyWithImpl(
      _$ErrorOccurredImpl _value, $Res Function(_$ErrorOccurredImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$ErrorOccurredImpl(
      null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ErrorOccurredImpl implements _ErrorOccurred {
  const _$ErrorOccurredImpl(this.message);

  @override
  final String message;

  @override
  String toString() {
    return 'TrackingEvent.errorOccurred(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorOccurredImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorOccurredImplCopyWith<_$ErrorOccurredImpl> get copyWith =>
      __$$ErrorOccurredImplCopyWithImpl<_$ErrorOccurredImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return errorOccurred(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return errorOccurred?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (errorOccurred != null) {
      return errorOccurred(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return errorOccurred(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return errorOccurred?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (errorOccurred != null) {
      return errorOccurred(this);
    }
    return orElse();
  }
}

abstract class _ErrorOccurred implements TrackingEvent {
  const factory _ErrorOccurred(final String message) = _$ErrorOccurredImpl;

  String get message;
  @JsonKey(ignore: true)
  _$$ErrorOccurredImplCopyWith<_$ErrorOccurredImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$MapControllerCreatedImplCopyWith<$Res> {
  factory _$$MapControllerCreatedImplCopyWith(_$MapControllerCreatedImpl value,
          $Res Function(_$MapControllerCreatedImpl) then) =
      __$$MapControllerCreatedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({GoogleMapController controller, int tripId});
}

/// @nodoc
class __$$MapControllerCreatedImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$MapControllerCreatedImpl>
    implements _$$MapControllerCreatedImplCopyWith<$Res> {
  __$$MapControllerCreatedImplCopyWithImpl(_$MapControllerCreatedImpl _value,
      $Res Function(_$MapControllerCreatedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? controller = null,
    Object? tripId = null,
  }) {
    return _then(_$MapControllerCreatedImpl(
      null == controller
          ? _value.controller
          : controller // ignore: cast_nullable_to_non_nullable
              as GoogleMapController,
      null == tripId
          ? _value.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$MapControllerCreatedImpl implements _MapControllerCreated {
  const _$MapControllerCreatedImpl(this.controller, this.tripId);

  @override
  final GoogleMapController controller;
  @override
  final int tripId;

  @override
  String toString() {
    return 'TrackingEvent.mapControllerCreated(controller: $controller, tripId: $tripId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$MapControllerCreatedImpl &&
            (identical(other.controller, controller) ||
                other.controller == controller) &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, controller, tripId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$MapControllerCreatedImplCopyWith<_$MapControllerCreatedImpl>
      get copyWith =>
          __$$MapControllerCreatedImplCopyWithImpl<_$MapControllerCreatedImpl>(
              this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return mapControllerCreated(controller, tripId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return mapControllerCreated?.call(controller, tripId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (mapControllerCreated != null) {
      return mapControllerCreated(controller, tripId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return mapControllerCreated(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return mapControllerCreated?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (mapControllerCreated != null) {
      return mapControllerCreated(this);
    }
    return orElse();
  }
}

abstract class _MapControllerCreated implements TrackingEvent {
  const factory _MapControllerCreated(
          final GoogleMapController controller, final int tripId) =
      _$MapControllerCreatedImpl;

  GoogleMapController get controller;
  int get tripId;
  @JsonKey(ignore: true)
  _$$MapControllerCreatedImplCopyWith<_$MapControllerCreatedImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SocketStatusChangedImplCopyWith<$Res> {
  factory _$$SocketStatusChangedImplCopyWith(_$SocketStatusChangedImpl value,
          $Res Function(_$SocketStatusChangedImpl) then) =
      __$$SocketStatusChangedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({WebSocketStatus status});
}

/// @nodoc
class __$$SocketStatusChangedImplCopyWithImpl<$Res>
    extends _$TrackingEventCopyWithImpl<$Res, _$SocketStatusChangedImpl>
    implements _$$SocketStatusChangedImplCopyWith<$Res> {
  __$$SocketStatusChangedImplCopyWithImpl(_$SocketStatusChangedImpl _value,
      $Res Function(_$SocketStatusChangedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? status = null,
  }) {
    return _then(_$SocketStatusChangedImpl(
      null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as WebSocketStatus,
    ));
  }
}

/// @nodoc

class _$SocketStatusChangedImpl implements _SocketStatusChanged {
  const _$SocketStatusChangedImpl(this.status);

  @override
  final WebSocketStatus status;

  @override
  String toString() {
    return 'TrackingEvent.socketStatusChanged(status: $status)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SocketStatusChangedImpl &&
            (identical(other.status, status) || other.status == status));
  }

  @override
  int get hashCode => Object.hash(runtimeType, status);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SocketStatusChangedImplCopyWith<_$SocketStatusChangedImpl> get copyWith =>
      __$$SocketStatusChangedImplCopyWithImpl<_$SocketStatusChangedImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int tripId) startTracking,
    required TResult Function(int tripId) stopTracking,
    required TResult Function(int studentId) fetchTripDetails,
    required TResult Function(Location location) locationUpdated,
    required TResult Function(double progress) progressUpdated,
    required TResult Function(List<Location> route, int tripId)
        plannedRouteLoaded,
    required TResult Function(String message) errorOccurred,
    required TResult Function(GoogleMapController controller, int tripId)
        mapControllerCreated,
    required TResult Function(WebSocketStatus status) socketStatusChanged,
  }) {
    return socketStatusChanged(status);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int tripId)? startTracking,
    TResult? Function(int tripId)? stopTracking,
    TResult? Function(int studentId)? fetchTripDetails,
    TResult? Function(Location location)? locationUpdated,
    TResult? Function(double progress)? progressUpdated,
    TResult? Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult? Function(String message)? errorOccurred,
    TResult? Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult? Function(WebSocketStatus status)? socketStatusChanged,
  }) {
    return socketStatusChanged?.call(status);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int tripId)? startTracking,
    TResult Function(int tripId)? stopTracking,
    TResult Function(int studentId)? fetchTripDetails,
    TResult Function(Location location)? locationUpdated,
    TResult Function(double progress)? progressUpdated,
    TResult Function(List<Location> route, int tripId)? plannedRouteLoaded,
    TResult Function(String message)? errorOccurred,
    TResult Function(GoogleMapController controller, int tripId)?
        mapControllerCreated,
    TResult Function(WebSocketStatus status)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (socketStatusChanged != null) {
      return socketStatusChanged(status);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_StartTracking value) startTracking,
    required TResult Function(_StopTracking value) stopTracking,
    required TResult Function(_FetchTripDetails value) fetchTripDetails,
    required TResult Function(_LocationUpdated value) locationUpdated,
    required TResult Function(_ProgressUpdated value) progressUpdated,
    required TResult Function(_PlannedRouteLoaded value) plannedRouteLoaded,
    required TResult Function(_ErrorOccurred value) errorOccurred,
    required TResult Function(_MapControllerCreated value) mapControllerCreated,
    required TResult Function(_SocketStatusChanged value) socketStatusChanged,
  }) {
    return socketStatusChanged(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_StartTracking value)? startTracking,
    TResult? Function(_StopTracking value)? stopTracking,
    TResult? Function(_FetchTripDetails value)? fetchTripDetails,
    TResult? Function(_LocationUpdated value)? locationUpdated,
    TResult? Function(_ProgressUpdated value)? progressUpdated,
    TResult? Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult? Function(_ErrorOccurred value)? errorOccurred,
    TResult? Function(_MapControllerCreated value)? mapControllerCreated,
    TResult? Function(_SocketStatusChanged value)? socketStatusChanged,
  }) {
    return socketStatusChanged?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_StartTracking value)? startTracking,
    TResult Function(_StopTracking value)? stopTracking,
    TResult Function(_FetchTripDetails value)? fetchTripDetails,
    TResult Function(_LocationUpdated value)? locationUpdated,
    TResult Function(_ProgressUpdated value)? progressUpdated,
    TResult Function(_PlannedRouteLoaded value)? plannedRouteLoaded,
    TResult Function(_ErrorOccurred value)? errorOccurred,
    TResult Function(_MapControllerCreated value)? mapControllerCreated,
    TResult Function(_SocketStatusChanged value)? socketStatusChanged,
    required TResult orElse(),
  }) {
    if (socketStatusChanged != null) {
      return socketStatusChanged(this);
    }
    return orElse();
  }
}

abstract class _SocketStatusChanged implements TrackingEvent {
  const factory _SocketStatusChanged(final WebSocketStatus status) =
      _$SocketStatusChangedImpl;

  WebSocketStatus get status;
  @JsonKey(ignore: true)
  _$$SocketStatusChangedImplCopyWith<_$SocketStatusChangedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$TrackingState {
  bool get isLoading => throw _privateConstructorUsedError;
  List<Location> get locationHistory => throw _privateConstructorUsedError;
  Location? get currentLocation => throw _privateConstructorUsedError;
  Set<Marker> get markers => throw _privateConstructorUsedError;
  Set<Polyline> get polylines => throw _privateConstructorUsedError;
  double get progress => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;
  List<Location> get plannedRoute => throw _privateConstructorUsedError;
  GoogleMapController? get mapController => throw _privateConstructorUsedError;
  WebSocketStatus get socketStatus => throw _privateConstructorUsedError;
  Child? get child => throw _privateConstructorUsedError;
  RideDetail? get ride => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $TrackingStateCopyWith<TrackingState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $TrackingStateCopyWith<$Res> {
  factory $TrackingStateCopyWith(
          TrackingState value, $Res Function(TrackingState) then) =
      _$TrackingStateCopyWithImpl<$Res, TrackingState>;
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
class _$TrackingStateCopyWithImpl<$Res, $Val extends TrackingState>
    implements $TrackingStateCopyWith<$Res> {
  _$TrackingStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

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
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      locationHistory: null == locationHistory
          ? _value.locationHistory
          : locationHistory // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      currentLocation: freezed == currentLocation
          ? _value.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location?,
      markers: null == markers
          ? _value.markers
          : markers // ignore: cast_nullable_to_non_nullable
              as Set<Marker>,
      polylines: null == polylines
          ? _value.polylines
          : polylines // ignore: cast_nullable_to_non_nullable
              as Set<Polyline>,
      progress: null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      plannedRoute: null == plannedRoute
          ? _value.plannedRoute
          : plannedRoute // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      mapController: freezed == mapController
          ? _value.mapController
          : mapController // ignore: cast_nullable_to_non_nullable
              as GoogleMapController?,
      socketStatus: null == socketStatus
          ? _value.socketStatus
          : socketStatus // ignore: cast_nullable_to_non_nullable
              as WebSocketStatus,
      child: freezed == child
          ? _value.child
          : child // ignore: cast_nullable_to_non_nullable
              as Child?,
      ride: freezed == ride
          ? _value.ride
          : ride // ignore: cast_nullable_to_non_nullable
              as RideDetail?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res>? get currentLocation {
    if (_value.currentLocation == null) {
      return null;
    }

    return $LocationCopyWith<$Res>(_value.currentLocation!, (value) {
      return _then(_value.copyWith(currentLocation: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $ChildCopyWith<$Res>? get child {
    if (_value.child == null) {
      return null;
    }

    return $ChildCopyWith<$Res>(_value.child!, (value) {
      return _then(_value.copyWith(child: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $RideDetailCopyWith<$Res>? get ride {
    if (_value.ride == null) {
      return null;
    }

    return $RideDetailCopyWith<$Res>(_value.ride!, (value) {
      return _then(_value.copyWith(ride: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$TrackingStateImplCopyWith<$Res>
    implements $TrackingStateCopyWith<$Res> {
  factory _$$TrackingStateImplCopyWith(
          _$TrackingStateImpl value, $Res Function(_$TrackingStateImpl) then) =
      __$$TrackingStateImplCopyWithImpl<$Res>;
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
class __$$TrackingStateImplCopyWithImpl<$Res>
    extends _$TrackingStateCopyWithImpl<$Res, _$TrackingStateImpl>
    implements _$$TrackingStateImplCopyWith<$Res> {
  __$$TrackingStateImplCopyWithImpl(
      _$TrackingStateImpl _value, $Res Function(_$TrackingStateImpl) _then)
      : super(_value, _then);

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
    return _then(_$TrackingStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      locationHistory: null == locationHistory
          ? _value._locationHistory
          : locationHistory // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      currentLocation: freezed == currentLocation
          ? _value.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location?,
      markers: null == markers
          ? _value._markers
          : markers // ignore: cast_nullable_to_non_nullable
              as Set<Marker>,
      polylines: null == polylines
          ? _value._polylines
          : polylines // ignore: cast_nullable_to_non_nullable
              as Set<Polyline>,
      progress: null == progress
          ? _value.progress
          : progress // ignore: cast_nullable_to_non_nullable
              as double,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
      plannedRoute: null == plannedRoute
          ? _value._plannedRoute
          : plannedRoute // ignore: cast_nullable_to_non_nullable
              as List<Location>,
      mapController: freezed == mapController
          ? _value.mapController
          : mapController // ignore: cast_nullable_to_non_nullable
              as GoogleMapController?,
      socketStatus: null == socketStatus
          ? _value.socketStatus
          : socketStatus // ignore: cast_nullable_to_non_nullable
              as WebSocketStatus,
      child: freezed == child
          ? _value.child
          : child // ignore: cast_nullable_to_non_nullable
              as Child?,
      ride: freezed == ride
          ? _value.ride
          : ride // ignore: cast_nullable_to_non_nullable
              as RideDetail?,
    ));
  }
}

/// @nodoc

class _$TrackingStateImpl implements _TrackingState {
  const _$TrackingStateImpl(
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

  @override
  String toString() {
    return 'TrackingState(isLoading: $isLoading, locationHistory: $locationHistory, currentLocation: $currentLocation, markers: $markers, polylines: $polylines, progress: $progress, error: $error, plannedRoute: $plannedRoute, mapController: $mapController, socketStatus: $socketStatus, child: $child, ride: $ride)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$TrackingStateImpl &&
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

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$TrackingStateImplCopyWith<_$TrackingStateImpl> get copyWith =>
      __$$TrackingStateImplCopyWithImpl<_$TrackingStateImpl>(this, _$identity);
}

abstract class _TrackingState implements TrackingState {
  const factory _TrackingState(
      {final bool isLoading,
      final List<Location> locationHistory,
      final Location? currentLocation,
      final Set<Marker> markers,
      final Set<Polyline> polylines,
      final double progress,
      final String? error,
      final List<Location> plannedRoute,
      final GoogleMapController? mapController,
      final WebSocketStatus socketStatus,
      final Child? child,
      final RideDetail? ride}) = _$TrackingStateImpl;

  @override
  bool get isLoading;
  @override
  List<Location> get locationHistory;
  @override
  Location? get currentLocation;
  @override
  Set<Marker> get markers;
  @override
  Set<Polyline> get polylines;
  @override
  double get progress;
  @override
  String? get error;
  @override
  List<Location> get plannedRoute;
  @override
  GoogleMapController? get mapController;
  @override
  WebSocketStatus get socketStatus;
  @override
  Child? get child;
  @override
  RideDetail? get ride;
  @override
  @JsonKey(ignore: true)
  _$$TrackingStateImplCopyWith<_$TrackingStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
