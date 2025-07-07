// presentation/bloc/bus_trips/bus_trips_bloc.dart
import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'bus_trips_event.dart';

part 'bus_trips_state.dart';

part 'bus_trips_bloc.freezed.dart';

@Injectable()
class BusTripsBloc extends Bloc<BusTripsEvent, BusTripsState> {
  final GetRidesUseCase _getRidesUseCase;
  final UserRoleUseCase _roleUseCase;
  Iterable<Trip> query = [];

  //StreamSubscription? _busTripsSubscription;

  BusTripsBloc(this._roleUseCase, this._getRidesUseCase)
      : super(const BusTripsState.initial()) {
    on<BusTripsEvent>((event, emit) async {
      switch (event) {
        case _Started _:
          await _onStarted(event, emit);
          break;
        case _RefreshRequested _:
          await _onRefreshRequested(emit);
          break;
        case _TripsReceived(:final trips):
          _onTripsReceived(_TripsReceived(trips), emit);
          break;
        case _StreamSubscriptionRequested _:
          // _onStreamSubscriptionRequested(emit);
          break;
      }
    });
  }

  Future<void> _onStarted(_Started event, Emitter<BusTripsState> emit) async {
    emit(const BusTripsState.loading());
    return runBlocCatching(action: () async {
      final response = await _getRidesUseCase.execute(GetRidesInput(
          schoolId: getSchoolId(_roleUseCase), page: 1, perPage: 20, status: Status.started));
      //query = response.rides;
      //var resultSet = query.take(e.pageSize + 1).toList();
      if (response.rides.isNotEmpty) {
        emit(Loaded(response.rides));
      } else {
        emit(Empty());
      }
    });
  }

  Future<void> _onRefreshRequested(Emitter<BusTripsState> emit) async {
    // emit(const BusTripsState.loading());
    // final result = await getBusTrips();
    // result.fold(
    //   (failure) => emit(BusTripsState.error(failure.message)),
    //   (trips) => emit(BusTripsState.loaded(trips)),
    // );
  }

  void _onTripsReceived(
    _TripsReceived event,
    Emitter<BusTripsState> emit,
  ) {
    emit(BusTripsState.loaded(event.trips));
  }

// void _onStreamSubscriptionRequested(Emitter<BusTripsState> emit) {
//   _busTripsSubscription?.cancel();
//   _busTripsSubscription = getBusTripsStream().listen(
//     (result) {
//       result.fold(
//         (failure) => add(BusTripsEvent.tripsReceived([])),
//         // Empty list on failure
//         (trips) => add(BusTripsEvent.tripsReceived(trips)),
//       );
//     },
//   );
// }

// @override
// Future<void> close() {
//   //_busTripsSubscription?.cancel();
//   return super.close();
// }
}
