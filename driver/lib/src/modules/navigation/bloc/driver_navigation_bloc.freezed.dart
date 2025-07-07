// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'driver_navigation_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DriverNavigationEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is DriverNavigationEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationEvent()';
  }
}

/// @nodoc
class $DriverNavigationEventCopyWith<$Res> {
  $DriverNavigationEventCopyWith(
      DriverNavigationEvent _, $Res Function(DriverNavigationEvent) __);
}

/// @nodoc

class _InitializeNavigation implements DriverNavigationEvent {
  const _InitializeNavigation(this.tripId);

  final int tripId;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InitializeNavigationCopyWith<_InitializeNavigation> get copyWith =>
      __$InitializeNavigationCopyWithImpl<_InitializeNavigation>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _InitializeNavigation &&
            (identical(other.tripId, tripId) || other.tripId == tripId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, tripId);

  @override
  String toString() {
    return 'DriverNavigationEvent.initializeNavigation(tripId: $tripId)';
  }
}

/// @nodoc
abstract mixin class _$InitializeNavigationCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$InitializeNavigationCopyWith(_InitializeNavigation value,
          $Res Function(_InitializeNavigation) _then) =
      __$InitializeNavigationCopyWithImpl;
  @useResult
  $Res call({int tripId});
}

/// @nodoc
class __$InitializeNavigationCopyWithImpl<$Res>
    implements _$InitializeNavigationCopyWith<$Res> {
  __$InitializeNavigationCopyWithImpl(this._self, this._then);

  final _InitializeNavigation _self;
  final $Res Function(_InitializeNavigation) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? tripId = null,
  }) {
    return _then(_InitializeNavigation(
      null == tripId
          ? _self.tripId
          : tripId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _StartTrip implements DriverNavigationEvent {
  const _StartTrip();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _StartTrip);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationEvent.startTrip()';
  }
}

/// @nodoc

class _EndTrip implements DriverNavigationEvent {
  const _EndTrip(this.shouldEndTrip);

  final bool shouldEndTrip;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$EndTripCopyWith<_EndTrip> get copyWith =>
      __$EndTripCopyWithImpl<_EndTrip>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _EndTrip &&
            (identical(other.shouldEndTrip, shouldEndTrip) ||
                other.shouldEndTrip == shouldEndTrip));
  }

  @override
  int get hashCode => Object.hash(runtimeType, shouldEndTrip);

  @override
  String toString() {
    return 'DriverNavigationEvent.endTrip(shouldEndTrip: $shouldEndTrip)';
  }
}

/// @nodoc
abstract mixin class _$EndTripCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$EndTripCopyWith(_EndTrip value, $Res Function(_EndTrip) _then) =
      __$EndTripCopyWithImpl;
  @useResult
  $Res call({bool shouldEndTrip});
}

/// @nodoc
class __$EndTripCopyWithImpl<$Res> implements _$EndTripCopyWith<$Res> {
  __$EndTripCopyWithImpl(this._self, this._then);

  final _EndTrip _self;
  final $Res Function(_EndTrip) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? shouldEndTrip = null,
  }) {
    return _then(_EndTrip(
      null == shouldEndTrip
          ? _self.shouldEndTrip
          : shouldEndTrip // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _LocationUpdated implements DriverNavigationEvent {
  const _LocationUpdated(this.location);

  final Location location;

  /// Create a copy of DriverNavigationEvent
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
    return 'DriverNavigationEvent.locationUpdated(location: $location)';
  }
}

/// @nodoc
abstract mixin class _$LocationUpdatedCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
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

  /// Create a copy of DriverNavigationEvent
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

  /// Create a copy of DriverNavigationEvent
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

class _MarkStopAsCompleted implements DriverNavigationEvent {
  const _MarkStopAsCompleted(this.stopId);

  final int stopId;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$MarkStopAsCompletedCopyWith<_MarkStopAsCompleted> get copyWith =>
      __$MarkStopAsCompletedCopyWithImpl<_MarkStopAsCompleted>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _MarkStopAsCompleted &&
            (identical(other.stopId, stopId) || other.stopId == stopId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, stopId);

  @override
  String toString() {
    return 'DriverNavigationEvent.markStopAsCompleted(stopId: $stopId)';
  }
}

/// @nodoc
abstract mixin class _$MarkStopAsCompletedCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$MarkStopAsCompletedCopyWith(_MarkStopAsCompleted value,
          $Res Function(_MarkStopAsCompleted) _then) =
      __$MarkStopAsCompletedCopyWithImpl;
  @useResult
  $Res call({int stopId});
}

