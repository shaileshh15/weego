part of 'absence_bloc.dart';

@freezed
sealed class AbsenceState with _$AbsenceState {
  const AbsenceState._();

  const factory AbsenceState({
    required int studentId,
    required DateTime? selectedMonth,
    required DateTime? selectedDate,
    required AbsenceCategory? selectedCategory,
    required List<DateTime> markedDates,
    required bool isLoading,
    required bool isSubmitting,
    required bool isSuccess,
    required String? error,
  }) = _AbsenceState;

  factory AbsenceState.initial() => const AbsenceState(
    studentId: 0,
    selectedMonth: null,
    selectedDate: null,
    selectedCategory: null,
    markedDates: [],
    isLoading: false,
    isSubmitting: false,
    isSuccess: false,
    error: null,
  );

  String get formattedSelectedDate => selectedDate != null
      ? '${selectedDate!.day} ${DateFormat('MMMM').format(selectedDate!)} ${selectedDate!.year}'
      : '';
}
