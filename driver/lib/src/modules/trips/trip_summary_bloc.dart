import 'package:collection/collection.dart';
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
    switch (event) {
      case _FetchTrips():
        await _fetchTrips(event, emit);
        break;
      case _StartRide():
        await _startRide(event, emit);
        break;
    }
  }

  Future<void> _fetchTrips(
      _FetchTrips event, Emitter<TripSummaryState> emit) async {
    emit(const TripSummaryState.loading());

    try {
      final result = await _getCurrentDriverTripsUseCase.execute(
          GetCurrentDriverTripInput(
              status: Status.scheduled, page: 1, perPage: 10));
      // final currentLocation = await _getBusLocationUseCase();
// can you sort the rides by date?
      final sortedRides =
          result.rides.sortedBy((ride) => ride.scheduledAt ?? DateTime(0));
      // Calculate the timing range (start time to end time) for each ride
      final ridesWithTimings = sortedRides.map((ride) {
        final startTime = ride.scheduledAt;
        String timing = 'N/A';

        if (startTime != null && ride.route?.totalDurationText != null) {
          final endTime = calculateEndTime(startTime, ride.route!.totalDurationText!);
          final formattedStart = formatTimeToAmPm(startTime);
          final formattedEnd = formatTimeToAmPm(endTime);
          timing = '$formattedStart - $formattedEnd';
        }

        return ride.copyWith(timing: timing);
      }).toList();

      if (result.rides.isEmpty) {
        emit(const TripSummaryState.empty());
        return;
      } else {
        emit(TripSummaryState.loaded(
          driverName: 'Tom Crv',
          busId: 'Bus #24',
          trips: ridesWithTimings,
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

  DateTime calculateEndTime(DateTime startTime, String durationText) {
    // Parse duration text like "30 mins" or "1 hr 15 mins"
    int minutes = 0;

    if (durationText.contains('h')) {
      final parts = durationText.split('h');
      final hours = int.tryParse(parts[0].trim()) ?? 0;
      minutes += hours * 60;

      if (parts.length > 1 && parts[1].contains('min')) {
        final minPart = parts[1].trim().split('min')[0].trim();
        minutes += int.tryParse(minPart) ?? 0;
      }
    } else if (durationText.contains('min')) {
      final minPart = durationText.split('min')[0].trim();
      minutes += int.tryParse(minPart) ?? 0;
    }

    return startTime.add(Duration(minutes: minutes));
  }

  String formatTimeToAmPm(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final amPm = time.hour >= 12 ? 'PM' : 'AM';
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute $amPm';
  }

}