/// @nodoc
class __$MarkStopAsCompletedCopyWithImpl<$Res>
    implements _$MarkStopAsCompletedCopyWith<$Res> {
  __$MarkStopAsCompletedCopyWithImpl(this._self, this._then);

  final _MarkStopAsCompleted _self;
  final $Res Function(_MarkStopAsCompleted) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? stopId = null,
  }) {
    return _then(_MarkStopAsCompleted(
      null == stopId
          ? _self.stopId
          : stopId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _ProceedToNextStop implements DriverNavigationEvent {
  const _ProceedToNextStop();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ProceedToNextStop);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationEvent.proceedToNextStop()';
  }
}

/// @nodoc

class _CalculateRoute implements DriverNavigationEvent {
  const _CalculateRoute({required this.origin, required this.destination});

  final Location origin;
  final Location destination;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CalculateRouteCopyWith<_CalculateRoute> get copyWith =>
      __$CalculateRouteCopyWithImpl<_CalculateRoute>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CalculateRoute &&
            (identical(other.origin, origin) || other.origin == origin) &&
            (identical(other.destination, destination) ||
                other.destination == destination));
  }

  @override
  int get hashCode => Object.hash(runtimeType, origin, destination);

  @override
  String toString() {
    return 'DriverNavigationEvent.calculateRoute(origin: $origin, destination: $destination)';
  }
}

/// @nodoc
abstract mixin class _$CalculateRouteCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$CalculateRouteCopyWith(
          _CalculateRoute value, $Res Function(_CalculateRoute) _then) =
      __$CalculateRouteCopyWithImpl;
  @useResult
  $Res call({Location origin, Location destination});

  $LocationCopyWith<$Res> get origin;
  $LocationCopyWith<$Res> get destination;
}

/// @nodoc
class __$CalculateRouteCopyWithImpl<$Res>
    implements _$CalculateRouteCopyWith<$Res> {
  __$CalculateRouteCopyWithImpl(this._self, this._then);

  final _CalculateRoute _self;
  final $Res Function(_CalculateRoute) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? origin = null,
    Object? destination = null,
  }) {
    return _then(_CalculateRoute(
      origin: null == origin
          ? _self.origin
          : origin // ignore: cast_nullable_to_non_nullable
              as Location,
      destination: null == destination
          ? _self.destination
          : destination // ignore: cast_nullable_to_non_nullable
              as Location,
    ));
  }

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get origin {
    return $LocationCopyWith<$Res>(_self.origin, (value) {
      return _then(_self.copyWith(origin: value));
    });
  }

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get destination {
    return $LocationCopyWith<$Res>(_self.destination, (value) {
      return _then(_self.copyWith(destination: value));
    });
  }
}

/// @nodoc

class _NavigationInstructionUpdated implements DriverNavigationEvent {
  const _NavigationInstructionUpdated(
      final List<NavigationInstruction> instructions)
      : _instructions = instructions;

  final List<NavigationInstruction> _instructions;
  List<NavigationInstruction> get instructions {
    if (_instructions is EqualUnmodifiableListView) return _instructions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_instructions);
  }

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NavigationInstructionUpdatedCopyWith<_NavigationInstructionUpdated>
      get copyWith => __$NavigationInstructionUpdatedCopyWithImpl<
          _NavigationInstructionUpdated>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NavigationInstructionUpdated &&
            const DeepCollectionEquality()
                .equals(other._instructions, _instructions));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType, const DeepCollectionEquality().hash(_instructions));

  @override
  String toString() {
    return 'DriverNavigationEvent.navigationInstructionUpdated(instructions: $instructions)';
  }
}

/// @nodoc
abstract mixin class _$NavigationInstructionUpdatedCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$NavigationInstructionUpdatedCopyWith(
          _NavigationInstructionUpdated value,
          $Res Function(_NavigationInstructionUpdated) _then) =
      __$NavigationInstructionUpdatedCopyWithImpl;
  @useResult
  $Res call({List<NavigationInstruction> instructions});
}

/// @nodoc
class __$NavigationInstructionUpdatedCopyWithImpl<$Res>
    implements _$NavigationInstructionUpdatedCopyWith<$Res> {
  __$NavigationInstructionUpdatedCopyWithImpl(this._self, this._then);

  final _NavigationInstructionUpdated _self;
  final $Res Function(_NavigationInstructionUpdated) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? instructions = null,
  }) {
    return _then(_NavigationInstructionUpdated(
      null == instructions
          ? _self._instructions
          : instructions // ignore: cast_nullable_to_non_nullable
              as List<NavigationInstruction>,
    ));
  }
}

/// @nodoc

class _ShowStudentDetails implements DriverNavigationEvent {
  const _ShowStudentDetails();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ShowStudentDetails);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationEvent.showStudentDetails()';
  }
}

/// @nodoc

class _UpdateNavigationState implements DriverNavigationEvent {
  const _UpdateNavigationState({this.showStudentDetails});

  final bool? showStudentDetails;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdateNavigationStateCopyWith<_UpdateNavigationState> get copyWith =>
      __$UpdateNavigationStateCopyWithImpl<_UpdateNavigationState>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdateNavigationState &&
            (identical(other.showStudentDetails, showStudentDetails) ||
                other.showStudentDetails == showStudentDetails));
  }

  @override
  int get hashCode => Object.hash(runtimeType, showStudentDetails);

  @override
  String toString() {
    return 'DriverNavigationEvent.updateNavigationState(showStudentDetails: $showStudentDetails)';
  }
}

/// @nodoc
abstract mixin class _$UpdateNavigationStateCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$UpdateNavigationStateCopyWith(_UpdateNavigationState value,
          $Res Function(_UpdateNavigationState) _then) =
      __$UpdateNavigationStateCopyWithImpl;
  @useResult
  $Res call({bool? showStudentDetails});
}

