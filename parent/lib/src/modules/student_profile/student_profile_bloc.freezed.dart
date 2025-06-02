// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_profile_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$StudentProfileEvent {
  int get studentId => throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId, StudentInfo? studentInfo)
        loadStudentProfile,
    required TResult Function(int studentId) sendAbsenceNotification,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId, StudentInfo? studentInfo)?
        loadStudentProfile,
    TResult? Function(int studentId)? sendAbsenceNotification,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId, StudentInfo? studentInfo)?
        loadStudentProfile,
    TResult Function(int studentId)? sendAbsenceNotification,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_LoadStudentProfile value) loadStudentProfile,
    required TResult Function(_SendAbsenceNotification value)
        sendAbsenceNotification,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_LoadStudentProfile value)? loadStudentProfile,
    TResult? Function(_SendAbsenceNotification value)? sendAbsenceNotification,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_LoadStudentProfile value)? loadStudentProfile,
    TResult Function(_SendAbsenceNotification value)? sendAbsenceNotification,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $StudentProfileEventCopyWith<StudentProfileEvent> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StudentProfileEventCopyWith<$Res> {
  factory $StudentProfileEventCopyWith(
          StudentProfileEvent value, $Res Function(StudentProfileEvent) then) =
      _$StudentProfileEventCopyWithImpl<$Res, StudentProfileEvent>;
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class _$StudentProfileEventCopyWithImpl<$Res, $Val extends StudentProfileEvent>
    implements $StudentProfileEventCopyWith<$Res> {
  _$StudentProfileEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
  }) {
    return _then(_value.copyWith(
      studentId: null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$LoadStudentProfileImplCopyWith<$Res>
    implements $StudentProfileEventCopyWith<$Res> {
  factory _$$LoadStudentProfileImplCopyWith(_$LoadStudentProfileImpl value,
          $Res Function(_$LoadStudentProfileImpl) then) =
      __$$LoadStudentProfileImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int studentId, StudentInfo? studentInfo});

  $StudentInfoCopyWith<$Res>? get studentInfo;
}

/// @nodoc
class __$$LoadStudentProfileImplCopyWithImpl<$Res>
    extends _$StudentProfileEventCopyWithImpl<$Res, _$LoadStudentProfileImpl>
    implements _$$LoadStudentProfileImplCopyWith<$Res> {
  __$$LoadStudentProfileImplCopyWithImpl(_$LoadStudentProfileImpl _value,
      $Res Function(_$LoadStudentProfileImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
    Object? studentInfo = freezed,
  }) {
    return _then(_$LoadStudentProfileImpl(
      null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
      freezed == studentInfo
          ? _value.studentInfo
          : studentInfo // ignore: cast_nullable_to_non_nullable
              as StudentInfo?,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res>? get studentInfo {
    if (_value.studentInfo == null) {
      return null;
    }

    return $StudentInfoCopyWith<$Res>(_value.studentInfo!, (value) {
      return _then(_value.copyWith(studentInfo: value));
    });
  }
}

/// @nodoc

class _$LoadStudentProfileImpl implements _LoadStudentProfile {
  const _$LoadStudentProfileImpl(this.studentId, this.studentInfo);

  @override
  final int studentId;
  @override
  final StudentInfo? studentInfo;

  @override
  String toString() {
    return 'StudentProfileEvent.loadStudentProfile(studentId: $studentId, studentInfo: $studentInfo)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadStudentProfileImpl &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.studentInfo, studentInfo) ||
                other.studentInfo == studentInfo));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId, studentInfo);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadStudentProfileImplCopyWith<_$LoadStudentProfileImpl> get copyWith =>
      __$$LoadStudentProfileImplCopyWithImpl<_$LoadStudentProfileImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId, StudentInfo? studentInfo)
        loadStudentProfile,
    required TResult Function(int studentId) sendAbsenceNotification,
  }) {
    return loadStudentProfile(studentId, studentInfo);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId, StudentInfo? studentInfo)?
        loadStudentProfile,
    TResult? Function(int studentId)? sendAbsenceNotification,
  }) {
    return loadStudentProfile?.call(studentId, studentInfo);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId, StudentInfo? studentInfo)?
        loadStudentProfile,
    TResult Function(int studentId)? sendAbsenceNotification,
    required TResult orElse(),
  }) {
    if (loadStudentProfile != null) {
      return loadStudentProfile(studentId, studentInfo);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_LoadStudentProfile value) loadStudentProfile,
    required TResult Function(_SendAbsenceNotification value)
        sendAbsenceNotification,
  }) {
    return loadStudentProfile(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_LoadStudentProfile value)? loadStudentProfile,
    TResult? Function(_SendAbsenceNotification value)? sendAbsenceNotification,
  }) {
    return loadStudentProfile?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_LoadStudentProfile value)? loadStudentProfile,
    TResult Function(_SendAbsenceNotification value)? sendAbsenceNotification,
    required TResult orElse(),
  }) {
    if (loadStudentProfile != null) {
      return loadStudentProfile(this);
    }
    return orElse();
  }
}

