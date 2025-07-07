// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'home_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$HomeEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is HomeEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'HomeEvent()';
  }
}

/// @nodoc
class $HomeEventCopyWith<$Res> {
  $HomeEventCopyWith(HomeEvent _, $Res Function(HomeEvent) __);
}

/// @nodoc

class _FetchDashboardData implements HomeEvent {
  const _FetchDashboardData();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _FetchDashboardData);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'HomeEvent.fetchDashboardData()';
  }
}

/// @nodoc
mixin _$HomeState {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is HomeState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'HomeState()';
  }
}

/// @nodoc
class $HomeStateCopyWith<$Res> {
  $HomeStateCopyWith(HomeState _, $Res Function(HomeState) __);
}

/// @nodoc

class Initial implements HomeState {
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
    return 'HomeState.initial()';
  }
}

/// @nodoc

class Loading implements HomeState {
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
    return 'HomeState.loading()';
  }
}

/// @nodoc

class Loaded implements HomeState {
  const Loaded(
      {required this.driverName,
      required this.busId,
      required this.completedTrips,
      required this.rating,
      this.todayRide,
      this.upcomingRide});

  final String driverName;
  final String busId;
  final int completedTrips;
  final double rating;
  final Trip? todayRide;
  final Trip? upcomingRide;

  /// Create a copy of HomeState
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
            (identical(other.driverName, driverName) ||
                other.driverName == driverName) &&
            (identical(other.busId, busId) || other.busId == busId) &&
            (identical(other.completedTrips, completedTrips) ||
                other.completedTrips == completedTrips) &&
            (identical(other.rating, rating) || other.rating == rating) &&
            (identical(other.todayRide, todayRide) ||
                other.todayRide == todayRide) &&
            (identical(other.upcomingRide, upcomingRide) ||
                other.upcomingRide == upcomingRide));
  }

  @override
  int get hashCode => Object.hash(runtimeType, driverName, busId,
      completedTrips, rating, todayRide, upcomingRide);

  @override
  String toString() {
    return 'HomeState.loaded(driverName: $driverName, busId: $busId, completedTrips: $completedTrips, rating: $rating, todayRide: $todayRide, upcomingRide: $upcomingRide)';
  }
}

/// @nodoc
abstract mixin class $LoadedCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
  factory $LoadedCopyWith(Loaded value, $Res Function(Loaded) _then) =
      _$LoadedCopyWithImpl;
  @useResult
  $Res call(
      {String driverName,
      String busId,
      int completedTrips,
      double rating,
      Trip? todayRide,
      Trip? upcomingRide});

  $TripCopyWith<$Res>? get todayRide;
  $TripCopyWith<$Res>? get upcomingRide;
}

/// @nodoc
class _$LoadedCopyWithImpl<$Res> implements $LoadedCopyWith<$Res> {
  _$LoadedCopyWithImpl(this._self, this._then);

  final Loaded _self;
  final $Res Function(Loaded) _then;

  /// Create a copy of HomeState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? driverName = null,
    Object? busId = null,
    Object? completedTrips = null,
    Object? rating = null,
    Object? todayRide = freezed,
    Object? upcomingRide = freezed,
  }) {
    return _then(Loaded(
      driverName: null == driverName
          ? _self.driverName
          : driverName // ignore: cast_nullable_to_non_nullable
              as String,
      busId: null == busId
          ? _self.busId
          : busId // ignore: cast_nullable_to_non_nullable
              as String,
      completedTrips: null == completedTrips
          ? _self.completedTrips
          : completedTrips // ignore: cast_nullable_to_non_nullable
              as int,
      rating: null == rating
          ? _self.rating
          : rating // ignore: cast_nullable_to_non_nullable
              as double,
      todayRide: freezed == todayRide
          ? _self.todayRide
          : todayRide // ignore: cast_nullable_to_non_nullable
              as Trip?,
      upcomingRide: freezed == upcomingRide
          ? _self.upcomingRide
          : upcomingRide // ignore: cast_nullable_to_non_nullable
              as Trip?,
    ));
  }

  /// Create a copy of HomeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TripCopyWith<$Res>? get todayRide {
    if (_self.todayRide == null) {
      return null;
    }

    return $TripCopyWith<$Res>(_self.todayRide!, (value) {
      return _then(_self.copyWith(todayRide: value));
    });
  }

  /// Create a copy of HomeState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $TripCopyWith<$Res>? get upcomingRide {
    if (_self.upcomingRide == null) {
      return null;
    }

    return $TripCopyWith<$Res>(_self.upcomingRide!, (value) {
      return _then(_self.copyWith(upcomingRide: value));
    });
  }
}

/// @nodoc

class Error implements HomeState {
  const Error({required this.message});

  final String message;

  /// Create a copy of HomeState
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
    return 'HomeState.error(message: $message)';
  }
}

/// @nodoc
abstract mixin class $ErrorCopyWith<$Res> implements $HomeStateCopyWith<$Res> {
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

  /// Create a copy of HomeState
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