/// @nodoc
class __$UpdateNavigationStateCopyWithImpl<$Res>
    implements _$UpdateNavigationStateCopyWith<$Res> {
  __$UpdateNavigationStateCopyWithImpl(this._self, this._then);

  final _UpdateNavigationState _self;
  final $Res Function(_UpdateNavigationState) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? showStudentDetails = freezed,
  }) {
    return _then(_UpdateNavigationState(
      showStudentDetails: freezed == showStudentDetails
          ? _self.showStudentDetails
          : showStudentDetails // ignore: cast_nullable_to_non_nullable
              as bool?,
    ));
  }
}

/// @nodoc

class _ErrorOccurred implements DriverNavigationEvent {
  const _ErrorOccurred(this.message);

  final String message;

  /// Create a copy of DriverNavigationEvent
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
    return 'DriverNavigationEvent.errorOccurred(message: $message)';
  }
}

/// @nodoc
abstract mixin class _$ErrorOccurredCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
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

  /// Create a copy of DriverNavigationEvent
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

class _PauseTrip implements DriverNavigationEvent {
  const _PauseTrip();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _PauseTrip);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationEvent.pauseTrip()';
  }
}

/// @nodoc

class _ResumeTrip implements DriverNavigationEvent {
  const _ResumeTrip();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ResumeTrip);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationEvent.resumeTrip()';
  }
}

/// @nodoc

class _ConfirmEndTrip implements DriverNavigationEvent {
  const _ConfirmEndTrip();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _ConfirmEndTrip);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationEvent.confirmEndTrip()';
  }
}

/// @nodoc

class _Reroute implements DriverNavigationEvent {
  const _Reroute({required this.currentLocation, required this.destination});

  final Location currentLocation;
  final Location destination;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$RerouteCopyWith<_Reroute> get copyWith =>
      __$RerouteCopyWithImpl<_Reroute>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Reroute &&
            (identical(other.currentLocation, currentLocation) ||
                other.currentLocation == currentLocation) &&
            (identical(other.destination, destination) ||
                other.destination == destination));
  }

  @override
  int get hashCode => Object.hash(runtimeType, currentLocation, destination);

  @override
  String toString() {
    return 'DriverNavigationEvent.reroute(currentLocation: $currentLocation, destination: $destination)';
  }
}

/// @nodoc
abstract mixin class _$RerouteCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$RerouteCopyWith(_Reroute value, $Res Function(_Reroute) _then) =
      __$RerouteCopyWithImpl;
  @useResult
  $Res call({Location currentLocation, Location destination});

  $LocationCopyWith<$Res> get currentLocation;
  $LocationCopyWith<$Res> get destination;
}

/// @nodoc
class __$RerouteCopyWithImpl<$Res> implements _$RerouteCopyWith<$Res> {
  __$RerouteCopyWithImpl(this._self, this._then);

  final _Reroute _self;
  final $Res Function(_Reroute) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? currentLocation = null,
    Object? destination = null,
  }) {
    return _then(_Reroute(
      currentLocation: null == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location,
      destination: null == destination
          ? _self.destination
          : destination // ignore: cast_nullable_to_non_nullable
              as Location,
    ));
  }

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get currentLocation {
    return $LocationCopyWith<$Res>(_self.currentLocation, (value) {
      return _then(_self.copyWith(currentLocation: value));
    });
  }

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get destination {
    return $LocationCopyWith<$Res>(_self.destination, (value) {
      return _then(_self.copyWith(destination: value));
    });
  }
}

/// @nodoc

class _VoiceInstructionRequested implements DriverNavigationEvent {
  const _VoiceInstructionRequested();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _VoiceInstructionRequested);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationEvent.voiceInstructionRequested()';
  }
}

/// @nodoc

class _UpdateStudentStatus implements DriverNavigationEvent {
  const _UpdateStudentStatus(
      {required this.studentId, required this.status, required this.stopId});

  final int studentId;
  final String status;
  final int stopId;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$UpdateStudentStatusCopyWith<_UpdateStudentStatus> get copyWith =>
      __$UpdateStudentStatusCopyWithImpl<_UpdateStudentStatus>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _UpdateStudentStatus &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.stopId, stopId) || other.stopId == stopId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId, status, stopId);

  @override
  String toString() {
    return 'DriverNavigationEvent.updateStudentStatus(studentId: $studentId, status: $status, stopId: $stopId)';
  }
}

/// @nodoc
abstract mixin class _$UpdateStudentStatusCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$UpdateStudentStatusCopyWith(_UpdateStudentStatus value,
          $Res Function(_UpdateStudentStatus) _then) =
      __$UpdateStudentStatusCopyWithImpl;
  @useResult
  $Res call({int studentId, String status, int stopId});
}

