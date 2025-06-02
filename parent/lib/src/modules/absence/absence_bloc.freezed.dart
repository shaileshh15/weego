// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'absence_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AbsenceEvent {
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId) initialize,
    required TResult Function(DateTime month) changeMonth,
    required TResult Function(DateTime date) selectDate,
    required TResult Function(AbsenceCategory category) selectCategory,
    required TResult Function() submitNotification,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId)? initialize,
    TResult? Function(DateTime month)? changeMonth,
    TResult? Function(DateTime date)? selectDate,
    TResult? Function(AbsenceCategory category)? selectCategory,
    TResult? Function()? submitNotification,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId)? initialize,
    TResult Function(DateTime month)? changeMonth,
    TResult Function(DateTime date)? selectDate,
    TResult Function(AbsenceCategory category)? selectCategory,
    TResult Function()? submitNotification,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialize value) initialize,
    required TResult Function(_ChangeMonth value) changeMonth,
    required TResult Function(_SelectDate value) selectDate,
    required TResult Function(_SelectCategory value) selectCategory,
    required TResult Function(_SubmitNotification value) submitNotification,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialize value)? initialize,
    TResult? Function(_ChangeMonth value)? changeMonth,
    TResult? Function(_SelectDate value)? selectDate,
    TResult? Function(_SelectCategory value)? selectCategory,
    TResult? Function(_SubmitNotification value)? submitNotification,
  }) =>
      throw _privateConstructorUsedError;
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialize value)? initialize,
    TResult Function(_ChangeMonth value)? changeMonth,
    TResult Function(_SelectDate value)? selectDate,
    TResult Function(_SelectCategory value)? selectCategory,
    TResult Function(_SubmitNotification value)? submitNotification,
    required TResult orElse(),
  }) =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AbsenceEventCopyWith<$Res> {
  factory $AbsenceEventCopyWith(
          AbsenceEvent value, $Res Function(AbsenceEvent) then) =
      _$AbsenceEventCopyWithImpl<$Res, AbsenceEvent>;
}

/// @nodoc
class _$AbsenceEventCopyWithImpl<$Res, $Val extends AbsenceEvent>
    implements $AbsenceEventCopyWith<$Res> {
  _$AbsenceEventCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;
}

/// @nodoc
abstract class _$$InitializeImplCopyWith<$Res> {
  factory _$$InitializeImplCopyWith(
          _$InitializeImpl value, $Res Function(_$InitializeImpl) then) =
      __$$InitializeImplCopyWithImpl<$Res>;
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class __$$InitializeImplCopyWithImpl<$Res>
    extends _$AbsenceEventCopyWithImpl<$Res, _$InitializeImpl>
    implements _$$InitializeImplCopyWith<$Res> {
  __$$InitializeImplCopyWithImpl(
      _$InitializeImpl _value, $Res Function(_$InitializeImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
  }) {
    return _then(_$InitializeImpl(
      null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _$InitializeImpl implements _Initialize {
  const _$InitializeImpl(this.studentId);

  @override
  final int studentId;

  @override
  String toString() {
    return 'AbsenceEvent.initialize(studentId: $studentId)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$InitializeImpl &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$InitializeImplCopyWith<_$InitializeImpl> get copyWith =>
      __$$InitializeImplCopyWithImpl<_$InitializeImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId) initialize,
    required TResult Function(DateTime month) changeMonth,
    required TResult Function(DateTime date) selectDate,
    required TResult Function(AbsenceCategory category) selectCategory,
    required TResult Function() submitNotification,
  }) {
    return initialize(studentId);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId)? initialize,
    TResult? Function(DateTime month)? changeMonth,
    TResult? Function(DateTime date)? selectDate,
    TResult? Function(AbsenceCategory category)? selectCategory,
    TResult? Function()? submitNotification,
  }) {
    return initialize?.call(studentId);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId)? initialize,
    TResult Function(DateTime month)? changeMonth,
    TResult Function(DateTime date)? selectDate,
    TResult Function(AbsenceCategory category)? selectCategory,
    TResult Function()? submitNotification,
    required TResult orElse(),
  }) {
    if (initialize != null) {
      return initialize(studentId);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialize value) initialize,
    required TResult Function(_ChangeMonth value) changeMonth,
    required TResult Function(_SelectDate value) selectDate,
    required TResult Function(_SelectCategory value) selectCategory,
    required TResult Function(_SubmitNotification value) submitNotification,
  }) {
    return initialize(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialize value)? initialize,
    TResult? Function(_ChangeMonth value)? changeMonth,
    TResult? Function(_SelectDate value)? selectDate,
    TResult? Function(_SelectCategory value)? selectCategory,
    TResult? Function(_SubmitNotification value)? submitNotification,
  }) {
    return initialize?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialize value)? initialize,
    TResult Function(_ChangeMonth value)? changeMonth,
    TResult Function(_SelectDate value)? selectDate,
    TResult Function(_SelectCategory value)? selectCategory,
    TResult Function(_SubmitNotification value)? submitNotification,
    required TResult orElse(),
  }) {
    if (initialize != null) {
      return initialize(this);
    }
    return orElse();
  }
}

