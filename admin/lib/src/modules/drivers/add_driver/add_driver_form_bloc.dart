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
      await event.map(
        started: (e) async => emit(state),
        driverFirstNameChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(fullName: e.value))),
        driverLastNameChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(lastName: e.value))),
        contactNumberChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(phoneNumber: e.value.nsn))),
        emergencyContactNumberChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo
                .copyWith(emergencyContactNumber: e.value.nsn))),
        emailChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(email: e.value))),
        assignedVehicleChanged: (e) async => emit(state),
        licenseNumberChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(licenseNumber: e.value))),
        statusChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(status: e.value))),
        addressChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(address: e.address))),
        dateOfBirthChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(
                dateOfBirth:
                    e.value.format(DateTimeFormatConstants.appServerRequest)))),
        aadharNumberChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(aadharNumber: e.value))),
        panNumberChanged: (e) async => emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(panNumber: e.value))),
        licenseValidityUptoChanged: (e) async => emit(state.copyWith(
            driverInfo:
                state.driverInfo.copyWith(licenseValidityUpto: e.value))),
        submitted: (e) async {
          emit(state.copyWith(isSubmitting: true));
          // Add submission logic here
          emit(state.copyWith(isSubmitting: false, isSuccess: true));
        },
      );
    });
  }
}
