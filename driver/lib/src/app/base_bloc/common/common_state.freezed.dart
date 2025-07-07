// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'common_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CommonState {
  AppExceptionWrapper? get appExceptionWrapper;
  int get loadingCount;
  bool get isLoading;

  /// Create a copy of CommonState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $CommonStateCopyWith<CommonState> get copyWith =>
      _$CommonStateCopyWithImpl<CommonState>(this as CommonState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is CommonState &&
            (identical(other.appExceptionWrapper, appExceptionWrapper) ||
                other.appExceptionWrapper == appExceptionWrapper) &&
            (identical(other.loadingCount, loadingCount) ||
                other.loadingCount == loadingCount) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, appExceptionWrapper, loadingCount, isLoading);

  @override
  String toString() {
    return 'CommonState(appExceptionWrapper: $appExceptionWrapper, loadingCount: $loadingCount, isLoading: $isLoading)';
  }
}

/// @nodoc
abstract mixin class $CommonStateCopyWith<$Res> {
  factory $CommonStateCopyWith(
          CommonState value, $Res Function(CommonState) _then) =
      _$CommonStateCopyWithImpl;
  @useResult
  $Res call(
      {AppExceptionWrapper? appExceptionWrapper,
      int loadingCount,
      bool isLoading});
}

/// @nodoc
class _$CommonStateCopyWithImpl<$Res> implements $CommonStateCopyWith<$Res> {
  _$CommonStateCopyWithImpl(this._self, this._then);

  final CommonState _self;
  final $Res Function(CommonState) _then;

  /// Create a copy of CommonState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? appExceptionWrapper = freezed,
    Object? loadingCount = null,
    Object? isLoading = null,
  }) {
    return _then(_self.copyWith(
      appExceptionWrapper: freezed == appExceptionWrapper
          ? _self.appExceptionWrapper
          : appExceptionWrapper // ignore: cast_nullable_to_non_nullable
              as AppExceptionWrapper?,
      loadingCount: null == loadingCount
          ? _self.loadingCount
          : loadingCount // ignore: cast_nullable_to_non_nullable
              as int,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _CommonState extends CommonState {
  const _CommonState(
      {this.appExceptionWrapper, this.loadingCount = 0, this.isLoading = false})
      : super._();

  @override
  final AppExceptionWrapper? appExceptionWrapper;
  @override
  @JsonKey()
  final int loadingCount;
  @override
  @JsonKey()
  final bool isLoading;

  /// Create a copy of CommonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$CommonStateCopyWith<_CommonState> get copyWith =>
      __$CommonStateCopyWithImpl<_CommonState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _CommonState &&
            (identical(other.appExceptionWrapper, appExceptionWrapper) ||
                other.appExceptionWrapper == appExceptionWrapper) &&
            (identical(other.loadingCount, loadingCount) ||
                other.loadingCount == loadingCount) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading));
  }

  @override
  int get hashCode =>
      Object.hash(runtimeType, appExceptionWrapper, loadingCount, isLoading);

  @override
  String toString() {
    return 'CommonState(appExceptionWrapper: $appExceptionWrapper, loadingCount: $loadingCount, isLoading: $isLoading)';
  }
}

/// @nodoc
abstract mixin class _$CommonStateCopyWith<$Res>
    implements $CommonStateCopyWith<$Res> {
  factory _$CommonStateCopyWith(
          _CommonState value, $Res Function(_CommonState) _then) =
      __$CommonStateCopyWithImpl;
  @override
  @useResult
  $Res call(
      {AppExceptionWrapper? appExceptionWrapper,
      int loadingCount,
      bool isLoading});
}

/// @nodoc
class __$CommonStateCopyWithImpl<$Res> implements _$CommonStateCopyWith<$Res> {
  __$CommonStateCopyWithImpl(this._self, this._then);

  final _CommonState _self;
  final $Res Function(_CommonState) _then;

  /// Create a copy of CommonState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? appExceptionWrapper = freezed,
    Object? loadingCount = null,
    Object? isLoading = null,
  }) {
    return _then(_CommonState(
      appExceptionWrapper: freezed == appExceptionWrapper
          ? _self.appExceptionWrapper
          : appExceptionWrapper // ignore: cast_nullable_to_non_nullable
              as AppExceptionWrapper?,
      loadingCount: null == loadingCount
          ? _self.loadingCount
          : loadingCount // ignore: cast_nullable_to_non_nullable
              as int,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

// dart format on