abstract class _Initialize implements AbsenceEvent {
  const factory _Initialize(final int studentId) = _$InitializeImpl;

  int get studentId;
  @JsonKey(ignore: true)
  _$$InitializeImplCopyWith<_$InitializeImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$ChangeMonthImplCopyWith<$Res> {
  factory _$$ChangeMonthImplCopyWith(
          _$ChangeMonthImpl value, $Res Function(_$ChangeMonthImpl) then) =
      __$$ChangeMonthImplCopyWithImpl<$Res>;
  @useResult
  $Res call({DateTime month});
}

/// @nodoc
class __$$ChangeMonthImplCopyWithImpl<$Res>
    extends _$AbsenceEventCopyWithImpl<$Res, _$ChangeMonthImpl>
    implements _$$ChangeMonthImplCopyWith<$Res> {
  __$$ChangeMonthImplCopyWithImpl(
      _$ChangeMonthImpl _value, $Res Function(_$ChangeMonthImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? month = null,
  }) {
    return _then(_$ChangeMonthImpl(
      null == month
          ? _value.month
          : month // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$ChangeMonthImpl implements _ChangeMonth {
  const _$ChangeMonthImpl(this.month);

  @override
  final DateTime month;

  @override
  String toString() {
    return 'AbsenceEvent.changeMonth(month: $month)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ChangeMonthImpl &&
            (identical(other.month, month) || other.month == month));
  }

  @override
  int get hashCode => Object.hash(runtimeType, month);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ChangeMonthImplCopyWith<_$ChangeMonthImpl> get copyWith =>
      __$$ChangeMonthImplCopyWithImpl<_$ChangeMonthImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId) initialize,
    required TResult Function(DateTime month) changeMonth,
    required TResult Function(DateTime date) selectDate,
    required TResult Function(AbsenceCategory category) selectCategory,
    required TResult Function() submitNotification,
  }) {
    return changeMonth(month);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId)? initialize,
    TResult? Function(DateTime month)? changeMonth,
    TResult? Function(DateTime date)? selectDate,
    TResult? Function(AbsenceCategory category)? selectCategory,
    TResult? Function()? submitNotification,
  }) {
    return changeMonth?.call(month);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId)? initialize,
    TResult Function(DateTime month)? changeMonth,
    TResult Function(DateTime date)? selectDate,
    TResult Function(AbsenceCategory category)? selectCategory,
    TResult Function()? submitNotification,
    required TResult orElse(),
  }) {
    if (changeMonth != null) {
      return changeMonth(month);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialize value) initialize,
    required TResult Function(_ChangeMonth value) changeMonth,
    required TResult Function(_SelectDate value) selectDate,
    required TResult Function(_SelectCategory value) selectCategory,
    required TResult Function(_SubmitNotification value) submitNotification,
  }) {
    return changeMonth(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialize value)? initialize,
    TResult? Function(_ChangeMonth value)? changeMonth,
    TResult? Function(_SelectDate value)? selectDate,
    TResult? Function(_SelectCategory value)? selectCategory,
    TResult? Function(_SubmitNotification value)? submitNotification,
  }) {
    return changeMonth?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialize value)? initialize,
    TResult Function(_ChangeMonth value)? changeMonth,
    TResult Function(_SelectDate value)? selectDate,
    TResult Function(_SelectCategory value)? selectCategory,
    TResult Function(_SubmitNotification value)? submitNotification,
    required TResult orElse(),
  }) {
    if (changeMonth != null) {
      return changeMonth(this);
    }
    return orElse();
  }
}

