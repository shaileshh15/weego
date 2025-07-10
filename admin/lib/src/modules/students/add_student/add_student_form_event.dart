part of 'add_student_form_bloc.dart';

@freezed
sealed class AddStudentFormEvent with _$AddStudentFormEvent {
  const factory AddStudentFormEvent.started() = _Started;
  const factory AddStudentFormEvent.loadStudent(StudentInfo studentInfo) = _LoadStudent;
  const factory AddStudentFormEvent.studentFirstNameChanged(String value) = _StudentFirstNameChanged;
  const factory AddStudentFormEvent.studentLastNameChanged(String value) = _StudentLastNameChanged;
  const factory AddStudentFormEvent.studentRollNoChanged(String value) = _StudentRollNoChanged;
  const factory AddStudentFormEvent.dateOfBirthChanged(DateTime value) = _DateOfBirthChanged;
  const factory AddStudentFormEvent.genderChanged(Gender value) = _GenderChanged;
  const factory AddStudentFormEvent.gradeChanged(Grade value) = _GradeChanged;
  // const factory AddStudentFormEvent.sectionChanged(String value) = _SectionChanged;
  //const factory AddStudentFormEvent.teacherNameChanged(String value) = _TeacherNameChanged;
  // const factory AddStudentFormEvent.teacherPhoneChanged(String value) = _TeacherPhoneChanged;
  // const factory AddStudentFormEvent.fatherNameChanged(String value) = _FatherNameChanged;
  // const factory AddStudentFormEvent.fatherPhoneChanged(PhoneNumber? value) = _FatherPhoneChanged;
  // const factory AddStudentFormEvent.fatherEmailChanged(String value) = _FatherEmailChanged;
  // const factory AddStudentFormEvent.motherNameChanged(String value) = _MotherNameChanged;
  // const factory AddStudentFormEvent.motherPhoneChanged(PhoneNumber? value) = _MotherPhoneChanged;
  // const factory AddStudentFormEvent.motherEmailChanged(String value) = _MotherEmailChanged;
  const factory AddStudentFormEvent.addressLine1Changed(String value) = _AddressLine1Changed;
  const factory AddStudentFormEvent.addressLine2Changed(String value) = _AddressLine2Changed;
  const factory AddStudentFormEvent.pincodeChanged(String value) = _PincodeChanged;
  const factory AddStudentFormEvent.areaChanged(String value) = _AreaChanged;
  const factory AddStudentFormEvent.cityChanged(String value) = _CityChanged;
  const factory AddStudentFormEvent.stateChanged(String value) = _StateChanged;
  const factory AddStudentFormEvent.countryChanged(String value) = _CountryChanged;
  const factory AddStudentFormEvent.addressChanged(Address value) = _AddressChanged;
  const factory AddStudentFormEvent.latitudeChanged(double value) = _LatitudeChanged;
  const factory AddStudentFormEvent.longitudeChanged(double value) = _LongitudeChanged;
  // const factory AddStudentFormEvent.assignedRouteChanged(String value) = _AssignedRouteChanged;
  // const factory AddStudentFormEvent.assignedStopsChanged(String value) = _AssignedStopsChanged;
  const factory AddStudentFormEvent.studentImageChanged(String value) = _StudentImageChanged;
  const factory AddStudentFormEvent.submitted(StudentInfo studentInfo) = _Submitted;
  const factory AddStudentFormEvent.updateStudent(StudentInfo studentInfo) = _UpdateStudent;
  const factory AddStudentFormEvent.clear() = _Clear;
  const factory AddStudentFormEvent.errorShown() = _ErrorShown;

// Add other events for remaining fields
}
