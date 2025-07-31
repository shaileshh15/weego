// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'navigation_instruction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$NavigationInstruction {
  String get instruction;
  String get direction;
  double get distanceInMeters;
  Duration get timeToInstruction;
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
            (identical(other.maneuver, maneuver) ||
                other.maneuver == maneuver));
  }

  @override
  int get hashCode => Object.hash(runtimeType, instruction, direction,
      distanceInMeters, timeToInstruction, maneuver);

  @override
  String toString() {
    return 'NavigationInstruction(instruction: $instruction, direction: $direction, distanceInMeters: $distanceInMeters, timeToInstruction: $timeToInstruction, maneuver: $maneuver)';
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
            (identical(other.maneuver, maneuver) ||
                other.maneuver == maneuver));
  }

  @override
  int get hashCode => Object.hash(runtimeType, instruction, direction,
      distanceInMeters, timeToInstruction, maneuver);

  @override
  String toString() {
    return 'NavigationInstruction(instruction: $instruction, direction: $direction, distanceInMeters: $distanceInMeters, timeToInstruction: $timeToInstruction, maneuver: $maneuver)';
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
      maneuver: freezed == maneuver
          ? _self.maneuver
          : maneuver // ignore: cast_nullable_to_non_nullable
              as NavigationManeuver?,
    ));
  }
}

// dart format on
