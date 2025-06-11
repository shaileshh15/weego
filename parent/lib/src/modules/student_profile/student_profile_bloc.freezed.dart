// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'student_profile_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$StudentProfileEvent {
  int get studentId;

  /// Create a copy of StudentProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $StudentProfileEventCopyWith<StudentProfileEvent> get copyWith =>
      _$StudentProfileEventCopyWithImpl<StudentProfileEvent>(
          this as StudentProfileEvent, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is StudentProfileEvent &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId);

  @override
  String toString() {
    return 'StudentProfileEvent(studentId: $studentId)';
  }
}

/// @nodoc
abstract mixin class $StudentProfileEventCopyWith<$Res> {
  factory $StudentProfileEventCopyWith(
          StudentProfileEvent value, $Res Function(StudentProfileEvent) _then) =
      _$StudentProfileEventCopyWithImpl;
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class _$StudentProfileEventCopyWithImpl<$Res>
    implements $StudentProfileEventCopyWith<$Res> {
  _$StudentProfileEventCopyWithImpl(this._self, this._then);

  final StudentProfileEvent _self;
  final $Res Function(StudentProfileEvent) _then;

  /// Create a copy of StudentProfileEvent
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

class _LoadStudentProfile implements StudentProfileEvent {
  const _LoadStudentProfile(this.studentId, this.studentInfo);

  @override
  final int studentId;
  final StudentInfo? studentInfo;

  /// Create a copy of StudentProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$LoadStudentProfileCopyWith<_LoadStudentProfile> get copyWith =>
      __$LoadStudentProfileCopyWithImpl<_LoadStudentProfile>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _LoadStudentProfile &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.studentInfo, studentInfo) ||
                other.studentInfo == studentInfo));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId, studentInfo);

  @override
  String toString() {
    return 'StudentProfileEvent.loadStudentProfile(studentId: $studentId, studentInfo: $studentInfo)';
  }
}

/// @nodoc
abstract mixin class _$LoadStudentProfileCopyWith<$Res>
    implements $StudentProfileEventCopyWith<$Res> {
  factory _$LoadStudentProfileCopyWith(
          _LoadStudentProfile value, $Res Function(_LoadStudentProfile) _then) =
      __$LoadStudentProfileCopyWithImpl;
  @override
  @useResult
  $Res call({int studentId, StudentInfo? studentInfo});

  $StudentInfoCopyWith<$Res>? get studentInfo;
}

/// @nodoc
class __$LoadStudentProfileCopyWithImpl<$Res>
    implements _$LoadStudentProfileCopyWith<$Res> {
  __$LoadStudentProfileCopyWithImpl(this._self, this._then);

  final _LoadStudentProfile _self;
  final $Res Function(_LoadStudentProfile) _then;

  /// Create a copy of StudentProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentId = null,
    Object? studentInfo = freezed,
  }) {
    return _then(_LoadStudentProfile(
      null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
      freezed == studentInfo
          ? _self.studentInfo
          : studentInfo // ignore: cast_nullable_to_non_nullable
              as StudentInfo?,
    ));
  }

  /// Create a copy of StudentProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res>? get studentInfo {
    if (_self.studentInfo == null) {
      return null;
    }

    return $StudentInfoCopyWith<$Res>(_self.studentInfo!, (value) {
      return _then(_self.copyWith(studentInfo: value));
    });
  }
}

/// @nodoc

class _SendAbsenceNotification implements StudentProfileEvent {
  const _SendAbsenceNotification(this.studentId);

  @override
  final int studentId;

  /// Create a copy of StudentProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SendAbsenceNotificationCopyWith<_SendAbsenceNotification> get copyWith =>
      __$SendAbsenceNotificationCopyWithImpl<_SendAbsenceNotification>(
          this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SendAbsenceNotification &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId);

  @override
  String toString() {
    return 'StudentProfileEvent.sendAbsenceNotification(studentId: $studentId)';
  }
}

