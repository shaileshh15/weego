// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_event.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$IsLoggedInStatusChanged {
  bool get isLoggedIn;

  /// Create a copy of IsLoggedInStatusChanged
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $IsLoggedInStatusChangedCopyWith<IsLoggedInStatusChanged> get copyWith =>
      _$IsLoggedInStatusChangedCopyWithImpl<IsLoggedInStatusChanged>(
          this as IsLoggedInStatusChanged, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is IsLoggedInStatusChanged &&
            (identical(other.isLoggedIn, isLoggedIn) ||
                other.isLoggedIn == isLoggedIn));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoggedIn);

  @override
  String toString() {
    return 'IsLoggedInStatusChanged(isLoggedIn: $isLoggedIn)';
  }
}

/// @nodoc
abstract mixin class $IsLoggedInStatusChangedCopyWith<$Res> {
  factory $IsLoggedInStatusChangedCopyWith(IsLoggedInStatusChanged value,
          $Res Function(IsLoggedInStatusChanged) _then) =
      _$IsLoggedInStatusChangedCopyWithImpl;
  @useResult
  $Res call({bool isLoggedIn});
}

/// @nodoc
class _$IsLoggedInStatusChangedCopyWithImpl<$Res>
    implements $IsLoggedInStatusChangedCopyWith<$Res> {
  _$IsLoggedInStatusChangedCopyWithImpl(this._self, this._then);

  final IsLoggedInStatusChanged _self;
  final $Res Function(IsLoggedInStatusChanged) _then;

  /// Create a copy of IsLoggedInStatusChanged
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoggedIn = null,
  }) {
    return _then(_self.copyWith(
      isLoggedIn: null == isLoggedIn
          ? _self.isLoggedIn
          : isLoggedIn // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc

class _IsLoggedInStatusChanged extends IsLoggedInStatusChanged {
  const _IsLoggedInStatusChanged({required this.isLoggedIn}) : super._();

  @override
  final bool isLoggedIn;

  /// Create a copy of IsLoggedInStatusChanged
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$IsLoggedInStatusChangedCopyWith<_IsLoggedInStatusChanged> get copyWith =>
      __$IsLoggedInStatusChangedCopyWithImpl<_IsLoggedInStatusChanged>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _IsLoggedInStatusChanged &&
            (identical(other.isLoggedIn, isLoggedIn) ||
                other.isLoggedIn == isLoggedIn));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isLoggedIn);

  @override
  String toString() {
    return 'IsLoggedInStatusChanged(isLoggedIn: $isLoggedIn)';
  }
}

/// @nodoc
abstract mixin class _$IsLoggedInStatusChangedCopyWith<$Res>
    implements $IsLoggedInStatusChangedCopyWith<$Res> {
  factory _$IsLoggedInStatusChangedCopyWith(_IsLoggedInStatusChanged value,
          $Res Function(_IsLoggedInStatusChanged) _then) =
      __$IsLoggedInStatusChangedCopyWithImpl;
  @override
  @useResult
  $Res call({bool isLoggedIn});
}

/// @nodoc
class __$IsLoggedInStatusChangedCopyWithImpl<$Res>
    implements _$IsLoggedInStatusChangedCopyWith<$Res> {
  __$IsLoggedInStatusChangedCopyWithImpl(this._self, this._then);

  final _IsLoggedInStatusChanged _self;
  final $Res Function(_IsLoggedInStatusChanged) _then;

  /// Create a copy of IsLoggedInStatusChanged
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isLoggedIn = null,
  }) {
    return _then(_IsLoggedInStatusChanged(
      isLoggedIn: null == isLoggedIn
          ? _self.isLoggedIn
          : isLoggedIn // ignore: cast_nullable_to_non_nullable
              as bool,
    ));
  }
}