/// @nodoc
class __$UpdateStudentStatusCopyWithImpl<$Res>
    implements _$UpdateStudentStatusCopyWith<$Res> {
  __$UpdateStudentStatusCopyWithImpl(this._self, this._then);

  final _UpdateStudentStatus _self;
  final $Res Function(_UpdateStudentStatus) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentId = null,
    Object? status = null,
    Object? stopId = null,
  }) {
    return _then(_UpdateStudentStatus(
      studentId: null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _self.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      stopId: null == stopId
          ? _self.stopId
          : stopId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _OffRouteDetected implements DriverNavigationEvent {
  const _OffRouteDetected(
      {required this.currentLocation, required this.intendedDestination});

  final Location currentLocation;
  final Location intendedDestination;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$OffRouteDetectedCopyWith<_OffRouteDetected> get copyWith =>
      __$OffRouteDetectedCopyWithImpl<_OffRouteDetected>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _OffRouteDetected &&
            (identical(other.currentLocation, currentLocation) ||
                other.currentLocation == currentLocation) &&
            (identical(other.intendedDestination, intendedDestination) ||
                other.intendedDestination == intendedDestination));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, currentLocation, intendedDestination);

  @override
  String toString() {
    return 'DriverNavigationEvent.offRouteDetected(currentLocation: $currentLocation, intendedDestination: $intendedDestination)';
  }
}

/// @nodoc
abstract mixin class _$OffRouteDetectedCopyWith<$Res>
    implements $DriverNavigationEventCopyWith<$Res> {
  factory _$OffRouteDetectedCopyWith(
          _OffRouteDetected value, $Res Function(_OffRouteDetected) _then) =
      __$OffRouteDetectedCopyWithImpl;
  @useResult
  $Res call({Location currentLocation, Location intendedDestination});

  $LocationCopyWith<$Res> get currentLocation;
  $LocationCopyWith<$Res> get intendedDestination;
}

/// @nodoc
class __$OffRouteDetectedCopyWithImpl<$Res>
    implements _$OffRouteDetectedCopyWith<$Res> {
  __$OffRouteDetectedCopyWithImpl(this._self, this._then);

  final _OffRouteDetected _self;
  final $Res Function(_OffRouteDetected) _then;

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? currentLocation = null,
    Object? intendedDestination = null,
  }) {
    return _then(_OffRouteDetected(
      currentLocation: null == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location,
      intendedDestination: null == intendedDestination
          ? _self.intendedDestination
          : intendedDestination // ignore: cast_nullable_to_non_nullable
              as Location,
    ));
  }

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get currentLocation {
    return $LocationCopyWith<$Res>(_self.currentLocation, (value) {
      return _then(_self.copyWith(currentLocation: value));
    });
  }

  /// Create a copy of DriverNavigationEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $LocationCopyWith<$Res> get intendedDestination {
    return $LocationCopyWith<$Res>(_self.intendedDestination, (value) {
      return _then(_self.copyWith(intendedDestination: value));
    });
  }
}

/// @nodoc
mixin _$DriverNavigationState {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is DriverNavigationState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'DriverNavigationState()';
  }
}

/// @nodoc
class $DriverNavigationStateCopyWith<$Res> {
  $DriverNavigationStateCopyWith(
      DriverNavigationState _, $Res Function(DriverNavigationState) __);
}

/// @nodoc

class Initial implements DriverNavigationState {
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
    return 'DriverNavigationState.initial()';
  }
}

/// @nodoc

class Loading implements DriverNavigationState {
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
    return 'DriverNavigationState.loading()';
  }
}

/// @nodoc

class Loaded implements DriverNavigationState {
  const Loaded(
      {required this.rideDetail,
      required this.currentLocation,
      required this.currentStopIndex,
      required final List<RideStudent> studentsAtCurrentStop,
      required final List<gmaps.LatLng> polylinePoints,
      required final List<NavigationInstruction> navigationInstructions,
      required this.timeToNextStop,
      required this.distanceToNextStop,
      this.isNavigationActive = false,
      this.isStartingTrip = false,
      this.hasArrivedAtCurrentStop = false,
      this.showStudentDetails = false,
      final List<int> completedStopIds = const [],
      this.isPaused = false,
      this.isOffRoute = false,
      this.isRerouting = false,
      this.showEndTripConfirmation = false,
      this.navigationMode = NavigationMode.standard,
      this.currentInstruction,
      this.nextStopName,
      this.rerouteReason,
      this.studentsToPickup,
      this.studentsToDropoff,
      this.speedKmh,
      this.estimatedArrivalTime})
      : _studentsAtCurrentStop = studentsAtCurrentStop,
        _polylinePoints = polylinePoints,
        _navigationInstructions = navigationInstructions,
        _completedStopIds = completedStopIds;

