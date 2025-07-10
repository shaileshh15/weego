part of 'add_driver_form_bloc.dart';

@freezed
sealed class AddDriverFormEvent with _$AddDriverFormEvent {
  const factory AddDriverFormEvent.started() = _Started;
  const factory AddDriverFormEvent.loadDriver(Driver driver) = _LoadDriver;
  const factory AddDriverFormEvent.driverFirstNameChanged(String value) = _DriverFirstNameChanged;
  const factory AddDriverFormEvent.driverLastNameChanged(String value) = _DriverLastNameChanged;
  const factory AddDriverFormEvent.emailChanged(String value) = _EmailChanged;
  const factory AddDriverFormEvent.contactNumberChanged(PhoneNumber value) = _ContactNumberChanged;
  const factory AddDriverFormEvent.dateOfBirthChanged(DateTime value) = _DateOfBirthChanged;
  const factory AddDriverFormEvent.licenseNumberChanged(String value) = _LicenseNumberChanged;
  const factory AddDriverFormEvent.aadharNumberChanged(String value) = _AadharNumberChanged;
  const factory AddDriverFormEvent.panNumberChanged(String value) = _PanNumberChanged;
  const factory AddDriverFormEvent.licenseValidityUptoChanged(DateTime value) = _LicenseValidityUptoChanged;
  const factory AddDriverFormEvent.addressLine1Changed(String value) = _AddressLine1Changed;
  const factory AddDriverFormEvent.addressLine2Changed(String value) = _AddressLine2Changed;
  const factory AddDriverFormEvent.areaChanged(String value) = _AreaChanged;
  const factory AddDriverFormEvent.cityChanged(String value) = _CityChanged;
  const factory AddDriverFormEvent.stateChanged(String value) = _StateChanged;
  const factory AddDriverFormEvent.countryChanged(String value) = _CountryChanged;
  const factory AddDriverFormEvent.pinCodeChanged(String value) = _PinCodeChanged;
  const factory AddDriverFormEvent.addressChanged(Address address) = _AddressChanged;
  const factory AddDriverFormEvent.submitted(Driver driver) = _Submitted;
  const factory AddDriverFormEvent.updateDriver(Driver driver) = _UpdateDriver;
  // These field are not supported by the API yet..
  const factory AddDriverFormEvent.emergencyContactName(String value) = _EmergencyContactNameChanged;
  const factory AddDriverFormEvent.emergencyContactNumberChanged(PhoneNumber value) = _EmergencyContactNumberChanged;
  const factory AddDriverFormEvent.assignedVehicleChanged(String value) = _AssignedVehicleChanged;
  const factory AddDriverFormEvent.statusChanged(String value) = _StatusChanged;
  const factory AddDriverFormEvent.errorShown() = _ErrorShown;

}