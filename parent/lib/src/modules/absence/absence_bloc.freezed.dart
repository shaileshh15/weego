// dart format width=80
// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'absence_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AbsenceEvent {
  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is AbsenceEvent);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AbsenceEvent()';
  }
}

/// @nodoc
class $AbsenceEventCopyWith<$Res> {
  $AbsenceEventCopyWith(AbsenceEvent _, $Res Function(AbsenceEvent) __);
}

/// @nodoc

class _Initialize implements AbsenceEvent {
  const _Initialize(this.studentId);

  final int studentId;

  /// Create a copy of AbsenceEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$InitializeCopyWith<_Initialize> get copyWith =>
      __$InitializeCopyWithImpl<_Initialize>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _Initialize &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId));
  }

  @override
  int get hashCode => Object.hash(runtimeType, studentId);

  @override
  String toString() {
    return 'AbsenceEvent.initialize(studentId: $studentId)';
  }
}

/// @nodoc
abstract mixin class _$InitializeCopyWith<$Res>
    implements $AbsenceEventCopyWith<$Res> {
  factory _$InitializeCopyWith(
          _Initialize value, $Res Function(_Initialize) _then) =
      __$InitializeCopyWithImpl;
  @useResult
  $Res call({int studentId});
}

/// @nodoc
class __$InitializeCopyWithImpl<$Res> implements _$InitializeCopyWith<$Res> {
  __$InitializeCopyWithImpl(this._self, this._then);

  final _Initialize _self;
  final $Res Function(_Initialize) _then;

  /// Create a copy of AbsenceEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? studentId = null,
  }) {
    return _then(_Initialize(
      null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
    ));
  }
}

/// @nodoc

class _ChangeMonth implements AbsenceEvent {
  const _ChangeMonth(this.month);

  final DateTime month;

  /// Create a copy of AbsenceEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$ChangeMonthCopyWith<_ChangeMonth> get copyWith =>
      __$ChangeMonthCopyWithImpl<_ChangeMonth>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _ChangeMonth &&
            (identical(other.month, month) || other.month == month));
  }

  @override
  int get hashCode => Object.hash(runtimeType, month);

  @override
  String toString() {
    return 'AbsenceEvent.changeMonth(month: $month)';
  }
}

/// @nodoc
abstract mixin class _$ChangeMonthCopyWith<$Res>
    implements $AbsenceEventCopyWith<$Res> {
  factory _$ChangeMonthCopyWith(
          _ChangeMonth value, $Res Function(_ChangeMonth) _then) =
      __$ChangeMonthCopyWithImpl;
  @useResult
  $Res call({DateTime month});
}

/// @nodoc
class __$ChangeMonthCopyWithImpl<$Res> implements _$ChangeMonthCopyWith<$Res> {
  __$ChangeMonthCopyWithImpl(this._self, this._then);

  final _ChangeMonth _self;
  final $Res Function(_ChangeMonth) _then;

  /// Create a copy of AbsenceEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? month = null,
  }) {
    return _then(_ChangeMonth(
      null == month
          ? _self.month
          : month // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _SelectDate implements AbsenceEvent {
  const _SelectDate(this.date);

  final DateTime date;

  /// Create a copy of AbsenceEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SelectDateCopyWith<_SelectDate> get copyWith =>
      __$SelectDateCopyWithImpl<_SelectDate>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SelectDate &&
            (identical(other.date, date) || other.date == date));
  }

  @override
  int get hashCode => Object.hash(runtimeType, date);

  @override
  String toString() {
    return 'AbsenceEvent.selectDate(date: $date)';
  }
}

/// @nodoc
abstract mixin class _$SelectDateCopyWith<$Res>
    implements $AbsenceEventCopyWith<$Res> {
  factory _$SelectDateCopyWith(
          _SelectDate value, $Res Function(_SelectDate) _then) =
      __$SelectDateCopyWithImpl;
  @useResult
  $Res call({DateTime date});
}

