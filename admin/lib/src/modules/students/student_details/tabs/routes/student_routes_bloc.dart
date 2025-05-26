import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'student_routes_event.dart';
part 'student_routes_state.dart';
part 'student_routes_bloc.freezed.dart';

@Injectable()
class StudentRoutesBloc extends Bloc<StudentRoutesEvent, StudentRoutesState> with LogMixin {

  final GetRouteUseCase _getRouteDetailUseCase;

  StudentRoutesBloc(this._getRouteDetailUseCase) : super(const StudentRoutesState.initial()) {
    on<_fetchStudentRoutes>(_onFetchRouteDetail);
  }

  Future<void> _onFetchRouteDetail(
      _fetchStudentRoutes event,
      Emitter<StudentRoutesState> emit,
      ) async {
    emit(const StudentRoutesState.loading());

    try {
      final response = await _getRouteDetailUseCase.execute(
        GetRouteInput(routeId: event.routeId),
      );

      emit(StudentRoutesState.loaded(routeDetail: response.route));
    } catch (e) {
      logE("Error fetching route details: $e");
      emit(StudentRoutesState.error(message: e.toString()));
    }
  }
}