  final RideDetail rideDetail;
  final Location? currentLocation;
  final int currentStopIndex;
  final List<RideStudent> _studentsAtCurrentStop;
  List<RideStudent> get studentsAtCurrentStop {
    if (_studentsAtCurrentStop is EqualUnmodifiableListView)
      return _studentsAtCurrentStop;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_studentsAtCurrentStop);
  }

  final List<gmaps.LatLng> _polylinePoints;
  List<gmaps.LatLng> get polylinePoints {
    if (_polylinePoints is EqualUnmodifiableListView) return _polylinePoints;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_polylinePoints);
  }

  final List<NavigationInstruction> _navigationInstructions;
  List<NavigationInstruction> get navigationInstructions {
    if (_navigationInstructions is EqualUnmodifiableListView)
      return _navigationInstructions;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_navigationInstructions);
  }

  final Duration? timeToNextStop;
  final double? distanceToNextStop;
  @JsonKey()
  final bool isNavigationActive;
  @JsonKey()
  final bool isStartingTrip;
  @JsonKey()
  final bool hasArrivedAtCurrentStop;
  @JsonKey()
  final bool showStudentDetails;
  final List<int> _completedStopIds;
  @JsonKey()
  List<int> get completedStopIds {
    if (_completedStopIds is EqualUnmodifiableListView)
      return _completedStopIds;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_completedStopIds);
  }

  @JsonKey()
  final bool isPaused;
  @JsonKey()
  final bool isOffRoute;
  @JsonKey()
  final bool isRerouting;
  @JsonKey()
  final bool showEndTripConfirmation;
  @JsonKey()
  final NavigationMode navigationMode;
  final NavigationInstruction? currentInstruction;
  final String? nextStopName;
  final String? rerouteReason;
  final int? studentsToPickup;
  final int? studentsToDropoff;
  final double? speedKmh;
  final String? estimatedArrivalTime;

  /// Create a copy of DriverNavigationState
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
            (identical(other.currentStopIndex, currentStopIndex) ||
                other.currentStopIndex == currentStopIndex) &&
            const DeepCollectionEquality()
                .equals(other._studentsAtCurrentStop, _studentsAtCurrentStop) &&
            const DeepCollectionEquality()
                .equals(other._polylinePoints, _polylinePoints) &&
            const DeepCollectionEquality().equals(
                other._navigationInstructions, _navigationInstructions) &&
            (identical(other.timeToNextStop, timeToNextStop) ||
                other.timeToNextStop == timeToNextStop) &&
            (identical(other.distanceToNextStop, distanceToNextStop) ||
                other.distanceToNextStop == distanceToNextStop) &&
            (identical(other.isNavigationActive, isNavigationActive) ||
                other.isNavigationActive == isNavigationActive) &&
            (identical(other.isStartingTrip, isStartingTrip) ||
                other.isStartingTrip == isStartingTrip) &&
            (identical(
                    other.hasArrivedAtCurrentStop, hasArrivedAtCurrentStop) ||
                other.hasArrivedAtCurrentStop == hasArrivedAtCurrentStop) &&
            (identical(other.showStudentDetails, showStudentDetails) ||
                other.showStudentDetails == showStudentDetails) &&
            const DeepCollectionEquality()
                .equals(other._completedStopIds, _completedStopIds) &&
            (identical(other.isPaused, isPaused) ||
                other.isPaused == isPaused) &&
            (identical(other.isOffRoute, isOffRoute) ||
                other.isOffRoute == isOffRoute) &&
            (identical(other.isRerouting, isRerouting) ||
                other.isRerouting == isRerouting) &&
            (identical(
                    other.showEndTripConfirmation, showEndTripConfirmation) ||
                other.showEndTripConfirmation == showEndTripConfirmation) &&
            (identical(other.navigationMode, navigationMode) ||
                other.navigationMode == navigationMode) &&
            (identical(other.currentInstruction, currentInstruction) ||
                other.currentInstruction == currentInstruction) &&
            (identical(other.nextStopName, nextStopName) ||
                other.nextStopName == nextStopName) &&
            (identical(other.rerouteReason, rerouteReason) ||
                other.rerouteReason == rerouteReason) &&
            (identical(other.studentsToPickup, studentsToPickup) ||
                other.studentsToPickup == studentsToPickup) &&
            (identical(other.studentsToDropoff, studentsToDropoff) ||
                other.studentsToDropoff == studentsToDropoff) &&
            (identical(other.speedKmh, speedKmh) ||
                other.speedKmh == speedKmh) &&
            (identical(other.estimatedArrivalTime, estimatedArrivalTime) ||
                other.estimatedArrivalTime == estimatedArrivalTime));
  }

  @override
  int get hashCode => Object.hashAll([
        runtimeType,
        rideDetail,
        currentLocation,
        currentStopIndex,
        const DeepCollectionEquality().hash(_studentsAtCurrentStop),
        const DeepCollectionEquality().hash(_polylinePoints),
        const DeepCollectionEquality().hash(_navigationInstructions),
        timeToNextStop,
        distanceToNextStop,
        isNavigationActive,
        isStartingTrip,
        hasArrivedAtCurrentStop,
        showStudentDetails,
        const DeepCollectionEquality().hash(_completedStopIds),
        isPaused,
        isOffRoute,
        isRerouting,
        showEndTripConfirmation,
        navigationMode,
        currentInstruction,
        nextStopName,
        rerouteReason,
        studentsToPickup,
        studentsToDropoff,
        speedKmh,
        estimatedArrivalTime
      ]);

  @override
  String toString() {
    return 'DriverNavigationState.loaded(rideDetail: $rideDetail, currentLocation: $currentLocation, currentStopIndex: $currentStopIndex, studentsAtCurrentStop: $studentsAtCurrentStop, polylinePoints: $polylinePoints, navigationInstructions: $navigationInstructions, timeToNextStop: $timeToNextStop, distanceToNextStop: $distanceToNextStop, isNavigationActive: $isNavigationActive, isStartingTrip: $isStartingTrip, hasArrivedAtCurrentStop: $hasArrivedAtCurrentStop, showStudentDetails: $showStudentDetails, completedStopIds: $completedStopIds, isPaused: $isPaused, isOffRoute: $isOffRoute, isRerouting: $isRerouting, showEndTripConfirmation: $showEndTripConfirmation, navigationMode: $navigationMode, currentInstruction: $currentInstruction, nextStopName: $nextStopName, rerouteReason: $rerouteReason, studentsToPickup: $studentsToPickup, studentsToDropoff: $studentsToDropoff, speedKmh: $speedKmh, estimatedArrivalTime: $estimatedArrivalTime)';
  }
}