/// @nodoc
class __$SelectDateCopyWithImpl<$Res> implements _$SelectDateCopyWith<$Res> {
  __$SelectDateCopyWithImpl(this._self, this._then);

  final _SelectDate _self;
  final $Res Function(_SelectDate) _then;

  /// Create a copy of AbsenceEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? date = null,
  }) {
    return _then(_SelectDate(
      null == date
          ? _self.date
          : date // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc

class _SelectCategory implements AbsenceEvent {
  const _SelectCategory(this.category);

  final AbsenceCategory category;

  /// Create a copy of AbsenceEvent
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$SelectCategoryCopyWith<_SelectCategory> get copyWith =>
      __$SelectCategoryCopyWithImpl<_SelectCategory>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _SelectCategory &&
            (identical(other.category, category) ||
                other.category == category));
  }

  @override
  int get hashCode => Object.hash(runtimeType, category);

  @override
  String toString() {
    return 'AbsenceEvent.selectCategory(category: $category)';
  }
}

/// @nodoc
abstract mixin class _$SelectCategoryCopyWith<$Res>
    implements $AbsenceEventCopyWith<$Res> {
  factory _$SelectCategoryCopyWith(
          _SelectCategory value, $Res Function(_SelectCategory) _then) =
      __$SelectCategoryCopyWithImpl;
  @useResult
  $Res call({AbsenceCategory category});
}

/// @nodoc
class __$SelectCategoryCopyWithImpl<$Res>
    implements _$SelectCategoryCopyWith<$Res> {
  __$SelectCategoryCopyWithImpl(this._self, this._then);

  final _SelectCategory _self;
  final $Res Function(_SelectCategory) _then;

  /// Create a copy of AbsenceEvent
  /// with the given fields replaced by the non-null parameter values.
  @pragma('vm:prefer-inline')
  $Res call({
    Object? category = null,
  }) {
    return _then(_SelectCategory(
      null == category
          ? _self.category
          : category // ignore: cast_nullable_to_non_nullable
              as AbsenceCategory,
    ));
  }
}

/// @nodoc

class _SubmitNotification implements AbsenceEvent {
  const _SubmitNotification();

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType && other is _SubmitNotification);
  }

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() {
    return 'AbsenceEvent.submitNotification()';
  }
}

/// @nodoc
mixin _$AbsenceState {
  int get studentId;
  DateTime? get selectedMonth;
  DateTime? get selectedDate;
  AbsenceCategory? get selectedCategory;
  List<DateTime> get markedDates;
  bool get isLoading;
  bool get isSubmitting;
  bool get isSuccess;
  String? get error;

  /// Create a copy of AbsenceState
  /// with the given fields replaced by the non-null parameter values.
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  $AbsenceStateCopyWith<AbsenceState> get copyWith =>
      _$AbsenceStateCopyWithImpl<AbsenceState>(
          this as AbsenceState, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is AbsenceState &&
            (identical(other.studentId, studentId) ||
                other.studentId == studentId) &&
            (identical(other.selectedMonth, selectedMonth) ||
                other.selectedMonth == selectedMonth) &&
            (identical(other.selectedDate, selectedDate) ||
                other.selectedDate == selectedDate) &&
            (identical(other.selectedCategory, selectedCategory) ||
                other.selectedCategory == selectedCategory) &&
            const DeepCollectionEquality()
                .equals(other.markedDates, markedDates) &&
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
      const DeepCollectionEquality().hash(markedDates),
      isLoading,
      isSubmitting,
      isSuccess,
      error);

  @override
  String toString() {
    return 'AbsenceState(studentId: $studentId, selectedMonth: $selectedMonth, selectedDate: $selectedDate, selectedCategory: $selectedCategory, markedDates: $markedDates, isLoading: $isLoading, isSubmitting: $isSubmitting, isSuccess: $isSuccess, error: $error)';
  }
}