abstract class _LoadStudentProfile implements StudentProfileEvent {
  const factory _LoadStudentProfile(
          final int studentId, final StudentInfo? studentInfo) =
      _$LoadStudentProfileImpl;

  @override
  int get studentId;
  StudentInfo? get studentInfo;
  @override
  @JsonKey(ignore: true)
  _$$LoadStudentProfileImplCopyWith<_$LoadStudentProfileImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SendAbsenceNotificationImplCopyWith<$Res>
    implements $StudentProfileEventCopyWith<$Res> {
  factory _$$SendAbsenceNotificationImplCopyWith(
          _$SendAbsenceNotificationImpl value,
          $Res Function(_$SendAbsenceNotificationImpl) then) =
      __$$SendAbsenceNotificationImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class __$$SendAbsenceNotificationImplCopyWithImpl<$Res>
    extends _$StudentProfileEventCopyWithImpl<$Res,
        _$SendAbsenceNotificationImpl>
    implements _$$SendAbsenceNotificationImplCopyWith<$Res> {
  __$$SendAbsenceNotificationImplCopyWithImpl(
      _$SendAbsenceNotificationImpl _value,
      $Res Function(_$SendAbsenceNotificationImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
  }) {
    return _then(_$SendAbsenceNotificationImpl(
      null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$SendAbsenceNotificationImpl implements _SendAbsenceNotification {
  const _$SendAbsenceNotificationImpl(this.studentId);

  @override
  final int studentId;

  @override
  String toString() {
    return 'StudentProfileEvent.sendAbsenceNotification(studentId: $studentId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SendAbsenceNotificationImpl &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SendAbsenceNotificationImplCopyWith<_$SendAbsenceNotificationImpl>
      get copyWith => __$$SendAbsenceNotificationImplCopyWithImpl<
          _$SendAbsenceNotificationImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId, StudentInfo? studentInfo)
        loadStudentProfile,
    required TResult Function(int studentId) sendAbsenceNotification,
  }) {
    return sendAbsenceNotification(studentId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId, StudentInfo? studentInfo)?
        loadStudentProfile,
    TResult? Function(int studentId)? sendAbsenceNotification,
  }) {
    return sendAbsenceNotification?.call(studentId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId, StudentInfo? studentInfo)?
        loadStudentProfile,
    TResult Function(int studentId)? sendAbsenceNotification,
    required TResult orElse(),
  }) {
    if (sendAbsenceNotification != null) {
      return sendAbsenceNotification(studentId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_LoadStudentProfile value) loadStudentProfile,
    required TResult Function(_SendAbsenceNotification value)
        sendAbsenceNotification,
  }) {
    return sendAbsenceNotification(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_LoadStudentProfile value)? loadStudentProfile,
    TResult? Function(_SendAbsenceNotification value)? sendAbsenceNotification,
  }) {
    return sendAbsenceNotification?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_LoadStudentProfile value)? loadStudentProfile,
    TResult Function(_SendAbsenceNotification value)? sendAbsenceNotification,
    required TResult orElse(),
  }) {
    if (sendAbsenceNotification != null) {
      return sendAbsenceNotification(this);
    }
    return orElse();
  }
}

abstract class _SendAbsenceNotification implements StudentProfileEvent {
  const factory _SendAbsenceNotification(final int studentId) =
      _$SendAbsenceNotificationImpl;