/// @nodoc
abstract mixin class $LoadedCopyWith<$Res>
    implements $DriverNavigationStateCopyWith<$Res> {
  factory $LoadedCopyWith(Loaded value, $Res Function(Loaded) _then) =
      _$LoadedCopyWithImpl;
  @useResult
  $Res call(
      {RideDetail rideDetail,
      Location? currentLocation,
      int currentStopIndex,
      List<RideStudent> studentsAtCurrentStop,
      List<gmaps.LatLng> polylinePoints,
      List<NavigationInstruction> navigationInstructions,
      Duration? timeToNextStop,
      double? distanceToNextStop,
      bool isNavigationActive,
      bool isStartingTrip,
      bool hasArrivedAtCurrentStop,
      bool showStudentDetails,
      List<int> completedStopIds,
      bool isPaused,
      bool isOffRoute,
      bool isRerouting,
      bool showEndTripConfirmation,
      NavigationMode navigationMode,
      NavigationInstruction? currentInstruction,
      String? nextStopName,
      String? rerouteReason,
      int? studentsToPickup,
      int? studentsToDropoff,
      double? speedKmh,
      String? estimatedArrivalTime});

  $RideDetailCopyWith<$Res> get rideDetail;
  $LocationCopyWith<$Res>? get currentLocation;
  $NavigationInstructionCopyWith<$Res>? get currentInstruction;
}

/// @nodoc
class _$LoadedCopyWithImpl<$Res> implements $LoadedCopyWith<$Res> {
  _$LoadedCopyWithImpl(this._self, this._then);

  final Loaded _self;
  final $Res Function(Loaded) _then;

  /// Create a copy of DriverNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? rideDetail = null,
    Object? currentLocation = freezed,
    Object? currentStopIndex = null,
    Object? studentsAtCurrentStop = null,
    Object? polylinePoints = null,
    Object? navigationInstructions = null,
    Object? timeToNextStop = freezed,
    Object? distanceToNextStop = freezed,
    Object? isNavigationActive = null,
    Object? isStartingTrip = null,
    Object? hasArrivedAtCurrentStop = null,
    Object? showStudentDetails = null,
    Object? completedStopIds = null,
    Object? isPaused = null,
    Object? isOffRoute = null,
    Object? isRerouting = null,
    Object? showEndTripConfirmation = null,
    Object? navigationMode = null,
    Object? currentInstruction = freezed,
    Object? nextStopName = freezed,
    Object? rerouteReason = freezed,
    Object? studentsToPickup = freezed,
    Object? studentsToDropoff = freezed,
    Object? speedKmh = freezed,
    Object? estimatedArrivalTime = freezed,
  }) {
    return _then(Loaded(
      rideDetail: null == rideDetail
          ? _self.rideDetail
          : rideDetail // ignore: cast_nullable_to_non_nullable
              as RideDetail,
      currentLocation: freezed == currentLocation
          ? _self.currentLocation
          : currentLocation // ignore: cast_nullable_to_non_nullable
              as Location?,
      currentStopIndex: null == currentStopIndex
          ? _self.currentStopIndex
          : currentStopIndex // ignore: cast_nullable_to_non_nullable
              as int,
      studentsAtCurrentStop: null == studentsAtCurrentStop
          ? _self._studentsAtCurrentStop
          : studentsAtCurrentStop // ignore: cast_nullable_to_non_nullable
              as List<RideStudent>,
      polylinePoints: null == polylinePoints
          ? _self._polylinePoints
          : polylinePoints // ignore: cast_nullable_to_non_nullable
              as List<gmaps.LatLng>,
      navigationInstructions: null == navigationInstructions
          ? _self._navigationInstructions
          : navigationInstructions // ignore: cast_nullable_to_non_nullable
              as List<NavigationInstruction>,
      timeToNextStop: freezed == timeToNextStop
          ? _self.timeToNextStop
          : timeToNextStop // ignore: cast_nullable_to_non_nullable
              as Duration?,
      distanceToNextStop: freezed == distanceToNextStop
          ? _self.distanceToNextStop
          : distanceToNextStop // ignore: cast_nullable_to_non_nullable
              as double?,
      isNavigationActive: null == isNavigationActive
          ? _self.isNavigationActive
          : isNavigationActive // ignore: cast_nullable_to_non_nullable
              as bool,
      isStartingTrip: null == isStartingTrip
          ? _self.isStartingTrip
          : isStartingTrip // ignore: cast_nullable_to_non_nullable
              as bool,
      hasArrivedAtCurrentStop: null == hasArrivedAtCurrentStop
          ? _self.hasArrivedAtCurrentStop
          : hasArrivedAtCurrentStop // ignore: cast_nullable_to_non_nullable
              as bool,
      showStudentDetails: null == showStudentDetails
          ? _self.showStudentDetails
          : showStudentDetails // ignore: cast_nullable_to_non_nullable
              as bool,
      completedStopIds: null == completedStopIds
          ? _self._completedStopIds
          : completedStopIds // ignore: cast_nullable_to_non_nullable
              as List<int>,
      isPaused: null == isPaused
          ? _self.isPaused
          : isPaused // ignore: cast_nullable_to_non_nullable
              as bool,
      isOffRoute: null == isOffRoute
          ? _self.isOffRoute
          : isOffRoute // ignore: cast_nullable_to_non_nullable
              as bool,
      isRerouting: null == isRerouting
          ? _self.isRerouting
          : isRerouting // ignore: cast_nullable_to_non_nullable
              as bool,
      showEndTripConfirmation: null == showEndTripConfirmation
          ? _self.showEndTripConfirmation
          : showEndTripConfirmation // ignore: cast_nullable_to_non_nullable
              as bool,
      navigationMode: null == navigationMode
          ? _self.navigationMode
          : navigationMode // ignore: cast_nullable_to_non_nullable
              as NavigationMode,
      currentInstruction: freezed == currentInstruction
          ? _self.currentInstruction
          : currentInstruction // ignore: cast_nullable_to_non_nullable
              as NavigationInstruction?,
      nextStopName: freezed == nextStopName
          ? _self.nextStopName
          : nextStopName // ignore: cast_nullable_to_non_nullable
              as String?,
      rerouteReason: freezed == rerouteReason
          ? _self.rerouteReason
          : rerouteReason // ignore: cast_nullable_to_non_nullable
              as String?,
      studentsToPickup: freezed == studentsToPickup
          ? _self.studentsToPickup
          : studentsToPickup // ignore: cast_nullable_to_non_nullable
              as int?,
      studentsToDropoff: freezed == studentsToDropoff
          ? _self.studentsToDropoff
          : studentsToDropoff // ignore: cast_nullable_to_non_nullable
              as int?,
      speedKmh: freezed == speedKmh
          ? _self.speedKmh
          : speedKmh // ignore: cast_nullable_to_non_nullable
              as double?,
      estimatedArrivalTime: freezed == estimatedArrivalTime
          ? _self.estimatedArrivalTime
          : estimatedArrivalTime // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }

  /// Create a copy of DriverNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $RideDetailCopyWith<$Res> get rideDetail {
    return $RideDetailCopyWith<$Res>(_self.rideDetail, (value) {
      return _then(_self.copyWith(rideDetail: value));
    });
  }

  /// Create a copy of DriverNavigationState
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

  /// Create a copy of DriverNavigationState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $NavigationInstructionCopyWith<$Res>? get currentInstruction {
    if (_self.currentInstruction == null) {
      return null;
    }

    return $NavigationInstructionCopyWith<$Res>(_self.currentInstruction!,
        (value) {
      return _then(_self.copyWith(currentInstruction: value));
    });
  }
}