abstract class _ChangeMonth implements AbsenceEvent {
  const factory _ChangeMonth(final DateTime month) = _$ChangeMonthImpl;

  DateTime get month;
  @JsonKey(ignore: true)
  _$$ChangeMonthImplCopyWith<_$ChangeMonthImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SelectDateImplCopyWith<$Res> {
  factory _$$SelectDateImplCopyWith(
          _$SelectDateImpl value, $Res Function(_$SelectDateImpl) then) =
      __$$SelectDateImplCopyWithImpl<$Res>;
  @useResult
  $Res call({DateTime date});
}

/// @nodoc
class __$$SelectDateImplCopyWithImpl<$Res>
    extends _$AbsenceEventCopyWithImpl<$Res, _$SelectDateImpl>
    implements _$$SelectDateImplCopyWith<$Res> {
  __$$SelectDateImplCopyWithImpl(
      _$SelectDateImpl _value, $Res Function(_$SelectDateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? date = null,
  }) {
    return _then(_$SelectDateImpl(
      null == date
          ? _value.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _$SelectDateImpl implements _SelectDate {
  const _$SelectDateImpl(this.date);

  @override
  final DateTime date;

  @override
  String toString() {
    return 'AbsenceEvent.selectDate(date: $date)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SelectDateImpl &&
            (identical(other.date, date) || other.date == date));
  }

  @override
  int get hashCode => Object.hash(runtimeType, date);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SelectDateImplCopyWith<_$SelectDateImpl> get copyWith =>
      __$$SelectDateImplCopyWithImpl<_$SelectDateImpl>(this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId) initialize,
    required TResult Function(DateTime month) changeMonth,
    required TResult Function(DateTime date) selectDate,
    required TResult Function(AbsenceCategory category) selectCategory,
    required TResult Function() submitNotification,
  }) {
    return selectDate(date);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId)? initialize,
    TResult? Function(DateTime month)? changeMonth,
    TResult? Function(DateTime date)? selectDate,
    TResult? Function(AbsenceCategory category)? selectCategory,
    TResult? Function()? submitNotification,
  }) {
    return selectDate?.call(date);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId)? initialize,
    TResult Function(DateTime month)? changeMonth,
    TResult Function(DateTime date)? selectDate,
    TResult Function(AbsenceCategory category)? selectCategory,
    TResult Function()? submitNotification,
    required TResult orElse(),
  }) {
    if (selectDate != null) {
      return selectDate(date);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialize value) initialize,
    required TResult Function(_ChangeMonth value) changeMonth,
    required TResult Function(_SelectDate value) selectDate,
    required TResult Function(_SelectCategory value) selectCategory,
    required TResult Function(_SubmitNotification value) submitNotification,
  }) {
    return selectDate(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialize value)? initialize,
    TResult? Function(_ChangeMonth value)? changeMonth,
    TResult? Function(_SelectDate value)? selectDate,
    TResult? Function(_SelectCategory value)? selectCategory,
    TResult? Function(_SubmitNotification value)? submitNotification,
  }) {
    return selectDate?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialize value)? initialize,
    TResult Function(_ChangeMonth value)? changeMonth,
    TResult Function(_SelectDate value)? selectDate,
    TResult Function(_SelectCategory value)? selectCategory,
    TResult Function(_SubmitNotification value)? submitNotification,
    required TResult orElse(),
  }) {
    if (selectDate != null) {
      return selectDate(this);
    }
    return orElse();
  }
}

