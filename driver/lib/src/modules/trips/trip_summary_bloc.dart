import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:domain/domain.dart';

part 'trip_summary_event.dart';

part 'trip_summary_state.dart';

part 'trip_summary_bloc.freezed.dart';

@injectable
class TripSummaryBloc extends Bloc<TripSummaryEvent, TripSummaryState> {
  final GetCurrentDriverTripUseCase _getCurrentDriverTripsUseCase;

  // final GetBusLocationUseCase _getBusLocationUseCase;

  TripSummaryBloc(
    this._getCurrentDriverTripsUseCase,
    // this._getBusLocationUseCase,
  ) : super(const TripSummaryState.initial()) {
    on<TripSummaryEvent>(_mapEventToState);
  }

  Future<void> _mapEventToState(
    TripSummaryEvent event,
    Emitter<TripSummaryState> emit,
  ) async {
    await event.map(
      fetchTrips: (e) => _fetchTrips(e, emit),
      startRide: (e) => _startRide(e, emit),
    );
  }

  Future<void> _fetchTrips(
      _FetchTrips event, Emitter<TripSummaryState> emit) async {
    emit(const TripSummaryState.loading());

    try {
      final result = await _getCurrentDriverTripsUseCase.execute(
          GetCurrentDriverTripInput(
              status: Status.scheduled, page: 1, perPage: 10));
      // final currentLocation = await _getBusLocationUseCase();

      if (result.rides.isEmpty) {
        emit(const TripSummaryState.empty());
        return;
      } else {
        emit(TripSummaryState.loaded(
          driverName: 'Tom Crv',
          busId: 'Bus #24',
          trips: result.rides,
          currentLocation: LatLng(0, 0),
        ));
      }
      // result.fold(
      //   (failure) => emit(TripSummaryState.error(failure.message)),
      //   (trips) => emit(TripSummaryState.loaded(
      //     driverName: 'Tom Crv',
      //     busId: 'Bus #24',
      //     trips: trips,
      //     currentLocation: currentLocation,
      //   )),
      // );
    } catch (e) {
      emit(TripSummaryState.error(e.toString()));
    }
  }

  Future<void> _startRide(
      _StartRide event, Emitter<TripSummaryState> emit) async {
    // Implementation to start the ride
  }
}