  @override
  int get studentId;
  @override
  @JsonKey(ignore: true)
  _$$SendAbsenceNotificationImplCopyWith<_$SendAbsenceNotificationImpl>
      get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
mixin _$StudentProfileState {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(StudentInfo studentProfile) loaded,
    required TResult Function(String message) error,
    required TResult Function(StudentInfo studentProfile) sendingNotification,
    required TResult Function(StudentInfo studentProfile, String message)
        notificationSent,
    required TResult Function(StudentInfo studentProfile, String error)
        notificationError,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(StudentInfo studentProfile)? loaded,
    TResult? Function(String message)? error,
    TResult? Function(StudentInfo studentProfile)? sendingNotification,
    TResult? Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult? Function(StudentInfo studentProfile, String error)?
        notificationError,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(StudentInfo studentProfile)? loaded,
    TResult Function(String message)? error,
    TResult Function(StudentInfo studentProfile)? sendingNotification,
    TResult Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult Function(StudentInfo studentProfile, String error)?
        notificationError,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Error value) error,
    required TResult Function(_SendingNotification value) sendingNotification,
    required TResult Function(_NotificationSent value) notificationSent,
    required TResult Function(_NotificationError value) notificationError,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Error value)? error,
    TResult? Function(_SendingNotification value)? sendingNotification,
    TResult? Function(_NotificationSent value)? notificationSent,
    TResult? Function(_NotificationError value)? notificationError,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Error value)? error,
    TResult Function(_SendingNotification value)? sendingNotification,
    TResult Function(_NotificationSent value)? notificationSent,
    TResult Function(_NotificationError value)? notificationError,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $StudentProfileStateCopyWith<$Res> {
  factory $StudentProfileStateCopyWith(
          StudentProfileState value, $Res Function(StudentProfileState) then) =
      _$StudentProfileStateCopyWithImpl<$Res, StudentProfileState>;
}

/// @nodoc
class _$StudentProfileStateCopyWithImpl<$Res, $Val extends StudentProfileState>
    implements $StudentProfileStateCopyWith<$Res> {
  _$StudentProfileStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$InitialImplCopyWith<$Res> {
  factory _$$InitialImplCopyWith(
          _$InitialImpl value, $Res Function(_$InitialImpl) then) =
      __$$InitialImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$InitialImplCopyWithImpl<$Res>
    extends _$StudentProfileStateCopyWithImpl<$Res, _$InitialImpl>
    implements _$$InitialImplCopyWith<$Res> {
  __$$InitialImplCopyWithImpl(
      _$InitialImpl _value, $Res Function(_$InitialImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$InitialImpl implements _Initial {
  const _$InitialImpl();

  @override
  String toString() {
    return 'StudentProfileState.initial()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$InitialImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(StudentInfo studentProfile) loaded,
    required TResult Function(String message) error,
    required TResult Function(StudentInfo studentProfile) sendingNotification,
    required TResult Function(StudentInfo studentProfile, String message)
        notificationSent,
    required TResult Function(StudentInfo studentProfile, String error)
        notificationError,
  }) {
    return initial();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(StudentInfo studentProfile)? loaded,
    TResult? Function(String message)? error,
    TResult? Function(StudentInfo studentProfile)? sendingNotification,
    TResult? Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult? Function(StudentInfo studentProfile, String error)?
        notificationError,
  }) {
    return initial?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(StudentInfo studentProfile)? loaded,
    TResult Function(String message)? error,
    TResult Function(StudentInfo studentProfile)? sendingNotification,
    TResult Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult Function(StudentInfo studentProfile, String error)?
        notificationError,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Error value) error,
    required TResult Function(_SendingNotification value) sendingNotification,
    required TResult Function(_NotificationSent value) notificationSent,
    required TResult Function(_NotificationError value) notificationError,
  }) {
    return initial(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Error value)? error,
    TResult? Function(_SendingNotification value)? sendingNotification,
    TResult? Function(_NotificationSent value)? notificationSent,
    TResult? Function(_NotificationError value)? notificationError,
  }) {
    return initial?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Error value)? error,
    TResult Function(_SendingNotification value)? sendingNotification,
    TResult Function(_NotificationSent value)? notificationSent,
    TResult Function(_NotificationError value)? notificationError,
    required TResult orElse(),
  }) {
    if (initial != null) {
      return initial(this);
    }
    return orElse();
  }
}

abstract class _Initial implements StudentProfileState {
  const factory _Initial() = _$InitialImpl;
}