abstract class _SelectDate implements AbsenceEvent {
  const factory _SelectDate(final DateTime date) = _$SelectDateImpl;

  DateTime get date;
  @JsonKey(ignore: true)
  _$$SelectDateImplCopyWith<_$SelectDateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SelectCategoryImplCopyWith<$Res> {
  factory _$$SelectCategoryImplCopyWith(_$SelectCategoryImpl value,
          $Res Function(_$SelectCategoryImpl) then) =
      __$$SelectCategoryImplCopyWithImpl<$Res>;
  @useResult
  $Res call({AbsenceCategory category});
}

/// @nodoc
class __$$SelectCategoryImplCopyWithImpl<$Res>
    extends _$AbsenceEventCopyWithImpl<$Res, _$SelectCategoryImpl>
    implements _$$SelectCategoryImplCopyWith<$Res> {
  __$$SelectCategoryImplCopyWithImpl(
      _$SelectCategoryImpl _value, $Res Function(_$SelectCategoryImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? category = null,
  }) {
    return _then(_$SelectCategoryImpl(
      null == category
          ? _value.category
          : category // ignore: cast_nullable_to_non_nullable
              as AbsenceCategory,
    ));
  }
}

/// @nodoc

class _$SelectCategoryImpl implements _SelectCategory {
  const _$SelectCategoryImpl(this.category);

  @override
  final AbsenceCategory category;

  @override
  String toString() {
    return 'AbsenceEvent.selectCategory(category: $category)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$SelectCategoryImpl &&
            (identical(other.category, category) ||
                other.category == category));
  }

  @override
  int get hashCode => Object.hash(runtimeType, category);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$SelectCategoryImplCopyWith<_$SelectCategoryImpl> get copyWith =>
      __$$SelectCategoryImplCopyWithImpl<_$SelectCategoryImpl>(
          this, _$identity);

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId) initialize,
    required TResult Function(DateTime month) changeMonth,
    required TResult Function(DateTime date) selectDate,
    required TResult Function(AbsenceCategory category) selectCategory,
    required TResult Function() submitNotification,
  }) {
    return selectCategory(category);
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId)? initialize,
    TResult? Function(DateTime month)? changeMonth,
    TResult? Function(DateTime date)? selectDate,
    TResult? Function(AbsenceCategory category)? selectCategory,
    TResult? Function()? submitNotification,
  }) {
    return selectCategory?.call(category);
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId)? initialize,
    TResult Function(DateTime month)? changeMonth,
    TResult Function(DateTime date)? selectDate,
    TResult Function(AbsenceCategory category)? selectCategory,
    TResult Function()? submitNotification,
    required TResult orElse(),
  }) {
    if (selectCategory != null) {
      return selectCategory(category);
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialize value) initialize,
    required TResult Function(_ChangeMonth value) changeMonth,
    required TResult Function(_SelectDate value) selectDate,
    required TResult Function(_SelectCategory value) selectCategory,
    required TResult Function(_SubmitNotification value) submitNotification,
  }) {
    return selectCategory(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialize value)? initialize,
    TResult? Function(_ChangeMonth value)? changeMonth,
    TResult? Function(_SelectDate value)? selectDate,
    TResult? Function(_SelectCategory value)? selectCategory,
    TResult? Function(_SubmitNotification value)? submitNotification,
  }) {
    return selectCategory?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialize value)? initialize,
    TResult Function(_ChangeMonth value)? changeMonth,
    TResult Function(_SelectDate value)? selectDate,
    TResult Function(_SelectCategory value)? selectCategory,
    TResult Function(_SubmitNotification value)? submitNotification,
    required TResult orElse(),
  }) {
    if (selectCategory != null) {
      return selectCategory(this);
    }
    return orElse();
  }
}

