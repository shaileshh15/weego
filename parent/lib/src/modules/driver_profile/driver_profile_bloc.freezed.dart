// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'driver_profile_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DriverProfileEvent {
  int get driverId;

  /// Create a copy of DriverProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $DriverProfileEventCopyWith<DriverProfileEvent> get copyWith =>
      _$DriverProfileEventCopyWithImpl<DriverProfileEvent>(
          this as DriverProfileEvent, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is DriverProfileEvent &&
            (identical(other.driverId, driverId) ||
                other.driverId == driverId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, driverId);

  @override
  String toString() {
    return 'DriverProfileEvent(driverId: $driverId)';
  }
}

/// @nodoc
abstract mixin class $DriverProfileEventCopyWith<$Res> {
  factory $DriverProfileEventCopyWith(
          DriverProfileEvent value, $Res Function(DriverProfileEvent) _then) =
      _$DriverProfileEventCopyWithImpl;
  @useResult
  $Res call({int driverId});
}

/// @nodoc
class _$DriverProfileEventCopyWithImpl<$Res>
    implements $DriverProfileEventCopyWith<$Res> {
  _$DriverProfileEventCopyWithImpl(this._self, this._then);

  final DriverProfileEvent _self;
  final $Res Function(DriverProfileEvent) _then;

  /// Create a copy of DriverProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? driverId = null,
  }) {
    return _then(_self.copyWith(
      driverId: null == driverId
          ? _self.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class Started implements DriverProfileEvent {
  const Started(this.driverId);

  @override
  final int driverId;

  /// Create a copy of DriverProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StartedCopyWith<Started> get copyWith =>
      _$StartedCopyWithImpl<Started>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Started &&
            (identical(other.driverId, driverId) ||
                other.driverId == driverId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, driverId);

  @override
  String toString() {
    return 'DriverProfileEvent.started(driverId: $driverId)';
  }
}

/// @nodoc
abstract mixin class $StartedCopyWith<$Res>
    implements $DriverProfileEventCopyWith<$Res> {
  factory $StartedCopyWith(Started value, $Res Function(Started) _then) =
      _$StartedCopyWithImpl;
  @override
  @useResult
  $Res call({int driverId});
}

/// @nodoc
class _$StartedCopyWithImpl<$Res> implements $StartedCopyWith<$Res> {
  _$StartedCopyWithImpl(this._self, this._then);

  final Started _self;
  final $Res Function(Started) _then;

  /// Create a copy of DriverProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? driverId = null,
  }) {
    return _then(Started(
      null == driverId
          ? _self.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class Refresh implements DriverProfileEvent {
  const Refresh(this.driverId);

  @override
  final int driverId;

  /// Create a copy of DriverProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $RefreshCopyWith<Refresh> get copyWith =>
      _$RefreshCopyWithImpl<Refresh>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Refresh &&
            (identical(other.driverId, driverId) ||
                other.driverId == driverId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, driverId);

  @override
  String toString() {
    return 'DriverProfileEvent.refresh(driverId: $driverId)';
  }
}

/// @nodoc
abstract mixin class $RefreshCopyWith<$Res>
    implements $DriverProfileEventCopyWith<$Res> {
  factory $RefreshCopyWith(Refresh value, $Res Function(Refresh) _then) =
      _$RefreshCopyWithImpl;
  @override
  @useResult
  $Res call({int driverId});
}

/// @nodoc
class _$RefreshCopyWithImpl<$Res> implements $RefreshCopyWith<$Res> {
  _$RefreshCopyWithImpl(this._self, this._then);

  final Refresh _self;
  final $Res Function(Refresh) _then;

  /// Create a copy of DriverProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? driverId = null,
  }) {
    return _then(Refresh(
      null == driverId
          ? _self.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$DriverProfileState {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is DriverProfileState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverProfileState()';
  }
}

/// @nodoc
class $DriverProfileStateCopyWith<$Res> {
  $DriverProfileStateCopyWith(
      DriverProfileState _, $Res Function(DriverProfileState) __);
}

/// @nodoc

class Initial implements DriverProfileState {
  const Initial(this.driverId);

  final int driverId;

  /// Create a copy of DriverProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $InitialCopyWith<Initial> get copyWith =>
      _$InitialCopyWithImpl<Initial>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is Initial &&
            (identical(other.driverId, driverId) ||
                other.driverId == driverId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, driverId);

  @override
  String toString() {
    return 'DriverProfileState.initial(driverId: $driverId)';
  }
}

/// @nodoc
abstract mixin class $InitialCopyWith<$Res>
    implements $DriverProfileStateCopyWith<$Res> {
  factory $InitialCopyWith(Initial value, $Res Function(Initial) _then) =
      _$InitialCopyWithImpl;
  @useResult
  $Res call({int driverId});
}

/// @nodoc
class _$InitialCopyWithImpl<$Res> implements $InitialCopyWith<$Res> {
  _$InitialCopyWithImpl(this._self, this._then);

  final Initial _self;
  final $Res Function(Initial) _then;

  /// Create a copy of DriverProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? driverId = null,
  }) {
    return _then(Initial(
      null == driverId
          ? _self.driverId
          : driverId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class Loading implements DriverProfileState {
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
    return 'DriverProfileState.loading()';
  }
}

/// @nodoc

class Loaded implements DriverProfileState {
  const Loaded({required this.driver});

  final Driver driver;

  /// Create a copy of DriverProfileState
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
            (identical(other.driver, driver) || other.driver == driver));
  }

  @override
  int get hashCode => Object.hash(runtimeType, driver);

  @override
  String toString() {
    return 'DriverProfileState.loaded(driver: $driver)';
  }
}

/// @nodoc
abstract mixin class $LoadedCopyWith<$Res>
    implements $DriverProfileStateCopyWith<$Res> {
  factory $LoadedCopyWith(Loaded value, $Res Function(Loaded) _then) =
      _$LoadedCopyWithImpl;
  @useResult
  $Res call({Driver driver});

  $DriverCopyWith<$Res> get driver;
}

/// @nodoc
class _$LoadedCopyWithImpl<$Res> implements $LoadedCopyWith<$Res> {
  _$LoadedCopyWithImpl(this._self, this._then);

  final Loaded _self;
  final $Res Function(Loaded) _then;

  /// Create a copy of DriverProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? driver = null,
  }) {
    return _then(Loaded(
      driver: null == driver
          ? _self.driver
          : driver // ignore: cast_nullable_to_non_nullable
              as Driver,
    ));
  }

  /// Create a copy of DriverProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $DriverCopyWith<$Res> get driver {
    return $DriverCopyWith<$Res>(_self.driver, (value) {
      return _then(_self.copyWith(driver: value));
    });
  }
}

/// @nodoc

class Error implements DriverProfileState {
  const Error({required this.message});

  final String message;

  /// Create a copy of DriverProfileState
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
    return 'DriverProfileState.error(message: $message)';
  }
}

/// @nodoc
abstract mixin class $ErrorCopyWith<$Res>
    implements $DriverProfileStateCopyWith<$Res> {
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

  /// Create a copy of DriverProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? message = null,
  }) {
    return _then(Error(
      message: null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

// dart format on
