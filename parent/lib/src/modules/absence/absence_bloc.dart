import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';

part 'absence_event.dart';

part 'absence_state.dart';

part 'absence_bloc.freezed.dart';

@Injectable()
class AbsenceBloc extends Bloc<AbsenceEvent, AbsenceState> {
  AbsenceBloc(this._submitAbsenceUseCase) : super(AbsenceState.initial()) {
    on<_Initialize>(_onInitialize);
    on<_ChangeMonth>(_onChangeMonth);
    on<_SelectDate>(_onSelectDate);
    on<_SelectCategory>(_onSelectCategory);
    on<_SubmitNotification>(_onSubmitNotification);
  }

  final SubmitAbsenceUseCase _submitAbsenceUseCase;

  // final GetMarkedDatesUseCase _getMarkedDatesUseCase;

  Future<void> _onInitialize(
    _Initialize event,
    Emitter<AbsenceState> emit,
  ) async {
    emit(state.copyWith(
      isLoading: true,
      studentId: event.studentId,
    ));

    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    try {
      // final markedDates = await _getMarkedDatesUseCase.execute(event.studentId, currentMonth);
      // emit(state.copyWith(
      //   isLoading: false,
      //   selectedMonth: currentMonth,
      //   markedDates: markedDates,
      //   selectedDate: now,
      // ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
        selectedMonth: currentMonth,
        selectedDate: now,
      ));
    }
  }

  Future<void> _onChangeMonth(
    _ChangeMonth event,
    Emitter<AbsenceState> emit,
  ) async {
    emit(state.copyWith(isLoading: true));

    try {
      // final markedDates = await _getMarkedDatesUseCase.execute(
      //   state.studentId,
      //   event.month,
      // );
      // emit(state.copyWith(
      //   isLoading: false,
      //   selectedMonth: event.month,
      //   markedDates: markedDates,
      // ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        error: e.toString(),
      ));
    }
  }

  void _onSelectDate(
    _SelectDate event,
    Emitter<AbsenceState> emit,
  ) {
    emit(state.copyWith(selectedDate: event.date));
  }

  void _onSelectCategory(
    _SelectCategory event,
    Emitter<AbsenceState> emit,
  ) {
    emit(state.copyWith(selectedCategory: event.category));
  }

  Future<void> _onSubmitNotification(
    _SubmitNotification event,
    Emitter<AbsenceState> emit,
  ) async {
    if (state.selectedDate == null || state.selectedCategory == null) {
      emit(state.copyWith(
        error: 'Please select both date and category',
      ));
      return;
    }

    emit(state.copyWith(isSubmitting: true));

    try {
      final notification = Absence(
        date: state.selectedDate!,
        category: state.selectedCategory!,
        studentId: state.studentId,
      );

      final success = await _submitAbsenceUseCase
          .execute(SubmitAbsenceInput(absence: notification));

      // if (success) {
      //   emit(state.copyWith(
      //     isSubmitting: false,
      //     isSuccess: true,
      //   ));
      // } else {
      //   emit(state.copyWith(
      //     isSubmitting: false,
      //     error: 'Failed to submit notification',
      //   ));
      // }
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        error: e.toString(),
      ));
    }
  }
}
