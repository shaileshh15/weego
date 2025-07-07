import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'student_profile_event.dart';

part 'student_profile_state.dart';

part 'student_profile_bloc.freezed.dart';

@injectable
class StudentProfileBloc
    extends Bloc<StudentProfileEvent, StudentProfileState> {
  // final GetStudentProfileUseCase _getStudentProfileUseCase;
  final SendAbsenceNotificationUseCase _sendAbsenceNotificationUseCase;
  final GetStudentUseCase _getStudentUseCase;

  StudentProfileBloc(
    this._sendAbsenceNotificationUseCase, this._getStudentUseCase,
  ) : super(const StudentProfileState.initial()) {
    on<_LoadStudentProfile>(_onLoadStudentProfile);
    on<_SendAbsenceNotification>(_onSendAbsenceNotification);
  }

  Future<void> _onLoadStudentProfile(
    _LoadStudentProfile event,
    Emitter<StudentProfileState> emit,
  ) async {
    emit(const StudentProfileState.loading());
    try {
      //final profile = await _getStudentUseCase.execute(GetStudentInput(schoolId: null, studentId: event.studentId));
      emit(StudentProfileState.loaded(event.studentInfo ?? StudentInfo()));
    } catch (e) {
      emit(StudentProfileState.error(e.toString()));
    }
  }

  Future<void> _onSendAbsenceNotification(
    _SendAbsenceNotification event,
    Emitter<StudentProfileState> emit,
  ) async {
    final currentState = state;
    if (currentState is! Loaded) return;

    emit(StudentProfileState.loading());
    try {
      await _sendAbsenceNotificationUseCase
          .execute(SendAbsenceNotificationInput(studentIds: [event.studentId]));
      // emit(StudentProfileState.notificationSent(
      //     currentState.studentProfile
      // ));
      emit(StudentProfileState.notificationSent(currentState.studentProfile, ""));
    } catch (e) {
      emit(StudentProfileState.notificationError(
        currentState.studentProfile,
        e.toString(),
      ));
    }
  }
}