/// @nodoc
abstract class _$$LoadingImplCopyWith<$Res> {
  factory _$$LoadingImplCopyWith(
          _$LoadingImpl value, $Res Function(_$LoadingImpl) then) =
      __$$LoadingImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$LoadingImplCopyWithImpl<$Res>
    extends _$StudentProfileStateCopyWithImpl<$Res, _$LoadingImpl>
    implements _$$LoadingImplCopyWith<$Res> {
  __$$LoadingImplCopyWithImpl(
      _$LoadingImpl _value, $Res Function(_$LoadingImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$LoadingImpl implements _Loading {
  const _$LoadingImpl();

  @override
  String toString() {
    return 'StudentProfileState.loading()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$LoadingImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(StudentInfo studentProfile) loaded,
    required TResult Function(String message) error,
    required TResult Function(StudentInfo studentProfile) sendingNotification,
    required TResult Function(StudentInfo studentProfile, String message)
        notificationSent,
    required TResult Function(StudentInfo studentProfile, String error)
        notificationError,
  }) {
    return loading();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(StudentInfo studentProfile)? loaded,
    TResult? Function(String message)? error,
    TResult? Function(StudentInfo studentProfile)? sendingNotification,
    TResult? Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult? Function(StudentInfo studentProfile, String error)?
        notificationError,
  }) {
    return loading?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(StudentInfo studentProfile)? loaded,
    TResult Function(String message)? error,
    TResult Function(StudentInfo studentProfile)? sendingNotification,
    TResult Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult Function(StudentInfo studentProfile, String error)?
        notificationError,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Error value) error,
    required TResult Function(_SendingNotification value) sendingNotification,
    required TResult Function(_NotificationSent value) notificationSent,
    required TResult Function(_NotificationError value) notificationError,
  }) {
    return loading(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Error value)? error,
    TResult? Function(_SendingNotification value)? sendingNotification,
    TResult? Function(_NotificationSent value)? notificationSent,
    TResult? Function(_NotificationError value)? notificationError,
  }) {
    return loading?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Error value)? error,
    TResult Function(_SendingNotification value)? sendingNotification,
    TResult Function(_NotificationSent value)? notificationSent,
    TResult Function(_NotificationError value)? notificationError,
    required TResult orElse(),
  }) {
    if (loading != null) {
      return loading(this);
    }
    return orElse();
  }
}

abstract class _Loading implements StudentProfileState {
  const factory _Loading() = _$LoadingImpl;
}

/// @nodoc
abstract class _$$LoadedImplCopyWith<$Res> {
  factory _$$LoadedImplCopyWith(
          _$LoadedImpl value, $Res Function(_$LoadedImpl) then) =
      __$$LoadedImplCopyWithImpl<$Res>;
  @useResult
  $Res call({StudentInfo studentProfile});

  $StudentInfoCopyWith<$Res> get studentProfile;
}

/// @nodoc
class __$$LoadedImplCopyWithImpl<$Res>
    extends _$StudentProfileStateCopyWithImpl<$Res, _$LoadedImpl>
    implements _$$LoadedImplCopyWith<$Res> {
  __$$LoadedImplCopyWithImpl(
      _$LoadedImpl _value, $Res Function(_$LoadedImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentProfile = null,
  }) {
    return _then(_$LoadedImpl(
      null == studentProfile
          ? _value.studentProfile
          : studentProfile // ignore: cast_nullable_to_non_nullable
              as StudentInfo,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res> get studentProfile {
    return $StudentInfoCopyWith<$Res>(_value.studentProfile, (value) {
      return _then(_value.copyWith(studentProfile: value));
    });
  }
}

/// @nodoc

class _$LoadedImpl implements _Loaded {
  const _$LoadedImpl(this.studentProfile);

  @override
  final StudentInfo studentProfile;

  @override
  String toString() {
    return 'StudentProfileState.loaded(studentProfile: $studentProfile)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$LoadedImpl &&
            (identical(other.studentProfile, studentProfile) ||
                other.studentProfile == studentProfile));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentProfile);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$LoadedImplCopyWith<_$LoadedImpl> get copyWith =>
      __$$LoadedImplCopyWithImpl<_$LoadedImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(StudentInfo studentProfile) loaded,
    required TResult Function(String message) error,
    required TResult Function(StudentInfo studentProfile) sendingNotification,
    required TResult Function(StudentInfo studentProfile, String message)
        notificationSent,
    required TResult Function(StudentInfo studentProfile, String error)
        notificationError,
  }) {
    return loaded(studentProfile);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(StudentInfo studentProfile)? loaded,
    TResult? Function(String message)? error,
    TResult? Function(StudentInfo studentProfile)? sendingNotification,
    TResult? Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult? Function(StudentInfo studentProfile, String error)?
        notificationError,
  }) {
    return loaded?.call(studentProfile);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(StudentInfo studentProfile)? loaded,
    TResult Function(String message)? error,
    TResult Function(StudentInfo studentProfile)? sendingNotification,
    TResult Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult Function(StudentInfo studentProfile, String error)?
        notificationError,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(studentProfile);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Error value) error,
    required TResult Function(_SendingNotification value) sendingNotification,
    required TResult Function(_NotificationSent value) notificationSent,
    required TResult Function(_NotificationError value) notificationError,
  }) {
    return loaded(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Error value)? error,
    TResult? Function(_SendingNotification value)? sendingNotification,
    TResult? Function(_NotificationSent value)? notificationSent,
    TResult? Function(_NotificationError value)? notificationError,
  }) {
    return loaded?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Error value)? error,
    TResult Function(_SendingNotification value)? sendingNotification,
    TResult Function(_NotificationSent value)? notificationSent,
    TResult Function(_NotificationError value)? notificationError,
    required TResult orElse(),
  }) {
    if (loaded != null) {
      return loaded(this);
    }
    return orElse();
  }
}

