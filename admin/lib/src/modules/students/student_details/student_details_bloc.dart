import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'student_details_event.dart';

part 'student_details_state.dart';

part 'student_details_bloc.freezed.dart';

@Injectable()
class StudentDetailsBloc extends Bloc<StudentDetailsEvent, StudentDetailsState>
    with LogMixin {
  final GetStudentUseCase _getStudentUseCase;
  final UserRoleUseCase _roleUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;

  StudentDetailsBloc(this._getStudentUseCase, this._roleUseCase)
      : super(const StudentDetailsState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<StudentDetailsEvent>((event, emit) async {
      await event.map(
        started: (e) async => _initial(e, emit),
      );
    });
  }

  _initial(_Started e, Emitter<StudentDetailsState> emit) async {
    await _fetchStudent(e, emit);
  }

  _fetchStudent(_Started e, Emitter<StudentDetailsState> emit) async {
    emit(const StudentDetailsState.loading());
    await runBlocCatching(
      action: () async {
        final result = await _getStudentUseCase
            .execute(GetStudentInput(schoolId: getSchoolId(_roleUseCase), studentId: e.studentId));
        emit(StudentDetailsState.loaded(result.students));
      },
      doOnError: (e) async {
        logE("Error : - ${exceptionMessageMapper.map(e)}");
        emit(StudentDetailsState.error(exceptionMessageMapper.map(e)));
      },
    );
  }
}
