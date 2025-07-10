import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'stop_event.dart';

part 'stop_state.dart';

part 'stop_bloc.freezed.dart';

@Injectable()
class StopBloc extends Bloc<StopEvent, StopState> with LogMixin {
  StopBloc(this._getStopsUseCase) : super(const StopState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<StopEvent>((event, emit) async {
     if (event is _Started) {
        await _initial(event, emit);
      } else if (event is _FetchAllStop) {
        await _fetchAllStops(event, emit);
      } else if (event is _WithAllStops) {
        await _withAllStops(event, emit);
      }
    });
  }

  final GetStopsUseCase _getStopsUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;
  _withAllStops(_WithAllStops e, Emitter<StopState> emit) {
    emit(StopState.loading());

    // Group students by their tripStopId for quick lookup
    final studentsByStopId = <int, List<RideStudent>>{};
    for (var student in e.students) {
      studentsByStopId.putIfAbsent(student.tripStop?.id ?? 0, () => []).add(student);
    }

    // Update stops with their respective students
    final updatedStops = e.stops.map((stop) {
      final updatedStudents = List.of(stop.students)
        ..addAll(studentsByStopId[stop.id] ?? []);
      return stop.copyWith(students: updatedStudents);
    }).toList();

    emit(StopState.loaded(RideRoutes(stops: updatedStops)));
  }

  _fetchAllStops(_FetchAllStop e, Emitter<StopState> emit) async {
    emit(StopState.loading());
    // await runBlocCatching(action: () async {
    //   logD("Fetching stops for rideId: ${e.rideId}");
    //   final response =
    //       await _getStopsUseCase.execute(GetStopsInput(rideId: e.rideId));
    //   emit(StopState.loaded(response.rideRoutes));
    // }, doOnError: (e) async {
    //   logE("Error : - ${exceptionMessageMapper.map(e)}");
    //   emit(StopState.error(exceptionMessageMapper.map(e)));
    // });
  }

  _initial(_Started e, Emitter<StopState> emit) {}
}
