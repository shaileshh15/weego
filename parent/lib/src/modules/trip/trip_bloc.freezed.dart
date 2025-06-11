// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripEvent {
  int get studentId;

  /// Create a copy of TripEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $TripEventCopyWith<TripEvent> get copyWith =>
      _$TripEventCopyWithImpl<TripEvent>(this as TripEvent, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is TripEvent &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId);

  @override
  String toString() {
    return 'TripEvent(studentId: $studentId)';
  }
}

/// @nodoc
abstract mixin class $TripEventCopyWith<$Res> {
  factory $TripEventCopyWith(TripEvent value, $Res Function(TripEvent) _then) =
      _$TripEventCopyWithImpl;
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class _$TripEventCopyWithImpl<$Res> implements $TripEventCopyWith<$Res> {
  _$TripEventCopyWithImpl(this._self, this._then);

  final TripEvent _self;
  final $Res Function(TripEvent) _then;

  /// Create a copy of TripEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
  }) {
    return _then(_self.copyWith(
      studentId: null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _FetchTripDetails implements TripEvent {
  const _FetchTripDetails(this.studentId);

  @override
  final int studentId;

  /// Create a copy of TripEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$FetchTripDetailsCopyWith<_FetchTripDetails> get copyWith =>
      __$FetchTripDetailsCopyWithImpl<_FetchTripDetails>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _FetchTripDetails &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId);

  @override
  String toString() {
    return 'TripEvent.fetchTripDetails(studentId: $studentId)';
  }
}

/// @nodoc
abstract mixin class _$FetchTripDetailsCopyWith<$Res>
    implements $TripEventCopyWith<$Res> {
  factory _$FetchTripDetailsCopyWith(
          _FetchTripDetails value, $Res Function(_FetchTripDetails) _then) =
      __$FetchTripDetailsCopyWithImpl;
  @override
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class __$FetchTripDetailsCopyWithImpl<$Res>
    implements _$FetchTripDetailsCopyWith<$Res> {
  __$FetchTripDetailsCopyWithImpl(this._self, this._then);

  final _FetchTripDetails _self;
  final $Res Function(_FetchTripDetails) _then;

  /// Create a copy of TripEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentId = null,
  }) {
    return _then(_FetchTripDetails(
      null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$TripState {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is TripState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TripState()';
  }
}

/// @nodoc
class $TripStateCopyWith<$Res> {
  $TripStateCopyWith(TripState _, $Res Function(TripState) __);
}

/// @nodoc

class Initial implements TripState {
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
    return 'TripState.initial()';
  }
}

/// @nodoc

class Loading implements TripState {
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
    return 'TripState.loading()';
  }
}

/// @nodoc

class Loaded implements TripState {
  const Loaded(this.child, this.ride, this.location);

  final Child child;
  final RideDetail ride;
  final Location location;

  /// Create a copy of TripState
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
            (identical(other.child, child) || other.child == child) &&
            (identical(other.ride, ride) || other.ride == ride) &&
            (identical(other.location, location) ||
                other.location == location));
  }

  @override
  int get hashCode => Object.hash(runtimeType, child, ride, location);

  @override
  String toString() {
    return 'TripState.loaded(child: $child, ride: $ride, location: $location)';
  }
}

/// @nodoc
abstract mixin class $LoadedCopyWith<$Res> implements $TripStateCopyWith<$Res> {
  factory $LoadedCopyWith(Loaded value, $Res Function(Loaded) _then) =
      _$LoadedCopyWithImpl;
  @useResult
  $Res call({Child child, RideDetail ride, Location location});

  $ChildCopyWith<$Res> get child;
  $RideDetailCopyWith<$Res> get ride;
  $LocationCopyWith<$Res> get location;
}

/// @nodoc
class _$LoadedCopyWithImpl<$Res> implements $LoadedCopyWith<$Res> {
  _$LoadedCopyWithImpl(this._self, this._then);

  final Loaded _self;
  final $Res Function(Loaded) _then;

  /// Create a copy of TripState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? child = null,
    Object? ride = null,
    Object? location = null,
  }) {
    return _then(Loaded(
      null == child
          ? _self.child
          : child // ignore: cast_nullable_to_non_nullable
              as Child,
      null == ride
          ? _self.ride
          : ride // ignore: cast_nullable_to_non_nullable
              as RideDetail,
      null == location
          ? _self.location
          : location // ignore: cast_nullable_to_non_nullable
              as Location,
    ));
  }

  /// Create a copy of TripState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $ChildCopyWith<$Res> get child {
    return $ChildCopyWith<$Res>(_self.child, (value) {
      return _then(_self.copyWith(child: value));
    });
  }

  /// Create a copy of TripState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RideDetailCopyWith<$Res> get ride {
    return $RideDetailCopyWith<$Res>(_self.ride, (value) {
      return _then(_self.copyWith(ride: value));
    });
  }

  /// Create a copy of TripState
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

class Error implements TripState {
  const Error(this.message);

  final String message;

  /// Create a copy of TripState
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
    return 'TripState.error(message: $message)';
  }
}

/// @nodoc
abstract mixin class $ErrorCopyWith<$Res> implements $TripStateCopyWith<$Res> {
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

  /// Create a copy of TripState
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

/// @nodoc

class Empty implements TripState {
  const Empty(this.message);

  final String message;

  /// Create a copy of TripState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $EmptyCopyWith<Empty> get copyWith =>
      _$EmptyCopyWithImpl<Empty>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Empty &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @override
  String toString() {
    return 'TripState.empty(message: $message)';
  }
}

/// @nodoc
abstract mixin class $EmptyCopyWith<$Res> implements $TripStateCopyWith<$Res> {
  factory $EmptyCopyWith(Empty value, $Res Function(Empty) _then) =
      _$EmptyCopyWithImpl;
  @useResult
  $Res call({String message});
}

/// @nodoc
class _$EmptyCopyWithImpl<$Res> implements $EmptyCopyWith<$Res> {
  _$EmptyCopyWithImpl(this._self, this._then);

  final Empty _self;
  final $Res Function(Empty) _then;

  /// Create a copy of TripState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? message = null,
  }) {
    return _then(Empty(
      null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
