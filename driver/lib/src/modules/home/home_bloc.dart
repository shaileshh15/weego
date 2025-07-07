import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'home_event.dart';

part 'home_state.dart';

part 'home_bloc.freezed.dart';

@Injectable()
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._getCurrentDriverTripUseCase,
      this._getCurrentUserInfoUseCase)
      : super(const HomeState.initial()) {
    exceptionMessageMapper = ExceptionMessageMapper();
    on<_FetchDashboardData>(_fetchDashboardData);
  }

  late final ExceptionMessageMapper exceptionMessageMapper;

  // Iterable<StudentInfo> query = [];

  final GetCurrentDriverTripUseCase _getCurrentDriverTripUseCase;
  final GetUserInfoUseCase _getCurrentUserInfoUseCase;

  Future<void> _fetchDashboardData(
      _FetchDashboardData event, Emitter<HomeState> emit) async {
    emit(const HomeState.loading());

    try {
      // final driverProfile = await driverRepository.getDriverProfile();
      final data = _getCurrentUserInfoUseCase.execute(
          const GetUserInfoInput());
      final completedTrips = await _getCurrentDriverTripUseCase.execute(
          GetCurrentDriverTripInput(
              status: [Status.ended], page: 1, perPage: 100));
      // final rating = await driverRepository.getDriverRating();
      // final todayRide = await rideRepository.getTodayRide();
      // final upcomingRide = await rideRepository.getUpcomingRide();

      emit(HomeState.loaded(
        driverName: data.userInfo.displayName,
        busId: "123",
        completedTrips: completedTrips.rides.length,
        rating: 5.0,
        todayRide: null,
        upcomingRide: null,
      ));
    } on AppException catch (e) {
      emit(HomeState.error(message: exceptionMessageMapper.map(e)));
    }
  }
}
