import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'trip_event.dart';

part 'trip_state.dart';

part 'trip_bloc.freezed.dart';

@injectable
class TripBloc extends Bloc<TripEvent, TripState> {
  TripBloc(this._getRideUseCase, this._getParentChildrenUseCase)
      : super(const TripState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<TripEvent>((event, emit) async {
      switch (event) {
        case _FetchTripDetails():
          await _onFetchTripDetails(event, emit);
      }
    });
  }

  final GetRideUseCase _getRideUseCase;
  final GetParentChildrenUseCase _getParentChildrenUseCase;

  late final ExceptionMessageMapper exceptionMessageMapper;

  Future<void> _onFetchTripDetails(
      _FetchTripDetails event, Emitter<TripState> emit) async {
    emit(const TripState.loading());

    try {
      final children =
          await _getParentChildrenUseCase.execute(GetParentChildrenInput(
        status: [Status.scheduled, Status.started],
        perPage: 10,
        page: 1,
      ));

      final child = children.children.firstWhereOrNull(
          (element) => element.student?.id == event.studentId);

      if (child == null) {
        if (!emit.isDone) {
          emit(TripState.empty('No trip scheduled found.'));
        }
      } else {
        final result = await _getRideUseCase
            .execute(GetRideInput(rideId: child.trip?.id ?? 0));
        if (!emit.isDone) {
          emit(TripState.loaded(
              child,
              result.ride,
              Location(
                latitude: result.ride.stops.first.latitude,
                longitude: result.ride.stops.first.latitude,
              )));
        }
      }
    } on AppException catch (error, stackTrace) {
      if (!emit.isDone) {
        emit(TripState.error(exceptionMessageMapper.map(error)));
      }
    }
  }
}