abstract class _SelectCategory implements AbsenceEvent {
  const factory _SelectCategory(final AbsenceCategory category) =
      _$SelectCategoryImpl;

  AbsenceCategory get category;
  @JsonKey(ignore: true)
  _$$SelectCategoryImplCopyWith<_$SelectCategoryImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class _$$SubmitNotificationImplCopyWith<$Res> {
  factory _$$SubmitNotificationImplCopyWith(_$SubmitNotificationImpl value,
          $Res Function(_$SubmitNotificationImpl) then) =
      __$$SubmitNotificationImplCopyWithImpl<$Res>;
}

/// @nodoc
class __$$SubmitNotificationImplCopyWithImpl<$Res>
    extends _$AbsenceEventCopyWithImpl<$Res, _$SubmitNotificationImpl>
    implements _$$SubmitNotificationImplCopyWith<$Res> {
  __$$SubmitNotificationImplCopyWithImpl(_$SubmitNotificationImpl _value,
      $Res Function(_$SubmitNotificationImpl) _then)
      : super(_value, _then);
}

/// @nodoc

class _$SubmitNotificationImpl implements _SubmitNotification {
  const _$SubmitNotificationImpl();

  @override
  String toString() {
    return 'AbsenceEvent.submitNotification()';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _$SubmitNotificationImpl);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  @optionalTypeArgs
  TResult when<TResult extends Object?>({
    required TResult Function(int studentId) initialize,
    required TResult Function(DateTime month) changeMonth,
    required TResult Function(DateTime date) selectDate,
    required TResult Function(AbsenceCategory category) selectCategory,
    required TResult Function() submitNotification,
  }) {
    return submitNotification();
  }

  @override
  @optionalTypeArgs
  TResult? whenOrNull<TResult extends Object?>({
    TResult? Function(int studentId)? initialize,
    TResult? Function(DateTime month)? changeMonth,
    TResult? Function(DateTime date)? selectDate,
    TResult? Function(AbsenceCategory category)? selectCategory,
    TResult? Function()? submitNotification,
  }) {
    return submitNotification?.call();
  }

  @override
  @optionalTypeArgs
  TResult maybeWhen<TResult extends Object?>({
    TResult Function(int studentId)? initialize,
    TResult Function(DateTime month)? changeMonth,
    TResult Function(DateTime date)? selectDate,
    TResult Function(AbsenceCategory category)? selectCategory,
    TResult Function()? submitNotification,
    required TResult orElse(),
  }) {
    if (submitNotification != null) {
      return submitNotification();
    }
    return orElse();
  }

  @override
  @optionalTypeArgs
  TResult map<TResult extends Object?>({
    required TResult Function(_Initialize value) initialize,
    required TResult Function(_ChangeMonth value) changeMonth,
    required TResult Function(_SelectDate value) selectDate,
    required TResult Function(_SelectCategory value) selectCategory,
    required TResult Function(_SubmitNotification value) submitNotification,
  }) {
    return submitNotification(this);
  }

  @override
  @optionalTypeArgs
  TResult? mapOrNull<TResult extends Object?>({
    TResult? Function(_Initialize value)? initialize,
    TResult? Function(_ChangeMonth value)? changeMonth,
    TResult? Function(_SelectDate value)? selectDate,
    TResult? Function(_SelectCategory value)? selectCategory,
    TResult? Function(_SubmitNotification value)? submitNotification,
  }) {
    return submitNotification?.call(this);
  }