/// @nodoc

class Error implements DriverNavigationState {
  const Error(this.message);

  final String message;

  /// Create a copy of DriverNavigationState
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
    return 'DriverNavigationState.error(message: $message)';
  }
}

/// @nodoc
abstract mixin class $ErrorCopyWith<$Res>
    implements $DriverNavigationStateCopyWith<$Res> {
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

  /// Create a copy of DriverNavigationState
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
mixin _$NavigationInstruction {
  String get instruction;
  String get direction;
  double get distanceInMeters;
  Duration get timeToInstruction;
  String? get iconUrl;
  NavigationManeuver? get maneuver;

  /// Create a copy of NavigationInstruction
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NavigationInstructionCopyWith<NavigationInstruction> get copyWith =>
      _$NavigationInstructionCopyWithImpl<NavigationInstruction>(
          this as NavigationInstruction, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NavigationInstruction &&
            (identical(other.instruction, instruction) ||
                other.instruction == instruction) &&
            (identical(other.direction, direction) ||
                other.direction == direction) &&
            (identical(other.distanceInMeters, distanceInMeters) ||
                other.distanceInMeters == distanceInMeters) &&
            (identical(other.timeToInstruction, timeToInstruction) ||
                other.timeToInstruction == timeToInstruction) &&
            (identical(other.iconUrl, iconUrl) || other.iconUrl == iconUrl) &&
            (identical(other.maneuver, maneuver) ||
                other.maneuver == maneuver));
  }

  @override
  int get hashCode => Object.hash(runtimeType, instruction, direction,
      distanceInMeters, timeToInstruction, iconUrl, maneuver);

  @override
  String toString() {
    return 'NavigationInstruction(instruction: $instruction, direction: $direction, distanceInMeters: $distanceInMeters, timeToInstruction: $timeToInstruction, iconUrl: $iconUrl, maneuver: $maneuver)';
  }
}

/// @nodoc
abstract mixin class $NavigationInstructionCopyWith<$Res> {
  factory $NavigationInstructionCopyWith(NavigationInstruction value,
          $Res Function(NavigationInstruction) _then) =
      _$NavigationInstructionCopyWithImpl;
  @useResult
  $Res call(
      {String instruction,
      String direction,
      double distanceInMeters,
      Duration timeToInstruction,
      String? iconUrl,
      NavigationManeuver? maneuver});
}

