part of 'parent_bloc.dart';

@freezed
sealed class ParentState with _$ParentState {
  factory ParentState.initial(Parents parent) =>
      ParentState(
        parentInfo: parent,
        isFormValid: false,
        phoneController: PhoneController(
            initialValue: PhoneNumber(
                nsn: parent.phoneNumber, isoCode: IsoCode.IN)),
        controllers: {
      'firstName': TextEditingController(text: parent.firstName),
      'lastName': TextEditingController(text: parent.lastName),
      'phoneNumber': TextEditingController(text: parent.phoneNumber),
      'email': TextEditingController(text: parent.email),
      'relationship':
      TextEditingController(text: parent.relationship.name),
      },
      );

  const factory ParentState({
    required Parents parentInfo,
    required bool isFormValid,
    required Map<String, TextEditingController> controllers,
    required PhoneController phoneController,
  }) = _AddStudentFormState;
}