/// @nodoc
abstract mixin class _$SendAbsenceNotificationCopyWith<$Res>
    implements $StudentProfileEventCopyWith<$Res> {
  factory _$SendAbsenceNotificationCopyWith(_SendAbsenceNotification value,
          $Res Function(_SendAbsenceNotification) _then) =
      __$SendAbsenceNotificationCopyWithImpl;
  @override
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class __$SendAbsenceNotificationCopyWithImpl<$Res>
    implements _$SendAbsenceNotificationCopyWith<$Res> {
  __$SendAbsenceNotificationCopyWithImpl(this._self, this._then);

  final _SendAbsenceNotification _self;
  final $Res Function(_SendAbsenceNotification) _then;

  /// Create a copy of StudentProfileEvent
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentId = null,
  }) {
    return _then(_SendAbsenceNotification(
      null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc
mixin _$StudentProfileState {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is StudentProfileState);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'StudentProfileState()';
  }
}

/// @nodoc
class $StudentProfileStateCopyWith<$Res> {
  $StudentProfileStateCopyWith(
      StudentProfileState _, $Res Function(StudentProfileState) __);
}

/// @nodoc

class Initial implements StudentProfileState {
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
    return 'StudentProfileState.initial()';
  }
}

/// @nodoc

class Loading implements StudentProfileState {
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
    return 'StudentProfileState.loading()';
  }
}

/// @nodoc

class Loaded implements StudentProfileState {
  const Loaded(this.studentProfile);

  final StudentInfo studentProfile;

  /// Create a copy of StudentProfileState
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
            (identical(other.studentProfile, studentProfile) ||
                other.studentProfile == studentProfile));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentProfile);

  @override
  String toString() {
    return 'StudentProfileState.loaded(studentProfile: $studentProfile)';
  }
}

/// @nodoc
abstract mixin class $LoadedCopyWith<$Res>
    implements $StudentProfileStateCopyWith<$Res> {
  factory $LoadedCopyWith(Loaded value, $Res Function(Loaded) _then) =
      _$LoadedCopyWithImpl;
  @useResult
  $Res call({StudentInfo studentProfile});

  $StudentInfoCopyWith<$Res> get studentProfile;
}

/// @nodoc
class _$LoadedCopyWithImpl<$Res> implements $LoadedCopyWith<$Res> {
  _$LoadedCopyWithImpl(this._self, this._then);

  final Loaded _self;
  final $Res Function(Loaded) _then;

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentProfile = null,
  }) {
    return _then(Loaded(
      null == studentProfile
          ? _self.studentProfile
          : studentProfile // ignore: cast_nullable_to_non_nullable
              as StudentInfo,
    ));
  }

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res> get studentProfile {
    return $StudentInfoCopyWith<$Res>(_self.studentProfile, (value) {
      return _then(_self.copyWith(studentProfile: value));
    });
  }
}

/// @nodoc

class Error implements StudentProfileState {
  const Error(this.message);

  final String message;

  /// Create a copy of StudentProfileState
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
    return 'StudentProfileState.error(message: $message)';
  }
}

/// @nodoc
abstract mixin class $ErrorCopyWith<$Res>
    implements $StudentProfileStateCopyWith<$Res> {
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

  /// Create a copy of StudentProfileState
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

class SendingNotification implements StudentProfileState {
  const SendingNotification(this.studentProfile);

  final StudentInfo studentProfile;

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $SendingNotificationCopyWith<SendingNotification> get copyWith =>
      _$SendingNotificationCopyWithImpl<SendingNotification>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is SendingNotification &&
            (identical(other.studentProfile, studentProfile) ||
                other.studentProfile == studentProfile));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentProfile);

  @override
  String toString() {
    return 'StudentProfileState.sendingNotification(studentProfile: $studentProfile)';
  }
}

/// @nodoc
abstract mixin class $SendingNotificationCopyWith<$Res>
    implements $StudentProfileStateCopyWith<$Res> {
  factory $SendingNotificationCopyWith(
          SendingNotification value, $Res Function(SendingNotification) _then) =
      _$SendingNotificationCopyWithImpl;
  @useResult
  $Res call({StudentInfo studentProfile});

  $StudentInfoCopyWith<$Res> get studentProfile;
}