/// @nodoc
class _$NavigationInstructionCopyWithImpl<$Res>
    implements $NavigationInstructionCopyWith<$Res> {
  _$NavigationInstructionCopyWithImpl(this._self, this._then);

  final NavigationInstruction _self;
  final $Res Function(NavigationInstruction) _then;

  /// Create a copy of NavigationInstruction
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? instruction = null,
    Object? direction = null,
    Object? distanceInMeters = null,
    Object? timeToInstruction = null,
    Object? iconUrl = freezed,
    Object? maneuver = freezed,
  }) {
    return _then(_self.copyWith(
      instruction: null == instruction
          ? _self.instruction
          : instruction // ignore: cast_nullable_to_non_nullable
              as String,
      direction: null == direction
          ? _self.direction
          : direction // ignore: cast_nullable_to_non_nullable
              as String,
      distanceInMeters: null == distanceInMeters
          ? _self.distanceInMeters
          : distanceInMeters // ignore: cast_nullable_to_non_nullable
              as double,
      timeToInstruction: null == timeToInstruction
          ? _self.timeToInstruction
          : timeToInstruction // ignore: cast_nullable_to_non_nullable
              as Duration,
      iconUrl: freezed == iconUrl
          ? _self.iconUrl
          : iconUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      maneuver: freezed == maneuver
          ? _self.maneuver
          : maneuver // ignore: cast_nullable_to_non_nullable
              as NavigationManeuver?,
    ));
  }
}

/// @nodoc

class _NavigationInstruction implements NavigationInstruction {
  const _NavigationInstruction(
      {required this.instruction,
      required this.direction,
      required this.distanceInMeters,
      required this.timeToInstruction,
      this.iconUrl,
      this.maneuver});

  @override
  final String instruction;
  @override
  final String direction;
  @override
  final double distanceInMeters;
  @override
  final Duration timeToInstruction;
  @override
  final String? iconUrl;
  @override
  final NavigationManeuver? maneuver;

  /// Create a copy of NavigationInstruction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$NavigationInstructionCopyWith<_NavigationInstruction> get copyWith =>
      __$NavigationInstructionCopyWithImpl<_NavigationInstruction>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _NavigationInstruction &&
            (identical(other.instruction, instruction) ||
                other.instruction == instruction) &&
            (identical(other.direction, direction) ||
                other.direction == direction) &&
            (identical(other.distanceInMeters, distanceInMeters) ||
                other.distanceInMeters == distanceInMeters) &&
            (identical(other.timeToInstruction, timeToInstruction) ||
                other.timeToInstruction == timeToInstruction) &&
            (identical(other.iconUrl, iconUrl) || other.iconUrl == iconUrl) &&
            (identical(other.maneuver, maneuver) ||
                other.maneuver == maneuver));
  }

  @override
  int get hashCode => Object.hash(runtimeType, instruction, direction,
      distanceInMeters, timeToInstruction, iconUrl, maneuver);

  @override
  String toString() {
    return 'NavigationInstruction(instruction: $instruction, direction: $direction, distanceInMeters: $distanceInMeters, timeToInstruction: $timeToInstruction, iconUrl: $iconUrl, maneuver: $maneuver)';
  }
}

/// @nodoc
abstract mixin class _$NavigationInstructionCopyWith<$Res>
    implements $NavigationInstructionCopyWith<$Res> {
  factory _$NavigationInstructionCopyWith(_NavigationInstruction value,
          $Res Function(_NavigationInstruction) _then) =
      __$NavigationInstructionCopyWithImpl;
  @override
  @useResult
  $Res call(
      {String instruction,
      String direction,
      double distanceInMeters,
      Duration timeToInstruction,
      String? iconUrl,
      NavigationManeuver? maneuver});
}

/// @nodoc
class __$NavigationInstructionCopyWithImpl<$Res>
    implements _$NavigationInstructionCopyWith<$Res> {
  __$NavigationInstructionCopyWithImpl(this._self, this._then);

  final _NavigationInstruction _self;
  final $Res Function(_NavigationInstruction) _then;

  /// Create a copy of NavigationInstruction
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? instruction = null,
    Object? direction = null,
    Object? distanceInMeters = null,
    Object? timeToInstruction = null,
    Object? iconUrl = freezed,
    Object? maneuver = freezed,
  }) {
    return _then(_NavigationInstruction(
      instruction: null == instruction
          ? _self.instruction
          : instruction // ignore: cast_nullable_to_non_nullable
              as String,
      direction: null == direction
          ? _self.direction
          : direction // ignore: cast_nullable_to_non_nullable
              as String,
      distanceInMeters: null == distanceInMeters
          ? _self.distanceInMeters
          : distanceInMeters // ignore: cast_nullable_to_non_nullable
              as double,
      timeToInstruction: null == timeToInstruction
          ? _self.timeToInstruction
          : timeToInstruction // ignore: cast_nullable_to_non_nullable
              as Duration,
      iconUrl: freezed == iconUrl
          ? _self.iconUrl
          : iconUrl // ignore: cast_nullable_to_non_nullable
              as String?,
      maneuver: freezed == maneuver
          ? _self.maneuver
          : maneuver // ignore: cast_nullable_to_non_nullable
              as NavigationManeuver?,
    ));
  }
}

// dart format on