abstract class _Loaded implements StudentProfileState {
  const factory _Loaded(final StudentInfo studentProfile) = _$LoadedImpl;

  StudentInfo get studentProfile;
  @JsonKey(ignore: true)
  _$$LoadedImplCopyWith<_$LoadedImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ErrorImplCopyWith<$Res> {
  factory _$$ErrorImplCopyWith(
          _$ErrorImpl value, $Res Function(_$ErrorImpl) then) =
      __$$ErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({String message});
}

/// @nodoc
class __$$ErrorImplCopyWithImpl<$Res>
    extends _$StudentProfileStateCopyWithImpl<$Res, _$ErrorImpl>
    implements _$$ErrorImplCopyWith<$Res> {
  __$$ErrorImplCopyWithImpl(
      _$ErrorImpl _value, $Res Function(_$ErrorImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? message = null,
  }) {
    return _then(_$ErrorImpl(
      null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }
}

/// @nodoc

class _$ErrorImpl implements _Error {
  const _$ErrorImpl(this.message);

  @override
  final String message;

  @override
  String toString() {
    return 'StudentProfileState.error(message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ErrorImpl &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, message);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      __$$ErrorImplCopyWithImpl<_$ErrorImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(StudentInfo studentProfile) loaded,
    required TResult Function(String message) error,
    required TResult Function(StudentInfo studentProfile) sendingNotification,
    required TResult Function(StudentInfo studentProfile, String message)
        notificationSent,
    required TResult Function(StudentInfo studentProfile, String error)
        notificationError,
  }) {
    return error(message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(StudentInfo studentProfile)? loaded,
    TResult? Function(String message)? error,
    TResult? Function(StudentInfo studentProfile)? sendingNotification,
    TResult? Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult? Function(StudentInfo studentProfile, String error)?
        notificationError,
  }) {
    return error?.call(message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(StudentInfo studentProfile)? loaded,
    TResult Function(String message)? error,
    TResult Function(StudentInfo studentProfile)? sendingNotification,
    TResult Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult Function(StudentInfo studentProfile, String error)?
        notificationError,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Error value) error,
    required TResult Function(_SendingNotification value) sendingNotification,
    required TResult Function(_NotificationSent value) notificationSent,
    required TResult Function(_NotificationError value) notificationError,
  }) {
    return error(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Error value)? error,
    TResult? Function(_SendingNotification value)? sendingNotification,
    TResult? Function(_NotificationSent value)? notificationSent,
    TResult? Function(_NotificationError value)? notificationError,
  }) {
    return error?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Error value)? error,
    TResult Function(_SendingNotification value)? sendingNotification,
    TResult Function(_NotificationSent value)? notificationSent,
    TResult Function(_NotificationError value)? notificationError,
    required TResult orElse(),
  }) {
    if (error != null) {
      return error(this);
    }
    return orElse();
  }
}

