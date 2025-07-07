import 'dart:async';

import 'package:admin/src/navigation/app_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'add_vehicle_event.dart';

part 'add_vehicle_state.dart';

part 'add_vehicle_bloc.freezed.dart';

@Injectable()
class AddVehicleBloc extends Bloc<AddVehicleEvent, AddVehicleState>
    with LogMixin {
  AddVehicleBloc(this._addVehicleUseCase, this._driverUseCase,
      this._roleUseCase, this._getAttendeesUseCase)
      : super(const AddVehicleState()) {
    on<_Started>(_onStarted);
    on<_VehicleNumberChanged>(_onVehicleNumberChanged);
    on<_NumberPlateChanged>(_onNumberPlateChanged);
    on<_VehicleTypeChanged>(_onVehicleTypeChanged);
    on<_ModelChanged>(_onModelChanged);
    on<_CapacityChanged>(_onCapacityChanged);
    on<_DriverSearched>(_onDriverSearched);
    on<_DriverSelected>(_onDriverSelected);
    on<_AttendeeSearched>(_onAttendeeSearched);
    on<_AttendeeSelected>(_onAttendeeSelected);
    on<_ParkingLocationChanged>(_onParkingLocationChanged);
    on<_FuelTypeChanged>(_onFuelTypeChanged);
    on<_StatusChanged>(_onStatusChanged);
    on<_NoteChanged>(_onNoteChanged);
    on<_ImageUploaded>(_onImageUploaded);
    on<_Submitted>(_onSubmitted);
    on<_ErrorShown>(
      (event, emit) => emit(state.copyWith(errorMessage: "")),
    );
  }

  final AddVehicleUseCase _addVehicleUseCase;
  final GetAttendeesUseCase _getAttendeesUseCase;
  final GetDriversUseCase _driverUseCase;
  final UserRoleUseCase _roleUseCase;

  FutureOr<void> _onVehicleNumberChanged(
      _VehicleNumberChanged event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(vehicleNumber: event.value);
    final errors = _validateVehicle(updatedVehicle);
    emit(state.copyWith(vehicle: updatedVehicle, validationErrors: errors));
  }

  FutureOr<void> _onNumberPlateChanged(
      _NumberPlateChanged event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(numberPlate: event.value);
    final errors = _validateVehicle(updatedVehicle);
    emit(state.copyWith(vehicle: updatedVehicle, validationErrors: errors));
  }

  FutureOr<void> _onVehicleTypeChanged(
      _VehicleTypeChanged event, Emitter<AddVehicleState> emit) {
    logD("Vehicle Type selected ${event.value}");
    final updatedVehicle =
        state.vehicle.copyWith(vehicleType: event.value ?? VehicleType.none);
    final errors = _validateVehicle(updatedVehicle);
    emit(state.copyWith(vehicle: updatedVehicle, validationErrors: errors));
  }

  FutureOr<void> _onCapacityChanged(
      _CapacityChanged event, Emitter<AddVehicleState> emit) {
    int? capacity;
    try {
      capacity = int.parse(event.value);
    } catch (_) {
      capacity = null;
    }

    final updatedVehicle = state.vehicle.copyWith(capacity: capacity ?? 0);
    final errors = _validateVehicle(updatedVehicle);
    emit(state.copyWith(vehicle: updatedVehicle, validationErrors: errors));
  }

  FutureOr<void> _onModelChanged(
      _ModelChanged event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(model: event.value);
    final errors = _validateVehicle(updatedVehicle);
    emit(state.copyWith(vehicle: updatedVehicle, validationErrors: errors));
  }

  FutureOr<void> _onDriverSearched(
      _DriverSearched event, Emitter<AddVehicleState> emit) async {
    if (event.query.isEmpty) {
      emit(state.copyWith(driverSuggestions: [], isSearchingDrivers: false));
      return;
    }
    if (event.query.length < 3) {
      emit(state.copyWith(driverSuggestions: [], isSearchingDrivers: false));
      return;
    }
    emit(state.copyWith(isSearchingDrivers: true));
    logD("search query ${event.query}");
    try {
      final response = await _driverUseCase.execute(GetDriversInput(
          schoolId: getSchoolId(_roleUseCase),
          search: event.query,
          page: 1,
          perPage: 10));
      emit(state.copyWith(
          driverSuggestions: response.drivers, isSearchingDrivers: false));
    } catch (e) {
      emit(state.copyWith(
          driverSuggestions: [],
          isSearchingDrivers: false,
          errorMessage: 'Failed to search drivers: ${e.toString()}'));
    }
  }

  FutureOr<void> _onDriverSelected(
      _DriverSelected event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(driver: event.driver);
    final errors = _validateVehicle(updatedVehicle);
    emit(state.copyWith(
        vehicle: updatedVehicle,
        driverSuggestions: [],
        validationErrors: errors));
  }

  FutureOr<void> _onAttendeeSearched(
      _AttendeeSearched event, Emitter<AddVehicleState> emit) async {
    if (event.query.isEmpty) {
      emit(
          state.copyWith(attendeeSuggestions: [], isSearchingAttendees: false));
      return;
    }
    if (event.query.length < 3) {
      emit(
          state.copyWith(attendeeSuggestions: [], isSearchingAttendees: false));
      return;
    }
    emit(state.copyWith(isSearchingAttendees: true));
    logD("search query ${event.query}");
    try {
      final response = await _getAttendeesUseCase.execute(GetAttendeesInput(
          schoolId: getSchoolId(_roleUseCase),
          search: event.query,
          withoutVehicle: false,
          page: 1,
          perPage: 10));
      emit(state.copyWith(
          attendeeSuggestions: response.attendees,
          isSearchingAttendees: false));
    } catch (e) {
      emit(state.copyWith(
          attendeeSuggestions: [],
          isSearchingAttendees: false,
          errorMessage: 'Failed to search Attendee: ${e.toString()}'));
    }
  }

  FutureOr<void> _onAttendeeSelected(
      _AttendeeSelected event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(attendee: event.attendee);
    final errors = _validateVehicle(updatedVehicle);
    emit(state.copyWith(
        vehicle: updatedVehicle,
        driverSuggestions: [],
        validationErrors: errors));
  }

  FutureOr<void> _onParkingLocationChanged(
      _ParkingLocationChanged event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(parkingLocation: event.value);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onFuelTypeChanged(
      _FuelTypeChanged event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(fuelType: event.value);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onStatusChanged(
      _StatusChanged event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(status: event.value);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onNoteChanged(
      _NoteChanged event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(note: event.value);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onImageUploaded(
      _ImageUploaded event, Emitter<AddVehicleState> emit) {
    final updatedVehicle = state.vehicle.copyWith(imageUrl: event.imageUrl);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onSubmitted(
      _Submitted event, Emitter<AddVehicleState> emit) async {
    final errors = _validateVehicle(state.vehicle);

    if (errors.isNotEmpty) {
      emit(state.copyWith(validationErrors: errors));
      //return;
    }

    emit(state.copyWith(isSubmitting: true, errorMessage: ''));
    logD("Vehicle ${state.vehicle}");
    try {
      final response = await _addVehicleUseCase.execute(AddVehicleInput(
          schoolId: getSchoolId(_roleUseCase), vehicle: state.vehicle));
      emit(state.copyWith(isSubmitting: false));
      GetIt.instance.get<AppRootRouter>().maybePop();
      // Navigation or success handling would be done at the UI level
    } catch (e) {
      emit(state.copyWith(
          isSubmitting: false,
          errorMessage: 'Failed to save vehicle: ${e.toString()}'));
    }
  }

  Map<String, String> _validateVehicle(Vehicle vehicle) {
    final errors = <String, String>{};
    // if ((vehicle.vehicleNumber ?? "").isEmpty) {
    //   errors['vehicleNumber'] = 'Vehicle number is required';
    // } else if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(vehicle.vehicleNumber!)) {
    //   errors['vehicleNumber'] = 'Invalid vehicle number format';
    // }
    // Number plate validation - alphanumeric with possible spaces and dashes
    if (vehicle.numberPlate.isEmpty) {
      errors['numberPlate'] = 'Number plate is required';
    } else if (!RegExp("".numberPlateRegex()).hasMatch(vehicle.numberPlate)) {
      logE("vehicle number ${vehicle.numberPlate}");
      errors['numberPlate'] = 'Invalid number plate format';
    }

    // Vehicle model validation
    if (vehicle.vehicleType == VehicleType.none) {
      logE("Validation vehicle type ${vehicle.vehicleType}");
      errors['vehicleType'] = 'Vehicle Type is required';
    }

    // Vehicle model validation
    if (vehicle.model == null || vehicle.model!.isEmpty) {
      errors['model'] = 'Vehicle model is required';
    }

    // Capacity validation
    if (vehicle.capacity <= 0) {
      errors['capacity'] = 'Capacity must be greater than 0';
    }

    // Driver validation
    if (vehicle.driver?.id == null) {
      errors['driverId'] = 'Driver is required';
    }
    // Attendee validation
    if (vehicle.attendee?.id == null) {
      errors['attendeeId'] = 'Attendee is required';
    }

    return errors;
  }

  _onStarted(_Started event, Emitter<AddVehicleState> emit) {}
}
