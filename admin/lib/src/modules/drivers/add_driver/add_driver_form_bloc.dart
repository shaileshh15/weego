import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:shared/shared.dart';

part 'add_driver_form_event.dart';

part 'add_driver_form_state.dart';

part 'add_driver_form_bloc.freezed.dart';

@Injectable()
class AddDriverFormBloc extends Bloc<AddDriverFormEvent, AddDriverFormState> {
  AddDriverFormBloc() : super(AddDriverFormState.initial()) {
    on<AddDriverFormEvent>((event, emit) async {
      switch (event) {
        case _Started():
          emit(state);

        case _DriverFirstNameChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(fullName: value)));

        case _DriverLastNameChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(lastName: value)));

        case _ContactNumberChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(phoneNumber: value.nsn)));

        case _EmergencyContactNumberChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(emergencyContactNumber: value.nsn)));

        case _EmailChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(email: value)));

        case _AssignedVehicleChanged():
          emit(state);

        case _LicenseNumberChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(licenseNumber: value)));

        case _StatusChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(status: value)));

        case _AddressChanged(address: final address):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(address: address)));

        case _DateOfBirthChanged(value: final value):
          emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(
              dateOfBirth: value.format(DateTimeFormatConstants.appServerRequest),
            ),
          ));

        case _AadharNumberChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(aadharNumber: value)));

        case _PanNumberChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(panNumber: value)));

        case _LicenseValidityUptoChanged(value: final value):
          emit(state.copyWith(driverInfo: state.driverInfo.copyWith(licenseValidityUpto: value)));

        case _Submitted():
          emit(state.copyWith(isSubmitting: true));
          // Add submission logic here
          emit(state.copyWith(isSubmitting: false, isSuccess: true));
      }
    });
  }
}