abstract class _Error implements StudentProfileState {
  const factory _Error(final String message) = _$ErrorImpl;

  String get message;
  @JsonKey(ignore: true)
  _$$ErrorImplCopyWith<_$ErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SendingNotificationImplCopyWith<$Res> {
  factory _$$SendingNotificationImplCopyWith(_$SendingNotificationImpl value,
          $Res Function(_$SendingNotificationImpl) then) =
      __$$SendingNotificationImplCopyWithImpl<$Res>;
  @useResult
  $Res call({StudentInfo studentProfile});

  $StudentInfoCopyWith<$Res> get studentProfile;
}

/// @nodoc
class __$$SendingNotificationImplCopyWithImpl<$Res>
    extends _$StudentProfileStateCopyWithImpl<$Res, _$SendingNotificationImpl>
    implements _$$SendingNotificationImplCopyWith<$Res> {
  __$$SendingNotificationImplCopyWithImpl(_$SendingNotificationImpl _value,
      $Res Function(_$SendingNotificationImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentProfile = null,
  }) {
    return _then(_$SendingNotificationImpl(
      null == studentProfile
          ? _value.studentProfile
          : studentProfile // ignore: cast_nullable_to_non_nullable
              as StudentInfo,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res> get studentProfile {
    return $StudentInfoCopyWith<$Res>(_value.studentProfile, (value) {
      return _then(_value.copyWith(studentProfile: value));
    });
  }
}

/// @nodoc

class _$SendingNotificationImpl implements _SendingNotification {
  const _$SendingNotificationImpl(this.studentProfile);

  @override
  final StudentInfo studentProfile;

  @override
  String toString() {
    return 'StudentProfileState.sendingNotification(studentProfile: $studentProfile)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SendingNotificationImpl &&
            (identical(other.studentProfile, studentProfile) ||
                other.studentProfile == studentProfile));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentProfile);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SendingNotificationImplCopyWith<_$SendingNotificationImpl> get copyWith =>
      __$$SendingNotificationImplCopyWithImpl<_$SendingNotificationImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(StudentInfo studentProfile) loaded,
    required TResult Function(String message) error,
    required TResult Function(StudentInfo studentProfile) sendingNotification,
    required TResult Function(StudentInfo studentProfile, String message)
        notificationSent,
    required TResult Function(StudentInfo studentProfile, String error)
        notificationError,
  }) {
    return sendingNotification(studentProfile);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(StudentInfo studentProfile)? loaded,
    TResult? Function(String message)? error,
    TResult? Function(StudentInfo studentProfile)? sendingNotification,
    TResult? Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult? Function(StudentInfo studentProfile, String error)?
        notificationError,
  }) {
    return sendingNotification?.call(studentProfile);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(StudentInfo studentProfile)? loaded,
    TResult Function(String message)? error,
    TResult Function(StudentInfo studentProfile)? sendingNotification,
    TResult Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult Function(StudentInfo studentProfile, String error)?
        notificationError,
    required TResult orElse(),
  }) {
    if (sendingNotification != null) {
      return sendingNotification(studentProfile);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Error value) error,
    required TResult Function(_SendingNotification value) sendingNotification,
    required TResult Function(_NotificationSent value) notificationSent,
    required TResult Function(_NotificationError value) notificationError,
  }) {
    return sendingNotification(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Error value)? error,
    TResult? Function(_SendingNotification value)? sendingNotification,
    TResult? Function(_NotificationSent value)? notificationSent,
    TResult? Function(_NotificationError value)? notificationError,
  }) {
    return sendingNotification?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Error value)? error,
    TResult Function(_SendingNotification value)? sendingNotification,
    TResult Function(_NotificationSent value)? notificationSent,
    TResult Function(_NotificationError value)? notificationError,
    required TResult orElse(),
  }) {
    if (sendingNotification != null) {
      return sendingNotification(this);
    }
    return orElse();
  }
}

abstract class _SendingNotification implements StudentProfileState {
  const factory _SendingNotification(final StudentInfo studentProfile) =
      _$SendingNotificationImpl;

