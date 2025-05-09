import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'ride_repository.dart';

part 'ride_event.dart';

part 'ride_state.dart';

part 'ride_bloc.freezed.dart';

@Injectable()
class RideBloc extends Bloc<RideEvent, RideState> with LogMixin {
  RideBloc(this._getRideUseCase) : super(const RideState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<_FetchRide>(_onFetchRide);
    on<_UpdateRideStatus>(_onUpdateRideStatus);
    on<_PickupStudent>(_onPickupStudent);
    on<_CompleteStop>(_onCompleteStop);
  }

  final GetRideUseCase _getRideUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;

  Future<void> _onFetchRide(
    _FetchRide event,
    Emitter<RideState> emit,
  ) async {
    emit(const RideState.loading());
    return await runBlocCatching(action: () async {
      final response =
          await _getRideUseCase.execute(GetRideInput(rideId: event.rideId));
      // final originStop = Stop(
      //   id: 0,
      //   name: "Start Location",
      //   latitude: response.ride.startLatitude ?? "",
      //   longitude: response.ride.startLongitude ?? "",
      // );
      // final destinationStop = Stop(
      //   id: 0,
      //   name: "End Location",
      //   latitude: response.ride.endLatitude ?? "",
      //   longitude: response.ride.endLongitude ?? "",
      // );
      // response.ride.stops.insert(0, originStop);
      // response.ride.stops.add(destinationStop);
     // final ridedetails = response.ride.copyWith(stops: response.ride.stops, students: response.students);
      emit(RideState.loaded(ride: response.ride));
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      emit(RideState.error(message: exceptionMessageMapper.map(e)));
    });
  }

  Future<void> _onUpdateRideStatus(
    _UpdateRideStatus event,
    Emitter<RideState> emit,
  ) async {
    // try {
    //   final currentState = state;
    //   if (currentState is _Loaded) {
    //     // Logic to update ride status
    //     await _rideRepository.updateRideStatus(
    //         currentState.ride.id, event.status);
    //     final updatedRide =
    //         await _rideRepository.getRideDetails(currentState.ride.id);
    //     emit(RideState.loaded(ride: updatedRide));
    //   }
    // } catch (e) {
    //   emit(RideState.error(message: e.toString()));
    // }
  }

  Future<void> _onPickupStudent(
    _PickupStudent event,
    Emitter<RideState> emit,
  ) async {
    // try {
    //   final currentState = state;
    //   if (currentState is _Loaded) {
    //     // Logic to mark student as picked up
    //     await _rideRepository.pickupStudent(
    //         currentState.ride.id, event.stopId, event.studentId);
    //     final updatedRide =
    //         await _rideRepository.getRideDetails(currentState.ride.id);
    //     emit(RideState.loaded(ride: updatedRide));
    //   }
    // } catch (e) {
    //   emit(RideState.error(message: e.toString()));
    // }
  }

  Future<void> _onCompleteStop(
    _CompleteStop event,
    Emitter<RideState> emit,
  ) async {
    // try {
    //   final currentState = state;
    //   if (currentState is _Loaded) {
    //     // Logic to mark stop as completed
    //     await _rideRepository.completeStop(currentState.ride.id, event.stopId);
    //     final updatedRide =
    //         await _rideRepository.getRideDetails(currentState.ride.id);
    //     emit(RideState.loaded(ride: updatedRide));
    //   }
    // } catch (e) {
    //   emit(RideState.error(message: e.toString()));
    // }
  }
}
