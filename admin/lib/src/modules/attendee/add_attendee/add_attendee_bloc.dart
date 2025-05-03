import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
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
  AddAttendeeBloc(this._roleUseCase, this._attendeeUseCase)
      : super(AddAttendeeState()) {
    on<AddAttendeeEvent>((event, emit) {});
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
  }

  final AddAttendeeUseCase _attendeeUseCase;
  final UserRoleUseCase _roleUseCase;

  // Iterable<Driver> query = [];

  UserRole _userRole() {
    return _roleUseCase.execute(UserRoleInput()).role;
  }

  int? getSchoolId() {
    switch (_userRole()) {
      case UserRole.admin:
        return 2;
      case UserRole.schoolAdmin:
        return null;
    }
  }

  _onAttendeeFirstNameChanged(
      _AttendeeFirstNameChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAttendee = state.attendee.copyWith(firstName: event.value);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAttendeeLastNameChanged(
      _AttendeeLastNameChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAttendee = state.attendee.copyWith(lastName: event.value);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAttendeeEmailChanged(
      _EmailAddressChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAttendee = state.attendee.copyWith(email: event.value);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onPhoneNumberChanged(
      _PhoneNumberChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAttendee =
        state.attendee.copyWith(phoneNumber: event.value.nsn);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onDateOfBirthChanged(
      _DateOfBirthChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAttendee = state.attendee.copyWith(
        dateOfBirth:
            event.query.format(DateTimeFormatConstants.appServerRequest));
    final errors = _validateVehicle(updatedAttendee);
    logD("birth of date ${updatedAttendee.dateOfBirth}");
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAadharChanged(_AadharChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAttendee = state.attendee.copyWith(aadharNumber: event.value);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onPancardChanged(_PanCardChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAttendee =
        state.attendee.copyWith(panNumber: event.value ?? "");
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAgeChanged(_AgeChanged event, Emitter<AddAttendeeState> emit) {
    int? age;
    try {
      age = int.parse(event.age);
    } catch (_) {
      age = null;
    }

    final updatedAttendee = state.attendee.copyWith(age: age ?? 0);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onEmergencyContactNameChanged(
      _EmergencyContactNameChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAttendee =
        state.attendee.copyWith(emergencyContactName: event.query);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onEmergencyContactPhoneChanged(_EmergencyContactPhoneNumberChanged event,
      Emitter<AddAttendeeState> emit) {
    final updatedAttendee = state.attendee
        .copyWith(emergencyContactPhoneNumber: event.phoneNumber.nsn);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAddressLine1Changed(
      _AddressLine1Changed event, Emitter<AddAttendeeState> emit) {
    final updatedAddress = state.attendee.address?.copyWith(
      addressLine1: event.value,
    );
    final updatedAttendee = state.attendee.copyWith(address: updatedAddress);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAddressLine2Changed(event, Emitter<AddAttendeeState> emit) {
    final updatedAddress = state.attendee.address?.copyWith(
      addressLine2: event.value,
    );
    final updatedAttendee = state.attendee.copyWith(address: updatedAddress);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onCityChanged(_CityChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAddress = state.attendee.address?.copyWith(
      city: event.value,
    );
    final updatedAttendee = state.attendee.copyWith(address: updatedAddress);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAreaChanged(_AreaChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAddress = state.attendee.address?.copyWith(
      area: event.value,
    );
    final updatedAttendee = state.attendee.copyWith(address: updatedAddress);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onZipCodeChanged(_PincodeChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAddress = state.attendee.address?.copyWith(
      pinCode: event.value,
    );
    final updatedAttendee = state.attendee.copyWith(address: updatedAddress);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onAddressChanged(_AddressChanged event, Emitter<AddAttendeeState> emit) {
    final updatedAddress = event.value;
    final updatedAttendee = state.attendee.copyWith(address: updatedAddress);
    final errors = _validateVehicle(updatedAttendee);
    emit(state.copyWith(attendee: updatedAttendee, validationErrors: errors));
  }

  _onSubmitted(_Submitted event, Emitter<AddAttendeeState> emit) {
    final errors = _validateVehicle(state.attendee);
    if (errors.isNotEmpty) {
      emit(state.copyWith(validationErrors: errors));
      return;
    }

    emit(state.copyWith(isSubmitting: true, isSuccess: false));

    try {
      _attendeeUseCase.execute(
        AddAttendeeInput(
          attendee: state.attendee,
          schoolId: getSchoolId(),
        ),
      );
      emit(state.copyWith(isSubmitting: false, isSuccess: true));
    } catch (e) {
      emit(state.copyWith(
          isSubmitting: false, isSuccess: false, errorMessage: e.toString()));
    }
  }

  Map<String, String> _validateVehicle(Attendee attendee) {
    final errors = <String, String>{};
    // First name validation
    if (attendee.firstName.isEmpty) {
      errors['firstName'] = 'First name is required';
    } else if (!RegExp(r'^[A-Za-z]+$').hasMatch(attendee.firstName)) {
      errors['firstName'] = 'Invalid first name format';
    }
    // Last name validation
    if (attendee.lastName.isEmpty) {
      errors['lastName'] = 'Last name is required';
    } else if (!RegExp(r'^[A-Za-z]+$').hasMatch(attendee.lastName)) {
      errors['lastName'] = 'Invalid last name format';
    }
    // Email validation
    if (attendee.email.isEmpty) {
      errors['email'] = 'Email is required';
    } else if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
        .hasMatch(attendee.email)) {
      errors['email'] = 'Invalid email format';
    }
    // Phone number validation

    if (attendee.phoneNumber.isEmpty) {
      errors['phoneNumber'] = 'Phone number is required';
    } else if (!RegExp(r'^[0-9]{10}$').hasMatch(attendee.phoneNumber)) {
      errors['phoneNumber'] = 'Invalid phone number format';
    }
    // Date of birth validation
    if (attendee.dateOfBirth.isEmpty) {
      errors['dateOfBirth'] = 'Date of birth is required';
    } else if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(attendee.dateOfBirth)) {
      errors['dateOfBirth'] = 'Invalid date of birth format';
    }
    // Aadhar number validation
    if (attendee.aadharNumber.isEmpty) {
      errors['aadharNumber'] = 'Aadhar number is required';
    } else if (!RegExp(r'^\d{12}$').hasMatch(attendee.aadharNumber)) {
      errors['aadharNumber'] = 'Invalid Aadhar number format';
    }
    // PAN number validation
    if (attendee.panNumber.isEmpty) {
      errors['panNumber'] = 'PAN number is required';
    } else if (!RegExp(r'^[A-Z]{5}\d{4}[A-Z]$').hasMatch(attendee.panNumber)) {
      errors['panNumber'] = 'Invalid PAN number format';
    }
    // Emergency contact name validation
    if (attendee.emergencyContactName.isEmpty) {
      errors['emergencyContactName'] = 'Emergency contact name is required';
    } else if (!RegExp(r'^[A-Za-z]+$')
        .hasMatch(attendee.emergencyContactName)) {
      errors['emergencyContactName'] = 'Invalid emergency contact name format';
    }
    // Emergency contact phone number validation
    if (attendee.emergencyContactPhoneNumber.isEmpty) {
      errors['emergencyContactPhoneNumber'] =
          'Emergency contact phone number is required';
    } else if (!RegExp(r'^[0-9]{10}$')
        .hasMatch(attendee.emergencyContactPhoneNumber)) {
      errors['emergencyContactPhoneNumber'] =
          'Invalid emergency contact phone number format';
    }
    // Address validation
    if (attendee.address == null) {
      errors['address'] = 'Address is required';
    } else {
      if (attendee.address!.addressLine1.isEmpty) {
        errors['addressLine1'] = 'Address line 1 is required';
      }
      if (attendee.address!.city.isEmpty) {
        errors['city'] = 'City is required';
      }
      if (attendee.address!.area.isEmpty) {
        errors['area'] = 'Area is required';
      }
      if (attendee.address!.pinCode.isEmpty) {
        errors['pincode'] = 'Pincode is required';
      }
    }
    return errors;
  }
}