  StudentInfo get studentProfile;
  @JsonKey(ignore: true)
  _$$SendingNotificationImplCopyWith<_$SendingNotificationImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotificationSentImplCopyWith<$Res> {
  factory _$$NotificationSentImplCopyWith(_$NotificationSentImpl value,
          $Res Function(_$NotificationSentImpl) then) =
      __$$NotificationSentImplCopyWithImpl<$Res>;
  @useResult
  $Res call({StudentInfo studentProfile, String message});

  $StudentInfoCopyWith<$Res> get studentProfile;
}

/// @nodoc
class __$$NotificationSentImplCopyWithImpl<$Res>
    extends _$StudentProfileStateCopyWithImpl<$Res, _$NotificationSentImpl>
    implements _$$NotificationSentImplCopyWith<$Res> {
  __$$NotificationSentImplCopyWithImpl(_$NotificationSentImpl _value,
      $Res Function(_$NotificationSentImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentProfile = null,
    Object? message = null,
  }) {
    return _then(_$NotificationSentImpl(
      null == studentProfile
          ? _value.studentProfile
          : studentProfile // ignore: cast_nullable_to_non_nullable
              as StudentInfo,
      null == message
          ? _value.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res> get studentProfile {
    return $StudentInfoCopyWith<$Res>(_value.studentProfile, (value) {
      return _then(_value.copyWith(studentProfile: value));
    });
  }
}

/// @nodoc

class _$NotificationSentImpl implements _NotificationSent {
  const _$NotificationSentImpl(this.studentProfile, this.message);

  @override
  final StudentInfo studentProfile;
  @override
  final String message;

  @override
  String toString() {
    return 'StudentProfileState.notificationSent(studentProfile: $studentProfile, message: $message)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationSentImpl &&
            (identical(other.studentProfile, studentProfile) ||
                other.studentProfile == studentProfile) &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentProfile, message);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationSentImplCopyWith<_$NotificationSentImpl> get copyWith =>
      __$$NotificationSentImplCopyWithImpl<_$NotificationSentImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(StudentInfo studentProfile) loaded,
    required TResult Function(String message) error,
    required TResult Function(StudentInfo studentProfile) sendingNotification,
    required TResult Function(StudentInfo studentProfile, String message)
        notificationSent,
    required TResult Function(StudentInfo studentProfile, String error)
        notificationError,
  }) {
    return notificationSent(studentProfile, message);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(StudentInfo studentProfile)? loaded,
    TResult? Function(String message)? error,
    TResult? Function(StudentInfo studentProfile)? sendingNotification,
    TResult? Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult? Function(StudentInfo studentProfile, String error)?
        notificationError,
  }) {
    return notificationSent?.call(studentProfile, message);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(StudentInfo studentProfile)? loaded,
    TResult Function(String message)? error,
    TResult Function(StudentInfo studentProfile)? sendingNotification,
    TResult Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult Function(StudentInfo studentProfile, String error)?
        notificationError,
    required TResult orElse(),
  }) {
    if (notificationSent != null) {
      return notificationSent(studentProfile, message);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Error value) error,
    required TResult Function(_SendingNotification value) sendingNotification,
    required TResult Function(_NotificationSent value) notificationSent,
    required TResult Function(_NotificationError value) notificationError,
  }) {
    return notificationSent(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Error value)? error,
    TResult? Function(_SendingNotification value)? sendingNotification,
    TResult? Function(_NotificationSent value)? notificationSent,
    TResult? Function(_NotificationError value)? notificationError,
  }) {
    return notificationSent?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Error value)? error,
    TResult Function(_SendingNotification value)? sendingNotification,
    TResult Function(_NotificationSent value)? notificationSent,
    TResult Function(_NotificationError value)? notificationError,
    required TResult orElse(),
  }) {
    if (notificationSent != null) {
      return notificationSent(this);
    }
    return orElse();
  }
}

abstract class _NotificationSent implements StudentProfileState {
  const factory _NotificationSent(
          final StudentInfo studentProfile, final String message) =
      _$NotificationSentImpl;