/// @nodoc
class _$SendingNotificationCopyWithImpl<$Res>
    implements $SendingNotificationCopyWith<$Res> {
  _$SendingNotificationCopyWithImpl(this._self, this._then);

  final SendingNotification _self;
  final $Res Function(SendingNotification) _then;

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentProfile = null,
  }) {
    return _then(SendingNotification(
      null == studentProfile
          ? _self.studentProfile
          : studentProfile // ignore: cast_nullable_to_non_nullable
              as StudentInfo,
    ));
  }

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res> get studentProfile {
    return $StudentInfoCopyWith<$Res>(_self.studentProfile, (value) {
      return _then(_self.copyWith(studentProfile: value));
    });
  }
}

/// @nodoc

class NotificationSent implements StudentProfileState {
  const NotificationSent(this.studentProfile, this.message);

  final StudentInfo studentProfile;
  final String message;

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NotificationSentCopyWith<NotificationSent> get copyWith =>
      _$NotificationSentCopyWithImpl<NotificationSent>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NotificationSent &&
            (identical(other.studentProfile, studentProfile) ||
                other.studentProfile == studentProfile) &&
            (identical(other.message, message) || other.message == message));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentProfile, message);

  @override
  String toString() {
    return 'StudentProfileState.notificationSent(studentProfile: $studentProfile, message: $message)';
  }
}

/// @nodoc
abstract mixin class $NotificationSentCopyWith<$Res>
    implements $StudentProfileStateCopyWith<$Res> {
  factory $NotificationSentCopyWith(
          NotificationSent value, $Res Function(NotificationSent) _then) =
      _$NotificationSentCopyWithImpl;
  @useResult
  $Res call({StudentInfo studentProfile, String message});

  $StudentInfoCopyWith<$Res> get studentProfile;
}

/// @nodoc
class _$NotificationSentCopyWithImpl<$Res>
    implements $NotificationSentCopyWith<$Res> {
  _$NotificationSentCopyWithImpl(this._self, this._then);

  final NotificationSent _self;
  final $Res Function(NotificationSent) _then;

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentProfile = null,
    Object? message = null,
  }) {
    return _then(NotificationSent(
      null == studentProfile
          ? _self.studentProfile
          : studentProfile // ignore: cast_nullable_to_non_nullable
              as StudentInfo,
      null == message
          ? _self.message
          : message // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res> get studentProfile {
    return $StudentInfoCopyWith<$Res>(_self.studentProfile, (value) {
      return _then(_self.copyWith(studentProfile: value));
    });
  }
}

/// @nodoc

class NotificationError implements StudentProfileState {
  const NotificationError(this.studentProfile, this.error);

  final StudentInfo studentProfile;
  final String error;

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $NotificationErrorCopyWith<NotificationError> get copyWith =>
      _$NotificationErrorCopyWithImpl<NotificationError>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is NotificationError &&
            (identical(other.studentProfile, studentProfile) ||
                other.studentProfile == studentProfile) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentProfile, error);

  @override
  String toString() {
    return 'StudentProfileState.notificationError(studentProfile: $studentProfile, error: $error)';
  }
}

/// @nodoc
abstract mixin class $NotificationErrorCopyWith<$Res>
    implements $StudentProfileStateCopyWith<$Res> {
  factory $NotificationErrorCopyWith(
          NotificationError value, $Res Function(NotificationError) _then) =
      _$NotificationErrorCopyWithImpl;
  @useResult
  $Res call({StudentInfo studentProfile, String error});

  $StudentInfoCopyWith<$Res> get studentProfile;
}

/// @nodoc
class _$NotificationErrorCopyWithImpl<$Res>
    implements $NotificationErrorCopyWith<$Res> {
  _$NotificationErrorCopyWithImpl(this._self, this._then);

  final NotificationError _self;
  final $Res Function(NotificationError) _then;

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentProfile = null,
    Object? error = null,
  }) {
    return _then(NotificationError(
      null == studentProfile
          ? _self.studentProfile
          : studentProfile // ignore: cast_nullable_to_non_nullable
              as StudentInfo,
      null == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String,
    ));
  }

  /// Create a copy of StudentProfileState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
  $StudentInfoCopyWith<$Res> get studentProfile {
    return $StudentInfoCopyWith<$Res>(_self.studentProfile, (value) {
      return _then(_self.copyWith(studentProfile: value));
    });
  }
}

// dart format on
