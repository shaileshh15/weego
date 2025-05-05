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
  HomeBloc(this._getStudentsUseCase, this._roleUseCase)
      : super(const HomeState.initial()) {
    on<_LoadBusData>(_onLoadBusData);
    on<_LoadChildren>(_onLoadChildren);
    on<_Started>(_onStarted);
  }

  final GetStudentsUseCase _getStudentsUseCase;
  final UserRoleUseCase _roleUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;
  Iterable<StudentInfo> query = [];

  _onStarted(_Started event, Emitter<HomeState> emit) async {
    // emit(const HomeState.loading());
    final busLocation = BusLocation(
      busId: '1489',
      position: const LatLng(28.6139, 77.2090),
      // Delhi coordinates for demonstration
      estimatedArrivalTime: 25,
    );
    // final children = [
    //   const Child(
    //     id: '1',
    //     name: 'Alka Chandea',
    //     school: 'Delhi Public School',
    //     className: '1A',
    //     busNumber: '1489',
    //     status: BusStatus.running,
    //     imageUrl: 'assets/images/girl_avatar.png',
    //   ),
    //   const Child(
    //     id: '2',
    //     name: 'Mangesh Chandea',
    //     school: 'Delhi Public School',
    //     className: '2B',
    //     busNumber: '1488',
    //     status: BusStatus.inSchool,
    //     imageUrl: 'assets/images/boy_avatar.png',
    //   ),
    // ];

    await Future.delayed(const Duration(seconds: 2));
    emit(HomeState.loaded(
        busLocation: busLocation,
        children: await _fetchAllStudents(),
        totalTrips: 68,
        arrivalTime: 25));
  }

  void _onLoadBusData(_LoadBusData event, Emitter<HomeState> emit) async {
    emit(const HomeState.loading());
    try {
      // Mock data - in a real app, fetch from API
      final busLocation = BusLocation(
        busId: '1489',
        position: const LatLng(28.6139, 77.2090),
        // Delhi coordinates for demonstration
        estimatedArrivalTime: 25,
      );

      final children = state.mapOrNull(loaded: (state) => state.children);
      emit(HomeState.loaded(
          busLocation: busLocation,
          children: children ?? [],
          totalTrips: 68,
          arrivalTime: 25));
      // emit(HomeState.loaded(
      //   busLocation: busLocation,
      //   children: children,
      //   totalTrips: 68,
      //   arrivalTime: 25,
      // ));
    } catch (e) {
      emit(HomeState.error(e.toString()));
    }
  }

  void _onLoadChildren(_LoadChildren event, Emitter<HomeState> emit) async {
    emit(const HomeState.loading());
    try {
      // In a real app, fetch from API
      // final children = [
      //   const Child(
      //     id: '1',
      //     name: 'Alka Chandea',
      //     school: 'Delhi Public School',
      //     className: '1A',
      //     busNumber: '1489',
      //     status: BusStatus.running,
      //     imageUrl: 'assets/images/girl_avatar.png',
      //   ),
      //   const Child(
      //     id: '2',
      //     name: 'Mangesh Chandea',
      //     school: 'Delhi Public School',
      //     className: '2B',
      //     busNumber: '1488',
      //     status: BusStatus.inSchool,
      //     imageUrl: 'assets/images/boy_avatar.png',
      //   ),
      // ];

      emit(HomeState.loaded(
        busLocation: state.mapOrNull(loaded: (state) => state.busLocation) ??
            BusLocation(
                busId: "dummy",
                position: const LatLng(0, 0),
                estimatedArrivalTime: 0),
        children: (state as _Loaded).children.isNotEmpty
            ? (state as _Loaded).children
            : await _fetchAllStudents(),
        totalTrips: state.mapOrNull(loaded: (state) => state.totalTrips) ?? 68,
        arrivalTime:
            state.mapOrNull(loaded: (state) => state.arrivalTime) ?? 25,
      ));
    } catch (e) {
      emit(HomeState.error(e.toString()));
    }
  }

  Future<List<StudentInfo>> _fetchAllStudents() async {
    final response = await _getStudentsUseCase.execute(GetStudentsInput(
        schoolId: getSchoolId(_roleUseCase),
        search: null,
        page: 1,
        perPage: 100));
    return response.students;
  }
}