/// @nodoc
mixin _$AppThemeChanged {
  bool get isDarkTheme;
  AppThemeType get appThemeType;

  /// Create a copy of AppThemeChanged
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AppThemeChangedCopyWith<AppThemeChanged> get copyWith =>
      _$AppThemeChangedCopyWithImpl<AppThemeChanged>(
          this as AppThemeChanged, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AppThemeChanged &&
            (identical(other.isDarkTheme, isDarkTheme) ||
                other.isDarkTheme == isDarkTheme) &&
            (identical(other.appThemeType, appThemeType) ||
                other.appThemeType == appThemeType));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isDarkTheme, appThemeType);

  @override
  String toString() {
    return 'AppThemeChanged(isDarkTheme: $isDarkTheme, appThemeType: $appThemeType)';
  }
}

/// @nodoc
abstract mixin class $AppThemeChangedCopyWith<$Res> {
  factory $AppThemeChangedCopyWith(
          AppThemeChanged value, $Res Function(AppThemeChanged) _then) =
      _$AppThemeChangedCopyWithImpl;
  @useResult
  $Res call({bool isDarkTheme, AppThemeType appThemeType});
}

/// @nodoc
class _$AppThemeChangedCopyWithImpl<$Res>
    implements $AppThemeChangedCopyWith<$Res> {
  _$AppThemeChangedCopyWithImpl(this._self, this._then);

  final AppThemeChanged _self;
  final $Res Function(AppThemeChanged) _then;

  /// Create a copy of AppThemeChanged
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isDarkTheme = null,
    Object? appThemeType = null,
  }) {
    return _then(_self.copyWith(
      isDarkTheme: null == isDarkTheme
          ? _self.isDarkTheme
          : isDarkTheme // ignore: cast_nullable_to_non_nullable
              as bool,
      appThemeType: null == appThemeType
          ? _self.appThemeType
          : appThemeType // ignore: cast_nullable_to_non_nullable
              as AppThemeType,
    ));
  }
}

/// @nodoc

class _AppThemeChanged extends AppThemeChanged {
  const _AppThemeChanged(
      {required this.isDarkTheme, required this.appThemeType})
      : super._();

  @override
  final bool isDarkTheme;
  @override
  final AppThemeType appThemeType;

  /// Create a copy of AppThemeChanged
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AppThemeChangedCopyWith<_AppThemeChanged> get copyWith =>
      __$AppThemeChangedCopyWithImpl<_AppThemeChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AppThemeChanged &&
            (identical(other.isDarkTheme, isDarkTheme) ||
                other.isDarkTheme == isDarkTheme) &&
            (identical(other.appThemeType, appThemeType) ||
                other.appThemeType == appThemeType));
  }

  @override
  int get hashCode => Object.hash(runtimeType, isDarkTheme, appThemeType);

  @override
  String toString() {
    return 'AppThemeChanged(isDarkTheme: $isDarkTheme, appThemeType: $appThemeType)';
  }
}

/// @nodoc
abstract mixin class _$AppThemeChangedCopyWith<$Res>
    implements $AppThemeChangedCopyWith<$Res> {
  factory _$AppThemeChangedCopyWith(
          _AppThemeChanged value, $Res Function(_AppThemeChanged) _then) =
      __$AppThemeChangedCopyWithImpl;
  @override
  @useResult
  $Res call({bool isDarkTheme, AppThemeType appThemeType});
}

/// @nodoc
class __$AppThemeChangedCopyWithImpl<$Res>
    implements _$AppThemeChangedCopyWith<$Res> {
  __$AppThemeChangedCopyWithImpl(this._self, this._then);

  final _AppThemeChanged _self;
  final $Res Function(_AppThemeChanged) _then;

  /// Create a copy of AppThemeChanged
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? isDarkTheme = null,
    Object? appThemeType = null,
  }) {
    return _then(_AppThemeChanged(
      isDarkTheme: null == isDarkTheme
          ? _self.isDarkTheme
          : isDarkTheme // ignore: cast_nullable_to_non_nullable
              as bool,
      appThemeType: null == appThemeType
          ? _self.appThemeType
          : appThemeType // ignore: cast_nullable_to_non_nullable
              as AppThemeType,
    ));
  }
}

