import 'package:flutter/material.dart';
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
class AddDriverFormBloc extends Bloc<AddDriverFormEvent, AddDriverFormState>
    with LogMixin {
  final AddDriverUseCase _addDriverUseCase;
  final UserRoleUseCase _roleUseCase;
  final UpdateDriverUseCase _updateDriverUseCase;
  final GetDriverUseCase _getDriverUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;

  AddDriverFormBloc(this._addDriverUseCase, this._roleUseCase,
      this._updateDriverUseCase, this._getDriverUseCase)
      : super(AddDriverFormState.initial()) {
    exceptionMessageMapper = ExceptionMessageMapper();
    on<AddDriverFormEvent>((event, emit) async {
      switch (event) {
        case _Started():
          emit(state);

        case _DriverFirstNameChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo.copyWith(fullName: value)));

        case _DriverLastNameChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo.copyWith(lastName: value)));

        case _ContactNumberChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo.copyWith(phoneNumber: value.nsn)));

        case _EmergencyContactNumberChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo
                  .copyWith(emergencyContactNumber: value.nsn)));

        case _EmailChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo.copyWith(email: value)));

        case _AssignedVehicleChanged():
          emit(state);

        case _LicenseNumberChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo.copyWith(licenseNumber: value)));

        case _StatusChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo.copyWith(status: value)));

        case _AddressChanged(address: final address):
          _onAddressChanged(event, emit);
        case _DateOfBirthChanged(value: final value):
          emit(state.copyWith(
            driverInfo: state.driverInfo.copyWith(
              dateOfBirth:
                  value.format(DateTimeFormatConstants.appServerRequest),
            ),
          ));

        case _AadharNumberChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo.copyWith(aadharNumber: value)));

        case _PanNumberChanged(value: final value):
          emit(state.copyWith(
              driverInfo: state.driverInfo.copyWith(panNumber: value)));

        case _LicenseValidityUptoChanged(value: final value):
          emit(state.copyWith(
              driverInfo:
                  state.driverInfo.copyWith(licenseValidityUpto: value)));

        case _Submitted():
          await _onSubmitted(event, emit);
        case _LoadDriver():
          await _loadDriver(event, emit);
        case _UpdateDriver():
          await _updateDriver(event, emit);
      }
    });
  }
  _onAddressChanged(
      _AddressChanged event,
      Emitter<AddDriverFormState> emit,
      ) {
    if (state.driverInfo.address == null) {
      final address = state.driverInfo.copyWith(
          address: Address(
            addressLine1: event.address.addressLine1,
            addressLine2: event.address.addressLine2,
            area: event.address.area,
            pinCode: event.address.pinCode,
            state: event.address.state,
            city: event.address.city,
            country: event.address.country,
          ));
      emit(state.copyWith(
        driverInfo: address,
      ));
    } else {
      emit(state.copyWith(
          driverInfo: state.driverInfo.copyWith(
            address: state.driverInfo.address?.copyWith(
              addressLine1: event.address.addressLine1,
              addressLine2: event.address.addressLine2,
              area: event.address.area,
              pinCode: event.address.pinCode,
              state: event.address.state,
              city: event.address.city,
              country: event.address.country,
            ),
          )));
    }
  }
  _onSubmitted(_Submitted event, Emitter<AddDriverFormState> emit) async {
    emit(state.copyWith(isSubmitting: true));
    await runBlocCatching(
      action: () async {
        await _addDriverUseCase.execute(AddDriverInput(
            schoolId: getSchoolId(_roleUseCase), driver: event.driver));
        emit(state.copyWith(
          isSubmitting: false,
          isSuccess: true,
        ));
      },
      doOnError: (e) async {
        emit(state.copyWith(
            isSubmitting: false, errorMessage: exceptionMessageMapper.map(e)));
      },
    );
  }

  _updateDriver(_UpdateDriver event, Emitter<AddDriverFormState> emit) async {
    emit(state.copyWith(isSubmitting: true));
    await runBlocCatching(
      action: () async {
        await _updateDriverUseCase.execute(UpdateDriverInput(
            schoolId: getSchoolId(_roleUseCase), driver: event.driver));
        emit(state.copyWith(
          isSubmitting: false,
          isSuccess: true,
        ));
      },
      doOnError: (e) async {
        emit(state.copyWith(
            isSubmitting: false, errorMessage: exceptionMessageMapper.map(e)));
      },
    );
  }

  _loadDriver(_LoadDriver event, Emitter<AddDriverFormState> emit) async {
    await runBlocCatching(
      action: () async {
        final output = await _getDriverUseCase
            .execute(GetDriverInput(driverId: event.driver.id));
        final driver = output.driver.extractNamesFromFullName();
        emit(state.copyWith(
            isSubmitting: false,
            isSuccess: false,
            driverInfo: driver,
            isLoading: false,
            phoneController: PhoneController(
                initialValue:
                    PhoneNumber(nsn: driver.phoneNumber, isoCode: IsoCode.IN)),
            controllers: {
              'firstName': TextEditingController(text: driver.firstName),
              'lastName': TextEditingController(text: driver.lastName),
              'email': TextEditingController(text: driver.email),
              'dateOfBirth': TextEditingController(
                  text: driver.dateOfBirth),
              'emergencyContactNumber':
                  TextEditingController(text: driver.emergencyContactNumber),
              'licenseNumber':
                  TextEditingController(text: driver.licenseNumber),
              'aadharNumber': TextEditingController(text: driver.aadharNumber),
              'panNumber': TextEditingController(text: driver.panNumber),
              'licenseValidityUpto':
                  TextEditingController(text: driver.licenseValidityUpto),
              'address': TextEditingController(
                  text: driver.address?.fullAddress ?? ''),
            }));
      },
      doOnError: (e) async {
        emit(state.copyWith(
            isSubmitting: false, errorMessage: exceptionMessageMapper.map(e)));
      },
    );
  }
}
