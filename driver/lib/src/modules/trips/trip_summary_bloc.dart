import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';

part 'trip_summary_event.dart';

part 'trip_summary_state.dart';

part 'trip_summary_bloc.freezed.dart';

@Injectable()
class TripSummaryBloc extends Bloc<TripSummaryEvent, TripSummaryState> {
  final GetCurrentDriverTripUseCase _getCurrentDriverTripsUseCase;
  final GetUserInfoUseCase _getCurrentUserInfoUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;

  TripSummaryBloc(
    this._getCurrentDriverTripsUseCase, this._getCurrentUserInfoUseCase,
  ) : super(const TripSummaryState.initial()) {
    exceptionMessageMapper = ExceptionMessageMapper();
    on<TripSummaryEvent>(_mapEventToState);
    on<_ExpandTrip>(_expandedTripIndexChanged);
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
              status: [Status.scheduled, Status.started], page: 1, perPage: 10));
      if (result.rides.isEmpty) {
        emit(const TripSummaryState.empty());
        return;
      }
      // Sort rides by scheduled time - earliest first
      final sortedRides = result.rides.toList()
        ..sort((a, b) {
          final aTime = a.scheduledAt ?? DateTime(0);
          final bTime = b.scheduledAt ?? DateTime(0);
          return aTime.compareTo(bTime);
        });
      // Calculate the timing range (start time to end time) for each ride
      final ridesWithTimings = sortedRides.map((ride) {
        final startTime = ride.scheduledAt;
        String timing = 'N/A';

        if (startTime != null && ride.route?.totalDurationText != null) {
          final endTime = calculateEndTime(startTime, ride.route?.totalDurationText ?? '');
          final formattedStart = formatTimeToAmPm(startTime);
          final formattedEnd = formatTimeToAmPm(endTime);
          timing = '$formattedStart - $formattedEnd';
        }

        return ride.copyWith(timing: timing);
      }).toList();

      final ridesWithSequenceValidation = _validateTripSequence(ridesWithTimings);
      final currentUser = _getCurrentUserInfoUseCase.execute(
          const GetUserInfoInput());
      if (result.rides.isEmpty) {
        emit(const TripSummaryState.empty());
        return;
      } else {
        emit(TripSummaryState.loaded(
          driverName: currentUser.userInfo.displayName,
          busId: 'Bus #24',
          trips: ridesWithSequenceValidation,
          currentLocation: LatLng(0, 0),
          expandedTripIndex: 0,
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
    } on AppException catch (e) {
      emit(TripSummaryState.error(exceptionMessageMapper.map(e)));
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


  void _expandedTripIndexChanged(_ExpandTrip event, Emitter<TripSummaryState> emit) {
      final currentState = state;
      if (currentState is Loaded) {
        emit(currentState.copyWith(expandedTripIndex: event.index));
      }
  }

  List<Trip> _validateTripSequence(List<Trip> trips) {
    if (trips.isEmpty) return trips;

    final today = DateTime.now();
    final startOfDay = DateTime(today.year, today.month, today.day);
    final endOfDay = DateTime(today.year, today.month, today.day, 23, 59, 59);

    final todayTrips = trips.where((trip) {
      final scheduledAt = trip.scheduledAt;
      return scheduledAt != null &&
          scheduledAt.isAfter(startOfDay) &&
          scheduledAt.isBefore(endOfDay);
    }).toList();

    final sortedTodayTrips = todayTrips
        .where((trip) => trip.status != 'ended' && trip.status != 'completed')
        .toList()
      ..sort((a, b) {
        final aTime = a.scheduledAt ?? DateTime(0);
        final bTime = b.scheduledAt ?? DateTime(0);
        return aTime.compareTo(bTime);
      });

    Trip? nextAvailableTrip;
    for (final trip in sortedTodayTrips) {
      if (trip.status != 'started' && trip.status != 'ended' && trip.status != 'completed') {
        nextAvailableTrip = trip;
        break;
      }
    }

    return trips.map((trip) {
      bool canStartRide = false;
      
      if (trip.status == 'started') {
        canStartRide = true; // Keep active rides enabled
      } else if (trip.status == 'ended' || trip.status == 'completed') {
        canStartRide = false;
      } else if (nextAvailableTrip != null && trip.id == nextAvailableTrip.id) {
        canStartRide = true;
      } else {
        canStartRide = false;
      }

      return trip.copyWith(canStartRide: canStartRide);
    }).toList();
  }
}
