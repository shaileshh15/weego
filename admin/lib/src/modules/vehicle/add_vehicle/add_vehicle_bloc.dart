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
      this._roleUseCase, this._getAttendeesUseCase, this._getVehicleUseCase)
      : super(AddVehicleState.initial()) {
    _exceptionMessageMapper = ExceptionMessageMapper();
    on<_Started>(_onStarted);
    on<_LoadVehicle>(_onLoadVehicle);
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
  final GetVehicleUseCase _getVehicleUseCase;
  final GetDriversUseCase _driverUseCase;
  final UserRoleUseCase _roleUseCase;
  late final ExceptionMessageMapper _exceptionMessageMapper;


  FutureOr<void> _onVehicleNumberChanged(
      _VehicleNumberChanged event, Emitter<AddVehicleState> emit) {
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('vehicleNumber');
    
    // Update controller if value is different
    if (state.controllers['vehicleNumber']?.text != event.value) {
      state.controllers['vehicleNumber']?.text = event.value;
    }
    
    final updatedVehicle = state.vehicle.copyWith(vehicleNumber: event.value);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onNumberPlateChanged(
      _NumberPlateChanged event, Emitter<AddVehicleState> emit) {
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('numberPlate');
    
    // Update controller if value is different
    if (state.controllers['numberPlate']?.text != event.value) {
      state.controllers['numberPlate']?.text = event.value;
    }
    
    final updatedVehicle = state.vehicle.copyWith(numberPlate: event.value);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onVehicleTypeChanged(
      _VehicleTypeChanged event, Emitter<AddVehicleState> emit) {
    logD("Vehicle Type selected ${event.value}");
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('vehicleType');
    
    final updatedVehicle =
        state.vehicle.copyWith(vehicleType: event.value ?? VehicleType.none);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onCapacityChanged(
      _CapacityChanged event, Emitter<AddVehicleState> emit) {
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('capacity');
    
    // Update controller if value is different
    if (state.controllers['capacity']?.text != event.value) {
      state.controllers['capacity']?.text = event.value;
    }
    
    int? capacity;
    try {
      capacity = int.parse(event.value);
    } catch (_) {
      capacity = null;
    }

    final updatedVehicle = state.vehicle.copyWith(capacity: capacity ?? 0);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onModelChanged(
      _ModelChanged event, Emitter<AddVehicleState> emit) {
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('model');
    
    // Update controller if value is different
    if (state.controllers['model']?.text != event.value) {
      state.controllers['model']?.text = event.value;
    }
    
    final updatedVehicle = state.vehicle.copyWith(model: event.value);
    emit(state.copyWith(vehicle: updatedVehicle));
  }

  FutureOr<void> _onDriverSearched(
      _DriverSearched event, Emitter<AddVehicleState> emit) async {
    if (event.query.isEmpty) {
      emit(state.copyWith(driverSuggestions: [], isSearchingDrivers: false));
      return;
    }
    if (event.query.length < 2) {
      emit(state.copyWith(driverSuggestions: [], isSearchingDrivers: false));
      return;
    }
    
    emit(state.copyWith(isSearchingDrivers: true));
    logD("search query ${event.query}");
    
    await runBlocCatching(
      action: () async {
        final response = await _driverUseCase.execute(GetDriversInput(
            schoolId: getSchoolId(_roleUseCase),
            search: event.query,
            page: 1,
            perPage: 10));
        emit(state.copyWith(
            driverSuggestions: response.drivers, 
            isSearchingDrivers: false));
      },
      doOnError: (e) async {
        logE("Failed to search drivers: $e");
        emit(state.copyWith(
            driverSuggestions: [],
            isSearchingDrivers: false,
            errorMessage: _exceptionMessageMapper.map(e)));
      },
    );
  }

  FutureOr<void> _onDriverSelected(
      _DriverSelected event, Emitter<AddVehicleState> emit) {
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('driverId');
    
    final updatedVehicle = state.vehicle.copyWith(driver: event.driver);
    emit(state.copyWith(
        vehicle: updatedVehicle,
        driverSuggestions: []));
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
    
    await runBlocCatching(
      action: () async {
        final response = await _getAttendeesUseCase.execute(GetAttendeesInput(
            schoolId: getSchoolId(_roleUseCase),
            search: event.query,
            withoutVehicle: false,
            page: 1,
            perPage: 10));
        emit(state.copyWith(
            attendeeSuggestions: response.attendees,
            isSearchingAttendees: false));
      },
      doOnError: (e) async {
        logE("Failed to search attendees: $e");
        emit(state.copyWith(
            attendeeSuggestions: [],
            isSearchingAttendees: false,
            errorMessage: _exceptionMessageMapper.map(e)));
      },
    );
  }

  FutureOr<void> _onAttendeeSelected(
      _AttendeeSelected event, Emitter<AddVehicleState> emit) {
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('attendeeId');
    
    final updatedVehicle = state.vehicle.copyWith(attendee: event.attendee);
    emit(state.copyWith(
        vehicle: updatedVehicle,
        attendeeSuggestions: []));
  }

  FutureOr<void> _onParkingLocationChanged(
      _ParkingLocationChanged event, Emitter<AddVehicleState> emit) {
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('parkingLocation');
    
    // Update controller if value is different
    if (state.controllers['parkingLocation']?.text != event.value) {
      state.controllers['parkingLocation']?.text = event.value;
    }
    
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
    // Clear server error for this field when user changes input
    state.validationManager.clearFieldError('note');
    
    // Update controller if value is different
    if (state.controllers['note']?.text != event.value) {
      state.controllers['note']?.text = event.value;
    }
    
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
    // Clear any previous server errors before validation
    state.validationManager.clearServerErrors();
    
    // Validate all fields using FormValidationManager
    bool hasErrors = false;
    
    // Validate text fields
    for (final fieldName in ['vehicleNumber', 'numberPlate', 'model', 'capacity', 'parkingLocation', 'note']) {
      final controller = state.controllers[fieldName];
      final error = state.validationManager.validateField(fieldName, controller?.text ?? '');
      if (error != null) {
        hasErrors = true;
      }
    }
    
    // Validate dropdown fields
    if (state.vehicle.vehicleType == VehicleType.none) {
      final error = state.validationManager.validateField('vehicleType', null);
      if (error != null) hasErrors = true;
    }
    
    if (state.vehicle.driver?.id == null) {
      final error = state.validationManager.validateField('driverId', null);
      if (error != null) hasErrors = true;
    }
    
    if (state.vehicle.attendee?.id == null) {
      final error = state.validationManager.validateField('attendeeId', null);
      if (error != null) hasErrors = true;
    }

    if (hasErrors) {
      emit(state.copyWith(errorMessage: "Please correct the errors in the form"));
      return;
    }

    emit(state.copyWith(isSubmitting: true, errorMessage: ''));
    logD("Vehicle ${state.vehicle}");
    
    await runBlocCatching(
      action: () async {
        await _addVehicleUseCase.execute(AddVehicleInput(
            schoolId: getSchoolId(_roleUseCase), vehicle: state.vehicle));
        // Clear any errors on success
        emit(state.copyWith(
          isSubmitting: false,
          isSuccess: true,
          errorMessage: '',
        ));
        GetIt.instance.get<AppRootRouter>().maybePop();
      },
      doOnError: (e) async {
        logE("Failed to save vehicle: $e");
        
        // Parse server errors using ExceptionMessageMapper (same pattern as add_driver)
        final serverError = _exceptionMessageMapper.getErrorMap(e);
        
        if (serverError != null && serverError.errorArray != null) {
          // Process server validation errors using FormValidationManager
          state.validationManager.updateServerErrors(serverError.errorArray ?? {});
          emit(state.copyWith(
            isSubmitting: false,
            errorMessage: "Please correct the errors in the form",
          ));
        } else {
          // Generic error - show as toast using ExceptionMessageMapper
          emit(state.copyWith(
            isSubmitting: false,
            errorMessage: _exceptionMessageMapper.map(e),
          ));
        }
      },
    );
  }


  _onStarted(_Started event, Emitter<AddVehicleState> emit) {}

  _onLoadVehicle(_LoadVehicle event, Emitter<AddVehicleState> emit) async {
    emit(state.copyWith(isLoading: true));
    
    await runBlocCatching(
      action: () async {
        final output = await _getVehicleUseCase.execute(GetVehicleInput(vehicleId: event.vehicle.id));
        final vehicle = output.vehicle;
        
        // Update controllers with loaded vehicle data
        final updatedControllers = <String, TextEditingController>{
          'vehicleNumber': TextEditingController(text: vehicle.vehicleNumber ?? ''),
          'numberPlate': TextEditingController(text: vehicle.numberPlate ?? ''),
          'model': TextEditingController(text: vehicle.model ?? ''),
          'capacity': TextEditingController(text: vehicle.capacity.toString()),
          'parkingLocation': TextEditingController(text: vehicle.parkingLocation ?? ''),
          'note': TextEditingController(text: vehicle.note ?? ''),
        };
        
        emit(state.copyWith(
          vehicle: vehicle,
          isLoading: false,
          controllers: updatedControllers,
        ));
      },
      doOnError: (e) async {
        logE("Failed to load vehicle data: $e");
        final serverError = _exceptionMessageMapper.getErrorMap(e);
        if (serverError != null && serverError.errorArray != null) {
          // Process server validation errors
          state.validationManager.updateServerErrors(serverError.errorArray ?? {});
          emit(state.copyWith(
            isLoading: false,
            errorMessage: "Please correct the errors in the form",
          ));
        } else {
          emit(state.copyWith(
              isLoading: false,
              errorMessage: _exceptionMessageMapper.map(e)));
        }
      },
    );
  }

}
