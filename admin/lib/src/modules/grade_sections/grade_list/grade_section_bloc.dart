import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'grade_section_event.dart';

part 'grade_section_state.dart';

part 'grade_section_bloc.freezed.dart';

@Injectable()
class GradeSectionBloc extends Bloc<GradeSectionEvent, GradeSectionState>
    with LogMixin {
  GradeSectionBloc(this._getGradesUseCase, this._roleUseCase)
      : super(const GradeSectionState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<GradeSectionEvent>((event, emit) async {
      switch (event) {
        case _Started _:
          await _initial(event, emit);
        case _GetGrades _:
          await _fetchAllGrade(event, emit);
      }
    });
  }

  final GetGradesUseCase _getGradesUseCase;
  final UserRoleUseCase _roleUseCase;
  Iterable<Grade> query = [];
  late final ExceptionMessageMapper exceptionMessageMapper;

  _initial(e, Emitter<GradeSectionState> emit) {}

  _fetchAllGrade(e, Emitter<GradeSectionState> emit) {
    return runBlocCatching(action: () async {
      final schoolId = getSchoolId(_roleUseCase);
      final response = await _getGradesUseCase.execute(GetGradesInput(
          schoolId: schoolId,
          scheduleId: e.searchQuery,
          page: int.tryParse(e.pageToken ?? "1") ?? 1,
          perPage: e.pageSize));
      query = response.grades;
      var resultSet = query.take(e.pageSize + 1).toList();
      logD("resultSet : - ${response.nextPageToken}");
      if (resultSet.isNotEmpty) {
        emit(GradeSectionStateLoaded(
            PaginatedList(
                items: resultSet, nextPageToken: response.nextPageToken),
            schoolId));
      } else {
        emit(GradeSectionState.empty(getSchoolId(_roleUseCase)));
      }
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      emit(GradeSectionState.error(exceptionMessageMapper.map(e)));
    });
  }
}
