import 'dart:async';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'home_event.dart';

part 'home_state.dart';

part 'home_bloc.freezed.dart';

@injectable
class HomeBloc extends Bloc<HomeEvent, HomeState>  with LogMixin {
  HomeBloc(this._getParentChildrenUseCase, this._roleUseCase,
      this._getStudentsUseCase, this._getUserInfoUseCase)
      : super(const HomeState.initial()) {
    exceptionMessageMapper = ExceptionMessageMapper();
    on<_LoadBusData>(_onLoadBusData);
    on<_LoadChildren>(_onLoadChildren);
    on<_Started>(_onStarted);
  }

  final GetStudentsUseCase _getStudentsUseCase;
  final GetParentChildrenUseCase _getParentChildrenUseCase;
  final UserRoleUseCase _roleUseCase;
  final GetUserInfoUseCase _getUserInfoUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;
  Iterable<StudentInfo> query = [];

  void _onStarted(_Started event, Emitter<HomeState> emit) async {
    emit(const HomeState.loading());
    final busLocation = BusLocation(
      busId: '1489',
      position: const LatLng(28.6139, 77.2090),
      // Delhi coordinates for demonstration
      estimatedArrivalTime: 25,
    );

    // await Future.delayed(const Duration(seconds: 2));
    final userInfo = _fetchUserInfo();
    final tripsWithStudents = await _fetchParentChild();
    emit(HomeState.loaded(
        userInfo: userInfo,
        busLocation: busLocation,
        children: tripsWithStudents.distinctBy((child) => child.student?.id),
        trips: tripsWithStudents,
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

      if (state is Loaded) {
        // If the state is already loaded, update the bus location
        emit((state as Loaded).copyWith(busLocation: busLocation));
      } else {
        // If the state is not loaded, create a new Loaded state
        emit(HomeState.loaded(
          userInfo: _fetchUserInfo(),
          busLocation: busLocation,
          children: [],
          trips: [],
          totalTrips: 0,
          arrivalTime: 0,
        ));
      }
      // emit(HomeState.loaded(
      //     userInfo: state.mapOrNull(loaded: (state) => state.userInfo) ??
      //         _fetchUserInfo(),
      //     busLocation: busLocation,
      //     children: state.mapOrNull(loaded: (state) => state.children) ?? [],
      //     trips: state.mapOrNull(loaded: (state) => state.trips) ?? [],
      //     totalTrips: 68,
      //     arrivalTime: 25));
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
      final children = (state as Loaded).children.isNotEmpty
          ? (state as Loaded).children
          : await _fetchParentChild();

      if (state is Loaded) {
        emit((state as Loaded).copyWith(children: children));
      } else {
        emit(HomeState.loaded(
          userInfo: _fetchUserInfo(),
          busLocation: BusLocation(
              busId: "dummy",
              position: const LatLng(0, 0),
              estimatedArrivalTime: 0),
          children: children,
          trips: [],
          totalTrips: 68,
          arrivalTime: 25,
        ));
      }
      // emit(HomeState.loaded(
      //   userInfo: state is Loaded
      //       ? state.userInfo
      //       : _fetchUserInfo(),
      //   busLocation: state is Loaded
      //       ? state.busLocation
      //       : BusLocation(
      //       busId: "dummy",
      //       position: const LatLng(0, 0),
      //       estimatedArrivalTime: 0),
      //   children: children,
      //   trips: state is HomeStateLoaded
      //       ? state.trips
      //       : [],
      //   totalTrips: state is HomeStateLoaded
      //       ? state.totalTrips
      //       : 68,
      //   arrivalTime: state is HomeStateLoaded
      //       ? state.arrivalTime
      //       : 25,
      // ));

      // emit(HomeState.loaded(
      //   userInfo: state.mapOrNull(loaded: (state) => state.userInfo) ??
      //       _fetchUserInfo(),
      //   busLocation: state.mapOrNull(loaded: (state) => state.busLocation) ??
      //       BusLocation(
      //           busId: "dummy",
      //           position: const LatLng(0, 0),
      //           estimatedArrivalTime: 0),
      //   children: children,
      //   trips: (state as _Loaded).trips,
      //   totalTrips: state.mapOrNull(loaded: (state) => state.totalTrips) ?? 68,
      //   arrivalTime:
      //       state.mapOrNull(loaded: (state) => state.arrivalTime) ?? 25,
      // ));
    } on AppException catch (e) {
      emit(HomeState.error(exceptionMessageMapper.map(e)));
    }
  }

  Future<List<StudentInfo>> _fetchStudents() async {
    final response = await _getStudentsUseCase.execute(GetStudentsInput(
        schoolId: getSchoolId(_roleUseCase),
        search: null,
        page: 1,
        perPage: 100));
    return response.students;
  }

  Future<List<Child>> _fetchParentChild() async {
    final response = await _getParentChildrenUseCase.execute(
        GetParentChildrenInput(
            status: [Status.scheduled, Status.started, Status.ended], page: 1, perPage: 100));
    return response.children;
  }

  User _fetchUserInfo() {
    return _getUserInfoUseCase.execute(GetUserInfoInput()).userInfo;
  }
//
// Future<List<Child>> _fetchParentChilds() async {
//   final response = await _getParentChildrenUseCase.execute(GetParentChildrenInput(
//       status: Status.scheduled,
//       page: 1,
//       perPage: 100));
//   return response.children;
// }
}
