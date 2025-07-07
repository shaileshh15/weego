// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_summary_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripSummaryEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is TripSummaryEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TripSummaryEvent()';
  }
}

/// @nodoc
class $TripSummaryEventCopyWith<$Res> {
  $TripSummaryEventCopyWith(
      TripSummaryEvent _, $Res Function(TripSummaryEvent) __);
}

/// @nodoc

class _FetchTrips implements TripSummaryEvent {
  const _FetchTrips();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _FetchTrips);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TripSummaryEvent.fetchTrips()';
  }
}

/// @nodoc

class _StartRide implements TripSummaryEvent {
  const _StartRide(this.tripId);

  final int tripId;

  /// Create a copy of TripSummaryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$StartRideCopyWith<_StartRide> get copyWith =>
      __$StartRideCopyWithImpl<_StartRide>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _StartRide &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId);

  @override
  String toString() {
    return 'TripSummaryEvent.startRide(tripId: $tripId)';
  }
}

/// @nodoc
abstract mixin class _$StartRideCopyWith<$Res>
    implements $TripSummaryEventCopyWith<$Res> {
  factory _$StartRideCopyWith(
          _StartRide value, $Res Function(_StartRide) _then) =
      __$StartRideCopyWithImpl;
  @useResult
  $Res call({int tripId});
}

/// @nodoc
class __$StartRideCopyWithImpl<$Res> implements _$StartRideCopyWith<$Res> {
  __$StartRideCopyWithImpl(this._self, this._then);

  final _StartRide _self;
  final $Res Function(_StartRide) _then;

  /// Create a copy of TripSummaryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tripId = null,
  }) {
    return _then(_StartRide(
      null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _ExpandTrip implements TripSummaryEvent {
  const _ExpandTrip(this.index);

  final int index;

  /// Create a copy of TripSummaryEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ExpandTripCopyWith<_ExpandTrip> get copyWith =>
      __$ExpandTripCopyWithImpl<_ExpandTrip>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ExpandTrip &&
            (identical(other.index, index) || other.index == index));
  }

  @override
  int get hashCode => Object.hash(runtimeType, index);

  @override
  String toString() {
    return 'TripSummaryEvent.expandTrip(index: $index)';
  }
}

/// @nodoc
abstract mixin class _$ExpandTripCopyWith<$Res>
    implements $TripSummaryEventCopyWith<$Res> {
  factory _$ExpandTripCopyWith(
          _ExpandTrip value, $Res Function(_ExpandTrip) _then) =
      __$ExpandTripCopyWithImpl;
  @useResult
  $Res call({int index});
}

/// @nodoc
class __$ExpandTripCopyWithImpl<$Res> implements _$ExpandTripCopyWith<$Res> {
  __$ExpandTripCopyWithImpl(this._self, this._then);

  final _ExpandTrip _self;
  final $Res Function(_ExpandTrip) _then;

  /// Create a copy of TripSummaryEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? index = null,
  }) {
    return _then(_ExpandTrip(
      null == index
          ? _self.index
          : index // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$TripSummaryState {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is TripSummaryState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TripSummaryState()';
  }
}

/// @nodoc
class $TripSummaryStateCopyWith<$Res> {
  $TripSummaryStateCopyWith(
      TripSummaryState _, $Res Function(TripSummaryState) __);
}

/// @nodoc

class Initial implements TripSummaryState {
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
    return 'TripSummaryState.initial()';
  }
}

/// @nodoc

class Loading implements TripSummaryState {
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
    return 'TripSummaryState.loading()';
  }
}

/// @nodoc

class Empty implements TripSummaryState {
  const Empty();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is Empty);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'TripSummaryState.empty()';
  }
}

/// @nodoc

class Loaded implements TripSummaryState {
  const Loaded(
      {required this.driverName,
      required this.busId,
      required final List<Trip> trips,
      required this.currentLocation,
      required this.expandedTripIndex})
      : _trips = trips;

  final String driverName;
  final String busId;
  final List<Trip> _trips;
  List<Trip> get trips {
    if (_trips is EqualUnmodifiableListView) return _trips;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_trips);
  }

  final LatLng currentLocation;
  final int expandedTripIndex;

  /// Create a copy of TripSummaryState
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
            const DeepCollectionEquality().equals(other._trips, _trips) &&
            (identical(other.currentLocation, currentLocation) ||
                other.currentLocation == currentLocation) &&
            (identical(other.expandedTripIndex, expandedTripIndex) ||
                other.expandedTripIndex == expandedTripIndex));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      driverName,
      busId,
      const DeepCollectionEquality().hash(_trips),
      currentLocation,
      expandedTripIndex);

  @override
  String toString() {
    return 'TripSummaryState.loaded(driverName: $driverName, busId: $busId, trips: $trips, currentLocation: $currentLocation, expandedTripIndex: $expandedTripIndex)';
  }
}

/// @nodoc
abstract mixin class $LoadedCopyWith<$Res>
    implements $TripSummaryStateCopyWith<$Res> {
  factory $LoadedCopyWith(Loaded value, $Res Function(Loaded) _then) =
      _$LoadedCopyWithImpl;
  @useResult
  $Res call(
      {String driverName,
      String busId,
      List<Trip> trips,
      LatLng currentLocation,
      int expandedTripIndex});
}

/// @nodoc
class _$LoadedCopyWithImpl<$Res> implements $LoadedCopyWith<$Res> {
  _$LoadedCopyWithImpl(this._self, this._then);

  final Loaded _self;
  final $Res Function(Loaded) _then;

  /// Create a copy of TripSummaryState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? driverName = null,
    Object? busId = null,
    Object? trips = null,
    Object? currentLocation = null,
    Object? expandedTripIndex = null,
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
      trips: null == trips
          ? _self._trips
          : trips // ignore: cast_nullable_to_non_nullable
              as List<Trip>,
      currentLocation: null == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as LatLng,
      expandedTripIndex: null == expandedTripIndex
          ? _self.expandedTripIndex
          : expandedTripIndex // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class Error implements TripSummaryState {
  const Error(this.message);

  final String message;

  /// Create a copy of TripSummaryState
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
    return 'TripSummaryState.error(message: $message)';
  }
}

/// @nodoc
abstract mixin class $ErrorCopyWith<$Res>
    implements $TripSummaryStateCopyWith<$Res> {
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

  /// Create a copy of TripSummaryState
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
