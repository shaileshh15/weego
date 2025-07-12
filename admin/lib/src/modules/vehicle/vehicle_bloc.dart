import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../students/student_list/students_bloc.dart';

part 'vehicle_event.dart';

part 'vehicle_state.dart';

part 'vehicle_bloc.freezed.dart';

@Injectable()
class VehicleBloc extends Bloc<VehicleEvent, VehicleState> {
  VehicleBloc(this._getVehiclesUseCase, this._deleteVehicleUseCase, this._roleUseCase)
      : super(const VehicleState.initial()) {
    on<VehicleEvent>((event, emit) async {
      switch (event) {
        case _Started _:
          await _initial(event, emit);
        case _GetVehicles _:
          await _fetchAllVehicles(event, emit);
        case _DeleteVehicle _:
          await _deleteVehicle(event, emit);
      }
    });
  }

  final GetVehiclesUseCase _getVehiclesUseCase;
  final DeleteVehicleUseCase _deleteVehicleUseCase;
  final UserRoleUseCase _roleUseCase;
  Iterable<Vehicle> query = [];

  _initial(e, Emitter<VehicleState> emit) {}

  _fetchAllVehicles(e, Emitter<VehicleState> emit) async {
    // switch (e.sortBy) {
    //   case "createdAt":
    //     // query = sortDescending
    //     //     ? query.orderByDescending(
    //     //         (element) => element.createdAt.millisecondsSinceEpoch)
    //     //     : query.orderBy(
    //     //         (element) => element.createdAt.millisecondsSinceEpoch);
    //     break;
    //
    //   // case "number":
    //   //   query = sortDescending
    //   //       ? query.orderByDescending((element) => element.number)
    //   //       : query.orderBy((element) => element.number);
    //   //   break;
    //
    //   case "Student_Name":
    //     query = e.sortDescending
    //         ? query.orderByDescending((element) => element.fullName)
    //         : query.orderBy((element) => element.fullName);
    //     break;
    //
    //   // case "authorGender":
    //   //   query = sortDescending
    //   //       ? query.orderByDescending((element) => element.authorGender.name)
    //   //       : query.orderBy((element) => element.authorGender.name);
    //   //   break;
    // }
    final schoolId = getSchoolId(_roleUseCase);
    final response = await _getVehiclesUseCase.execute(GetVehiclesInput(
        schoolId: schoolId,
        search: e.searchQuery,
        withoutRoute: bool.parse(e.withoutRoute.toLowerCase()),
        withDriverAttendee: bool.parse(e.withDriverAttendee.toLowerCase()),
        page: int.tryParse(e.pageToken ?? "1") ?? 1,
        perPage: e.pageSize));
    query = response.vehicles;
    var resultSet = query.take(e.pageSize + 1).toList();
    if (resultSet.isNotEmpty) {
      emit(Loaded(
          PaginatedList(
              items: resultSet, nextPageToken: response.nextPageToken),
          schoolId));
    } else {
      emit(VehicleState.empty(getSchoolId(_roleUseCase)));
    }
  }

  _deleteVehicle(_DeleteVehicle event, Emitter<VehicleState> emit) async {
    await runBlocCatching(
      action: () async {
        await _deleteVehicleUseCase.execute(DeleteVehicleInput(vehicleId: event.vehicleId));
        
        // Remove the deleted vehicle from the current query
        query = query.where((vehicle) => vehicle.id != event.vehicleId);
        
        // Update the state with the filtered list
        var resultSet = query.toList();
        if (resultSet.isNotEmpty) {
          emit(Loaded(
              PaginatedList(
                  items: resultSet, nextPageToken: null),
              getSchoolId(_roleUseCase)));
        } else {
          emit(VehicleState.empty(getSchoolId(_roleUseCase)));
        }
      },
      doOnError: (error) async {
        emit(VehicleState.error(error.toString()));
      },
    );
  }
}