/// @nodoc
mixin _$AppLanguageChanged {
  LanguageCode get languageCode;

  /// Create a copy of AppLanguageChanged
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AppLanguageChangedCopyWith<AppLanguageChanged> get copyWith =>
      _$AppLanguageChangedCopyWithImpl<AppLanguageChanged>(
          this as AppLanguageChanged, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AppLanguageChanged &&
            (identical(other.languageCode, languageCode) ||
                other.languageCode == languageCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, languageCode);

  @override
  String toString() {
    return 'AppLanguageChanged(languageCode: $languageCode)';
  }
}

/// @nodoc
abstract mixin class $AppLanguageChangedCopyWith<$Res> {
  factory $AppLanguageChangedCopyWith(
          AppLanguageChanged value, $Res Function(AppLanguageChanged) _then) =
      _$AppLanguageChangedCopyWithImpl;
  @useResult
  $Res call({LanguageCode languageCode});
}

/// @nodoc
class _$AppLanguageChangedCopyWithImpl<$Res>
    implements $AppLanguageChangedCopyWith<$Res> {
  _$AppLanguageChangedCopyWithImpl(this._self, this._then);

  final AppLanguageChanged _self;
  final $Res Function(AppLanguageChanged) _then;

  /// Create a copy of AppLanguageChanged
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? languageCode = null,
  }) {
    return _then(_self.copyWith(
      languageCode: null == languageCode
          ? _self.languageCode
          : languageCode // ignore: cast_nullable_to_non_nullable
              as LanguageCode,
    ));
  }
}

/// @nodoc

class _AppLanguageChanged extends AppLanguageChanged {
  const _AppLanguageChanged({required this.languageCode}) : super._();

  @override
  final LanguageCode languageCode;

  /// Create a copy of AppLanguageChanged
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AppLanguageChangedCopyWith<_AppLanguageChanged> get copyWith =>
      __$AppLanguageChangedCopyWithImpl<_AppLanguageChanged>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AppLanguageChanged &&
            (identical(other.languageCode, languageCode) ||
                other.languageCode == languageCode));
  }

  @override
  int get hashCode => Object.hash(runtimeType, languageCode);

  @override
  String toString() {
    return 'AppLanguageChanged(languageCode: $languageCode)';
  }
}

/// @nodoc
abstract mixin class _$AppLanguageChangedCopyWith<$Res>
    implements $AppLanguageChangedCopyWith<$Res> {
  factory _$AppLanguageChangedCopyWith(
          _AppLanguageChanged value, $Res Function(_AppLanguageChanged) _then) =
      __$AppLanguageChangedCopyWithImpl;
  @override
  @useResult
  $Res call({LanguageCode languageCode});
}

/// @nodoc
class __$AppLanguageChangedCopyWithImpl<$Res>
    implements _$AppLanguageChangedCopyWith<$Res> {
  __$AppLanguageChangedCopyWithImpl(this._self, this._then);

  final _AppLanguageChanged _self;
  final $Res Function(_AppLanguageChanged) _then;

  /// Create a copy of AppLanguageChanged
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? languageCode = null,
  }) {
    return _then(_AppLanguageChanged(
      languageCode: null == languageCode
          ? _self.languageCode
          : languageCode // ignore: cast_nullable_to_non_nullable
              as LanguageCode,
    ));
  }
}

/// @nodoc
mixin _$AppInitiated {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is AppInitiated);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AppInitiated()';
  }
}

/// @nodoc
class $AppInitiatedCopyWith<$Res> {
  $AppInitiatedCopyWith(AppInitiated _, $Res Function(AppInitiated) __);
}

/// @nodoc

class _AppInitiated extends AppInitiated {
  const _AppInitiated() : super._();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _AppInitiated);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AppInitiated()';
  }
}

// dart format on