  @override
  @optionalTypeArgs
  TResult maybeMap<TResult extends Object?>({
    TResult Function(_Initialize value)? initialize,
    TResult Function(_ChangeMonth value)? changeMonth,
    TResult Function(_SelectDate value)? selectDate,
    TResult Function(_SelectCategory value)? selectCategory,
    TResult Function(_SubmitNotification value)? submitNotification,
    required TResult orElse(),
  }) {
    if (submitNotification != null) {
      return submitNotification(this);
    }
    return orElse();
  }
}

abstract class _SubmitNotification implements AbsenceEvent {
  const factory _SubmitNotification() = _$SubmitNotificationImpl;
}

/// @nodoc
mixin _$AbsenceState {
  int get studentId => throw _privateConstructorUsedError;
  DateTime? get selectedMonth => throw _privateConstructorUsedError;
  DateTime? get selectedDate => throw _privateConstructorUsedError;
  AbsenceCategory? get selectedCategory => throw _privateConstructorUsedError;
  List<DateTime> get markedDates => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isSubmitting => throw _privateConstructorUsedError;
  bool get isSuccess => throw _privateConstructorUsedError;
  String? get error => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $AbsenceStateCopyWith<AbsenceState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AbsenceStateCopyWith<$Res> {
  factory $AbsenceStateCopyWith(
          AbsenceState value, $Res Function(AbsenceState) then) =
      _$AbsenceStateCopyWithImpl<$Res, AbsenceState>;
  @useResult
  $Res call(
      {int studentId,
      DateTime? selectedMonth,
      DateTime? selectedDate,
      AbsenceCategory? selectedCategory,
      List<DateTime> markedDates,
      bool isLoading,
      bool isSubmitting,
      bool isSuccess,
      String? error});
}

/// @nodoc
class _$AbsenceStateCopyWithImpl<$Res, $Val extends AbsenceState>
    implements $AbsenceStateCopyWith<$Res> {
  _$AbsenceStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
    Object? selectedMonth = freezed,
    Object? selectedDate = freezed,
    Object? selectedCategory = freezed,
    Object? markedDates = null,
    Object? isLoading = null,
    Object? isSubmitting = null,
    Object? isSuccess = null,
    Object? error = freezed,
  }) {
    return _then(_value.copyWith(
      studentId: null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
      selectedMonth: freezed == selectedMonth
          ? _value.selectedMonth
          : selectedMonth // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedDate: freezed == selectedDate
          ? _value.selectedDate
          : selectedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedCategory: freezed == selectedCategory
          ? _value.selectedCategory
          : selectedCategory // ignore: cast_nullable_to_non_nullable
              as AbsenceCategory?,
      markedDates: null == markedDates
          ? _value.markedDates
          : markedDates // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _value.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      isSuccess: null == isSuccess
          ? _value.isSuccess
          : isSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$AbsenceStateImplCopyWith<$Res>
    implements $AbsenceStateCopyWith<$Res> {
  factory _$$AbsenceStateImplCopyWith(
          _$AbsenceStateImpl value, $Res Function(_$AbsenceStateImpl) then) =
      __$$AbsenceStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int studentId,
      DateTime? selectedMonth,
      DateTime? selectedDate,
      AbsenceCategory? selectedCategory,
      List<DateTime> markedDates,
      bool isLoading,
      bool isSubmitting,
      bool isSuccess,
      String? error});
}

/// @nodoc
class __$$AbsenceStateImplCopyWithImpl<$Res>
    extends _$AbsenceStateCopyWithImpl<$Res, _$AbsenceStateImpl>
    implements _$$AbsenceStateImplCopyWith<$Res> {
  __$$AbsenceStateImplCopyWithImpl(
      _$AbsenceStateImpl _value, $Res Function(_$AbsenceStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? studentId = null,
    Object? selectedMonth = freezed,
    Object? selectedDate = freezed,
    Object? selectedCategory = freezed,
    Object? markedDates = null,
    Object? isLoading = null,
    Object? isSubmitting = null,
    Object? isSuccess = null,
    Object? error = freezed,
  }) {
    return _then(_$AbsenceStateImpl(
      studentId: null == studentId
          ? _value.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
      selectedMonth: freezed == selectedMonth
          ? _value.selectedMonth
          : selectedMonth // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedDate: freezed == selectedDate
          ? _value.selectedDate
          : selectedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedCategory: freezed == selectedCategory
          ? _value.selectedCategory
          : selectedCategory // ignore: cast_nullable_to_non_nullable
              as AbsenceCategory?,
      markedDates: null == markedDates
          ? _value._markedDates
          : markedDates // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _value.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      isSuccess: null == isSuccess
          ? _value.isSuccess
          : isSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _value.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$AbsenceStateImpl extends _AbsenceState {
  const _$AbsenceStateImpl(
      {required this.studentId,
      required this.selectedMonth,
      required this.selectedDate,
      required this.selectedCategory,
      required final List<DateTime> markedDates,
      required this.isLoading,
      required this.isSubmitting,
      required this.isSuccess,
      required this.error})
      : _markedDates = markedDates,
        super._();

  @override
  final int studentId;
  @override
  final DateTime? selectedMonth;
  @override
  final DateTime? selectedDate;
  @override
  final AbsenceCategory? selectedCategory;
  final List<DateTime> _markedDates;
  @override
  List<DateTime> get markedDates {
    if (_markedDates is EqualUnmodifiableListView) return _markedDates;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_markedDates);
  }

  @override
  final bool isLoading;
  @override
  final bool isSubmitting;
  @override
  final bool isSuccess;
  @override
  final String? error;

  @override
  String toString() {
    return 'AbsenceState(studentId: $studentId, selectedMonth: $selectedMonth, selectedDate: $selectedDate, selectedCategory: $selectedCategory, markedDates: $markedDates, isLoading: $isLoading, isSubmitting: $isSubmitting, isSuccess: $isSuccess, error: $error)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AbsenceStateImpl &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.selectedMonth, selectedMonth) ||
                other.selectedMonth == selectedMonth) &&
            (identical(other.selectedDate, selectedDate) ||
                other.selectedDate == selectedDate) &&
            (identical(other.selectedCategory, selectedCategory) ||
                other.selectedCategory == selectedCategory) &&
            const DeepCollectionEquality()
                .equals(other._markedDates, _markedDates) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSubmitting, isSubmitting) ||
                other.isSubmitting == isSubmitting) &&
            (identical(other.isSuccess, isSuccess) ||
                other.isSuccess == isSuccess) &&
            (identical(other.error, error) || other.error == error));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      studentId,
      selectedMonth,
      selectedDate,
      selectedCategory,
      const DeepCollectionEquality().hash(_markedDates),
      isLoading,
      isSubmitting,
      isSuccess,
      error);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AbsenceStateImplCopyWith<_$AbsenceStateImpl> get copyWith =>
      __$$AbsenceStateImplCopyWithImpl<_$AbsenceStateImpl>(this, _$identity);
}

abstract class _AbsenceState extends AbsenceState {
  const factory _AbsenceState(
      {required final int studentId,
      required final DateTime? selectedMonth,
      required final DateTime? selectedDate,
      required final AbsenceCategory? selectedCategory,
      required final List<DateTime> markedDates,
      required final bool isLoading,
      required final bool isSubmitting,
      required final bool isSuccess,
      required final String? error}) = _$AbsenceStateImpl;
  const _AbsenceState._() : super._();

  @override
  int get studentId;
  @override
  DateTime? get selectedMonth;
  @override
  DateTime? get selectedDate;
  @override
  AbsenceCategory? get selectedCategory;
  @override
  List<DateTime> get markedDates;
  @override
  bool get isLoading;
  @override
  bool get isSubmitting;
  @override
  bool get isSuccess;
  @override
  String? get error;
  @override
  @JsonKey(ignore: true)
  _$$AbsenceStateImplCopyWith<_$AbsenceStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
