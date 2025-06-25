import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:shared/shared.dart';

part 'add_attendee_event.dart';

part 'add_attendee_state.dart';

part 'add_attendee_bloc.freezed.dart';

@Injectable()
class AddAttendeeBloc extends Bloc<AddAttendeeEvent, AddAttendeeState>
    with LogMixin {
  AddAttendeeBloc(this._roleUseCase, this._attendeeUseCase, this._getAttendeeUseCase, this._updateAttendeeUseCase)
      : super(AddAttendeeState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<AddAttendeeEvent>((event, emit) {});
    on<_Started>(_onStarted);
    on<_LoadAttendee>(_onLoadAttendee);
    on<_AttendeeFirstNameChanged>(_onAttendeeFirstNameChanged);
    on<_AttendeeLastNameChanged>(_onAttendeeLastNameChanged);
    on<_EmailAddressChanged>(_onAttendeeEmailChanged);
    on<_PhoneNumberChanged>(_onPhoneNumberChanged);
    on<_DateOfBirthChanged>(_onDateOfBirthChanged);
    on<_AadharChanged>(_onAadharChanged);
    on<_PanCardChanged>(_onPancardChanged);
    on<_AgeChanged>(_onAgeChanged);
    on<_EmergencyContactNameChanged>(_onEmergencyContactNameChanged);
    on<_EmergencyContactPhoneNumberChanged>(_onEmergencyContactPhoneChanged);
    on<_AddressLine1Changed>(_onAddressLine1Changed);
    on<_AddressLine2Changed>(_onAddressLine2Changed);
    on<_CityChanged>(_onCityChanged);
    on<_AreaChanged>(_onAreaChanged);
    on<_PincodeChanged>(_onZipCodeChanged);
    on<_AddressChanged>(_onAddressChanged);
    on<_Submitted>(_onSubmitted);
    on<_UpdateAttendee>(_onUpdateAttendee);
    on<_ErrorShown>((event, emit) {
      // Handle error shown event if needed
      emit(state.copyWith(errorMessage: ""));
    });
  }

  final AddAttendeeUseCase _attendeeUseCase;
  final UserRoleUseCase _roleUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;

  final GetAttendeeUseCase _getAttendeeUseCase;
  final UpdateAttendeeUseCase _updateAttendeeUseCase;

  _onStarted(_Started event, Emitter<AddAttendeeState> emit) {
    // Initialize the state if needed
    emit(state);
  }

  _onAttendeeFirstNameChanged(
      _AttendeeFirstNameChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('firstName');
    final updatedAttendee = state.attendee.copyWith(firstName: event.value);
    // state.controllers['firstName']?.text = event.value;
    emit(state.copyWith(attendee: updatedAttendee));
  }

  _onAttendeeLastNameChanged(
      _AttendeeLastNameChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('lastName');
    // state.controllers['lastName']?.text = event.value;
    // Update the attendee's last name
    logD("last name changed to ${event.value}");
    emit(state.copyWith(
        attendee: state.attendee.copyWith(lastName: event.value)));
  }

  _onAttendeeEmailChanged(
      _EmailAddressChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('email');
    // state.controllers['email']?.text = event.value;
    emit(state.copyWith(attendee: state.attendee.copyWith(email: event.value)));
  }

  _onPhoneNumberChanged(
      _PhoneNumberChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager.clearFieldError('phoneNumber');
    // state.controllers['phoneNumber']?.text = event.value.nsn;
    // Update the attendee's phone number
    logD("phone number changed to ${event.value.nsn}");
    emit(state.copyWith(
        attendee: state.attendee.copyWith(phoneNumber: event.value.nsn)));
  }

  _onDateOfBirthChanged(
      _DateOfBirthChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager.clearFieldError('dateOfBirth');
    // state.controllers['dateOfBirth']?.text =
    //     event.query.format(DateTimeFormatConstants.appServerRequest);
    // Update the attendee's date of birth
    emit(state.copyWith(
        attendee: state.attendee.copyWith(dateOfBirth: event.query))); // format
    // final updatedAttendee = state.attendee.copyWith(
    //     dateOfBirth:
    //         event.query.format(DateTimeFormatConstants.appServerRequest));
    // final errors = _validateVehicle(updatedAttendee);
    // logD("birth of date ${updatedAttendee.dateOfBirth}");
    // emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAadharChanged(_AadharChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('aadharNumber');
    // state.controllers['aadharNumber']?.text = event.value;
    // Update the attendee's Aadhar number
    emit(state.copyWith(
        attendee: state.attendee.copyWith(aadharNumber: event.value)));
  }

  _onPancardChanged(_PanCardChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('panNumber');
    // state.controllers['panNumber']?.text = event.value ?? "";
    // Update the attendee's PAN number
    emit(state.copyWith(
        attendee: state.attendee.copyWith(panNumber: event.value ?? "")));
  }

  _onAgeChanged(_AgeChanged event, Emitter<AddAttendeeState> emit) {
    int? age;
    try {
      age = int.parse(event.age);
    } catch (_) {
      age = null;
    }

    final updatedAttendee = state.attendee.copyWith(age: age ?? 0);
    //final errors = _validateVehicle(updatedAttendee);
    //emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onEmergencyContactNameChanged(
      _EmergencyContactNameChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('emergencyContactName');
    // state.controllers['emergencyContactName']?.text = event.query;
    // Update the attendee's emergency contact name
    emit(state.copyWith(
        attendee: state.attendee.copyWith(emergencyContactName: event.query)));
  }

  _onEmergencyContactPhoneChanged(_EmergencyContactPhoneNumberChanged event,
      Emitter<AddAttendeeState> emit) {
    state.validationManager.clearFieldError('emergencyContactPhoneNumber');
    // state.controllers['emergencyContactPhoneNumber']?.text =
    //     event.phoneNumber.nsn;
    // Update the attendee's emergency contact phone number
    emit(state.copyWith(
        attendee: state.attendee
            .copyWith(emergencyContactPhoneNumber: event.phoneNumber.nsn)));
  }

  _onAddressLine1Changed(
      _AddressLine1Changed event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('addressLine1');
    // state.controllers['addressLine1']?.text = event.value;
    // Update the attendee's address line 1
    emit(state.copyWith(
        attendee: state.attendee.copyWith(
            address:
                state.attendee.address?.copyWith(addressLine1: event.value))));
  }

  _onAddressLine2Changed(event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('addressLine2');
    // state.controllers['addressLine2']?.text = event.value;
    // Update the attendee's address line 2
    emit(state.copyWith(
        attendee: state.attendee.copyWith(
            address:
                state.attendee.address?.copyWith(addressLine2: event.value))));
  }

  _onCityChanged(_CityChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('city');
    // state.controllers['city']?.text = event.value;
    // Update the attendee's city
    emit(state.copyWith(
        attendee: state.attendee.copyWith(
            address: state.attendee.address?.copyWith(city: event.value))));
  }

  _onAreaChanged(_AreaChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('area');
    // state.controllers['area']?.text = event.value;
    // Update the attendee's area
    emit(state.copyWith(
        attendee: state.attendee.copyWith(
            address: state.attendee.address?.copyWith(area: event.value))));
  }

  _onZipCodeChanged(_PincodeChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('pincode');
    // state.controllers['pincode']?.text = event.value;
    // Update the attendee's zip code
    emit(state.copyWith(
        attendee: state.attendee.copyWith(
            address: state.attendee.address?.copyWith(pinCode: event.value))));
  }

  _onAddressChanged(_AddressChanged event, Emitter<AddAttendeeState> emit) {
    state.validationManager?.clearFieldError('address');
    // state.controllers['address']?.text = event.value.fullAddress;
    // Update the attendee's address
    if (state.attendee.address == null) {
      emit(state.copyWith(
          attendee: state.attendee.copyWith(address: event.value)));
      return;
    } else {
      // If the address is already present, update it
      emit(state.copyWith(
          attendee: state.attendee.copyWith(
              address: state.attendee.address?.copyWith(
                  addressLine1: event.value.addressLine1,
                  addressLine2: event.value.addressLine2,
                  area: event.value.area,
                  pinCode: event.value.pinCode,
                  city: event.value.city,
                  state: event.value.state,
                  country: event.value.country))));
    }
  }

  _onSubmitted(_Submitted event, Emitter<AddAttendeeState> emit) async {
    emit(state.copyWith(isSubmitting: true, isSuccess: false));
    await runBlocCatching(
      action: () async {
        await _attendeeUseCase.execute(
          AddAttendeeInput(
            attendee: state.attendee,
            schoolId: getSchoolId(_roleUseCase),
          ),
        );
        emit(state.copyWith(isSubmitting: false, isSuccess: true));
      },
      doOnError: (e) async {
        logE(e);
        final serverError = exceptionMessageMapper.getErrorMap(e);
        if (serverError != null && serverError.errorArray != null) {
          // Process server validation errors
          // if (serverError.errorArray!.isNotEmpty && serverError.errorArray?['message'] != null) {
          //   emit(state.copyWith(
          //       isSubmitting: false,
          //       errorMessage: exceptionMessageMapper.map(e)));
          // }
          state.validationManager
              .updateServerErrors(serverError.errorArray ?? {});
          emit(state.copyWith(
            isSubmitting: false,
            errorMessage: "Please correct the errors in the form",
          ));
        } else {
          emit(state.copyWith(
              isSubmitting: false,
              errorMessage: exceptionMessageMapper.map(e)));
        }
      },
    );
  }

  _onUpdateAttendee(
      _UpdateAttendee event, Emitter<AddAttendeeState> emit) async {
    // Update the attendee's information call the api
    emit(state.copyWith(isSubmitting: true, isSuccess: false));
    await runBlocCatching(
    action: () async {
      await _updateAttendeeUseCase.execute(
        UpdateAttendeeInput(
          attendee: state.attendee,
          schoolId: getSchoolId(_roleUseCase),
        ),
      );
      emit(state.copyWith(isSubmitting: false, isSuccess: true));
    },
    doOnError: (e) async {
      logE(e);
      final serverError = exceptionMessageMapper.getErrorMap(e);
      if (serverError != null && serverError.errorArray != null) {
        // Process server validation errors
        // if (serverError.errorArray!.isNotEmpty && serverError.errorArray?['message'] != null) {
        //   emit(state.copyWith(
        //       isSubmitting: false,
        //       errorMessage: exceptionMessageMapper.map(e)));
        // }
        state.validationManager
            .updateServerErrors(serverError.errorArray ?? {});
        emit(state.copyWith(
          isSubmitting: false,
          errorMessage: "Please correct the errors in the form",
        ));
      } else {
        emit(state.copyWith(
            isSubmitting: false,
            errorMessage: exceptionMessageMapper.map(e)));
      }
    },
    );
  }

  _onLoadAttendee(_LoadAttendee event, Emitter<AddAttendeeState> emit) async {
    await runBlocCatching(
      action: () async {
        final output = await _getAttendeeUseCase
            .execute(GetAttendeeInput(attendeeId: event.attendee?.id ?? 0));
        final attendee = output.attendee.extractNamesFromFullName();
        logD("attendee ${attendee.address}");
        emit(state.copyWith(
            isSubmitting: false,
            isSuccess: false,
            attendee: attendee,
            isLoading: false,
            emergencyPhoneController: PhoneController(
                initialValue: PhoneNumber(
                    nsn: attendee.emergencyContactPhoneNumber,
                    isoCode: IsoCode.IN)),
            phoneController: PhoneController(
                initialValue: PhoneNumber(
                    nsn: attendee.phoneNumber, isoCode: IsoCode.IN)),
            controllers: {
              'firstName': TextEditingController(text: attendee.firstName),
              'lastName': TextEditingController(text: attendee.lastName),
              'email': TextEditingController(text: attendee.email),
              'dateOfBirth': TextEditingController(
                  text: attendee.dateOfBirth
                      ?.format(DateTimeFormatConstants.appServerRequest)),
              'aadharNumber':
                  TextEditingController(text: attendee.aadharNumber),
              'panNumber': TextEditingController(text: attendee.panNumber),
              // 'address': TextEditingController(
              //     text: attendee.address?.fullAddress ?? ''),
            }));
      },
      doOnError: (e) async {
        final serverError = exceptionMessageMapper.getErrorMap(e);
        if (serverError != null && serverError.errorArray != null) {
          // Process server validation errors
          state.validationManager
              .updateServerErrors(serverError.errorArray ?? {});
          emit(state.copyWith(
            isSubmitting: false,
            errorMessage: "Please correct the errors in the form",
          ));
        } else {
          emit(state.copyWith(
              isSubmitting: false,
              errorMessage: exceptionMessageMapper.map(e)));
        }
      },
    );
  }
}