  StudentInfo get studentProfile;
  String get message;
  @JsonKey(ignore: true)
  _$$NotificationSentImplCopyWith<_$NotificationSentImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$NotificationErrorImplCopyWith<$Res> {
  factory _$$NotificationErrorImplCopyWith(_$NotificationErrorImpl value,
          $Res Function(_$NotificationErrorImpl) then) =
      __$$NotificationErrorImplCopyWithImpl<$Res>;
  @useResult
  $Res call({StudentInfo studentProfile, String error});

  $StudentInfoCopyWith<$Res> get studentProfile;
}

/// @nodoc
class __$$NotificationErrorImplCopyWithImpl<$Res>
    extends _$StudentProfileStateCopyWithImpl<$Res, _$NotificationErrorImpl>
    implements _$$NotificationErrorImplCopyWith<$Res> {
  __$$NotificationErrorImplCopyWithImpl(_$NotificationErrorImpl _value,
      $Res Function(_$NotificationErrorImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentProfile = null,
    Object? error = null,
  }) {
    return _then(_$NotificationErrorImpl(
      null == studentProfile
          ? _value.studentProfile
          : studentProfile // ignore: cast_nullable_to_non_nullable
              as StudentInfo,
      null == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }

  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res> get studentProfile {
    return $StudentInfoCopyWith<$Res>(_value.studentProfile, (value) {
      return _then(_value.copyWith(studentProfile: value));
    });
  }
}

/// @nodoc

class _$NotificationErrorImpl implements _NotificationError {
  const _$NotificationErrorImpl(this.studentProfile, this.error);

  @override
  final StudentInfo studentProfile;
  @override
  final String error;

  @override
  String toString() {
    return 'StudentProfileState.notificationError(studentProfile: $studentProfile, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$NotificationErrorImpl &&
            (identical(other.studentProfile, studentProfile) ||
                other.studentProfile == studentProfile) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentProfile, error);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$NotificationErrorImplCopyWith<_$NotificationErrorImpl> get copyWith =>
      __$$NotificationErrorImplCopyWithImpl<_$NotificationErrorImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function() initial,
    required TResult Function() loading,
    required TResult Function(StudentInfo studentProfile) loaded,
    required TResult Function(String message) error,
    required TResult Function(StudentInfo studentProfile) sendingNotification,
    required TResult Function(StudentInfo studentProfile, String message)
        notificationSent,
    required TResult Function(StudentInfo studentProfile, String error)
        notificationError,
  }) {
    return notificationError(studentProfile, this.error);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function()? initial,
    TResult? Function()? loading,
    TResult? Function(StudentInfo studentProfile)? loaded,
    TResult? Function(String message)? error,
    TResult? Function(StudentInfo studentProfile)? sendingNotification,
    TResult? Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult? Function(StudentInfo studentProfile, String error)?
        notificationError,
  }) {
    return notificationError?.call(studentProfile, this.error);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function()? initial,
    TResult Function()? loading,
    TResult Function(StudentInfo studentProfile)? loaded,
    TResult Function(String message)? error,
    TResult Function(StudentInfo studentProfile)? sendingNotification,
    TResult Function(StudentInfo studentProfile, String message)?
        notificationSent,
    TResult Function(StudentInfo studentProfile, String error)?
        notificationError,
    required TResult orElse(),
  }) {
    if (notificationError != null) {
      return notificationError(studentProfile, this.error);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initial value) initial,
    required TResult Function(_Loading value) loading,
    required TResult Function(_Loaded value) loaded,
    required TResult Function(_Error value) error,
    required TResult Function(_SendingNotification value) sendingNotification,
    required TResult Function(_NotificationSent value) notificationSent,
    required TResult Function(_NotificationError value) notificationError,
  }) {
    return notificationError(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initial value)? initial,
    TResult? Function(_Loading value)? loading,
    TResult? Function(_Loaded value)? loaded,
    TResult? Function(_Error value)? error,
    TResult? Function(_SendingNotification value)? sendingNotification,
    TResult? Function(_NotificationSent value)? notificationSent,
    TResult? Function(_NotificationError value)? notificationError,
  }) {
    return notificationError?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initial value)? initial,
    TResult Function(_Loading value)? loading,
    TResult Function(_Loaded value)? loaded,
    TResult Function(_Error value)? error,
    TResult Function(_SendingNotification value)? sendingNotification,
    TResult Function(_NotificationSent value)? notificationSent,
    TResult Function(_NotificationError value)? notificationError,
    required TResult orElse(),
  }) {
    if (notificationError != null) {
      return notificationError(this);
    }
    return orElse();
  }
}

abstract class _NotificationError implements StudentProfileState {
  const factory _NotificationError(
          final StudentInfo studentProfile, final String error) =
      _$NotificationErrorImpl;

  StudentInfo get studentProfile;
  String get error;
  @JsonKey(ignore: true)
  _$$NotificationErrorImplCopyWith<_$NotificationErrorImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
