part of 'add_attendee_bloc.dart';

@freezed
class AddAttendeeEvent with _$AddAttendeeEvent {
  const factory AddAttendeeEvent.started() = _Started;
  const factory AddAttendeeEvent.loadAttendee(Attendee? attendee) = _LoadAttendee;

  const factory AddAttendeeEvent.attendeeFirstNameChanged(String value) =
      _AttendeeFirstNameChanged;

  const factory AddAttendeeEvent.attendeeLastNameChanged(String value) =
      _AttendeeLastNameChanged;

  const factory AddAttendeeEvent.emailAddressChanged(String value) =
      _EmailAddressChanged;

  const factory AddAttendeeEvent.panCardChanged(String? value) =
      _PanCardChanged;

  const factory AddAttendeeEvent.aadharChanged(String value) = _AadharChanged;

  const factory AddAttendeeEvent.phoneNumberChanged(PhoneNumber value) =
      _PhoneNumberChanged;

  const factory AddAttendeeEvent.dateOfBirthChanged(DateTime query) =
      _DateOfBirthChanged;

  const factory AddAttendeeEvent.ageChanged(String age) = _AgeChanged;

  const factory AddAttendeeEvent.emergencyContactNameChanged(String query) =
      _EmergencyContactNameChanged;

  const factory AddAttendeeEvent.emergencyContactPhoneNumberChanged(
      PhoneNumber phoneNumber) = _EmergencyContactPhoneNumberChanged;

  const factory AddAttendeeEvent.pincodeChanged(String value) = _PincodeChanged;

  const factory AddAttendeeEvent.areaChanged(String value) = _AreaChanged;

  const factory AddAttendeeEvent.cityChanged(String value) = _CityChanged;

  const factory AddAttendeeEvent.stateChanged(String value) = _StateChanged;

  const factory AddAttendeeEvent.countryChanged(String value) = _CountryChanged;

  const factory AddAttendeeEvent.addressChanged(Address value) =
      _AddressChanged;

  const factory AddAttendeeEvent.addressLine1Changed(String value) =
      _AddressLine1Changed;

  const factory AddAttendeeEvent.addressLine2Changed(String value) =
      _AddressLine2Changed;

  const factory AddAttendeeEvent.submitted() = _Submitted;
  const factory AddAttendeeEvent.updateAttendee(Attendee attendee) =
      _UpdateAttendee;
  const factory AddAttendeeEvent.errorShown() = _ErrorShown;
}