/// @nodoc
abstract mixin class $AbsenceStateCopyWith<$Res> {
  factory $AbsenceStateCopyWith(
          AbsenceState value, $Res Function(AbsenceState) _then) =
      _$AbsenceStateCopyWithImpl;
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
class _$AbsenceStateCopyWithImpl<$Res> implements $AbsenceStateCopyWith<$Res> {
  _$AbsenceStateCopyWithImpl(this._self, this._then);

  final AbsenceState _self;
  final $Res Function(AbsenceState) _then;

  /// Create a copy of AbsenceState
  /// with the given fields replaced by the non-null parameter values.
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
    return _then(_self.copyWith(
      studentId: null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
      selectedMonth: freezed == selectedMonth
          ? _self.selectedMonth
          : selectedMonth // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedDate: freezed == selectedDate
          ? _self.selectedDate
          : selectedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedCategory: freezed == selectedCategory
          ? _self.selectedCategory
          : selectedCategory // ignore: cast_nullable_to_non_nullable
              as AbsenceCategory?,
      markedDates: null == markedDates
          ? _self.markedDates
          : markedDates // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      isSuccess: null == isSuccess
          ? _self.isSuccess
          : isSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _AbsenceState extends AbsenceState {
  const _AbsenceState(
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

  /// Create a copy of AbsenceState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @JsonKey(includeFromJson: false, includeToJson: false)
  @pragma('vm:prefer-inline')
  _$AbsenceStateCopyWith<_AbsenceState> get copyWith =>
      __$AbsenceStateCopyWithImpl<_AbsenceState>(this, _$identity);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _AbsenceState &&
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

  @override
  String toString() {
    return 'AbsenceState(studentId: $studentId, selectedMonth: $selectedMonth, selectedDate: $selectedDate, selectedCategory: $selectedCategory, markedDates: $markedDates, isLoading: $isLoading, isSubmitting: $isSubmitting, isSuccess: $isSuccess, error: $error)';
  }
}

/// @nodoc
abstract mixin class _$AbsenceStateCopyWith<$Res>
    implements $AbsenceStateCopyWith<$Res> {
  factory _$AbsenceStateCopyWith(
          _AbsenceState value, $Res Function(_AbsenceState) _then) =
      __$AbsenceStateCopyWithImpl;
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
class __$AbsenceStateCopyWithImpl<$Res>
    implements _$AbsenceStateCopyWith<$Res> {
  __$AbsenceStateCopyWithImpl(this._self, this._then);

  final _AbsenceState _self;
  final $Res Function(_AbsenceState) _then;

  /// Create a copy of AbsenceState
  /// with the given fields replaced by the non-null parameter values.
  @override
  @pragma('vm:prefer-inline')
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
    return _then(_AbsenceState(
      studentId: null == studentId
          ? _self.studentId
          : studentId // ignore: cast_nullable_to_non_nullable
              as int,
      selectedMonth: freezed == selectedMonth
          ? _self.selectedMonth
          : selectedMonth // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedDate: freezed == selectedDate
          ? _self.selectedDate
          : selectedDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      selectedCategory: freezed == selectedCategory
          ? _self.selectedCategory
          : selectedCategory // ignore: cast_nullable_to_non_nullable
              as AbsenceCategory?,
      markedDates: null == markedDates
          ? _self._markedDates
          : markedDates // ignore: cast_nullable_to_non_nullable
              as List<DateTime>,
      isLoading: null == isLoading
          ? _self.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSubmitting: null == isSubmitting
          ? _self.isSubmitting
          : isSubmitting // ignore: cast_nullable_to_non_nullable
              as bool,
      isSuccess: null == isSuccess
          ? _self.isSuccess
          : isSuccess // ignore: cast_nullable_to_non_nullable
              as bool,
      error: freezed == error
          ? _self.error
          : error // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

// dart format on
