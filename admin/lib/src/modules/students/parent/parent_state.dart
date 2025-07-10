part of 'parent_bloc.dart';

@freezed
sealed class ParentState with _$ParentState {
  factory ParentState.initial(Parents parent) => ParentState(
      parentInfo: parent,
      isFormValid: false,
      phoneController: PhoneController(
          initialValue:
              PhoneNumber(nsn: parent.phoneNumber, isoCode: IsoCode.IN)),
      controllers: {
        'firstName': TextEditingController(text: parent.firstName),
        'lastName': TextEditingController(text: parent.lastName),
        'phoneNumber': TextEditingController(text: parent.phoneNumber),
        'email': TextEditingController(text: parent.email),
        'relationship': TextEditingController(text: parent.relationship.name),
      },
      validationErrors: {},
      validationManager: FormValidationManager(
        fieldConfigs: {
          'firstName': FormFieldConfig(
            fieldName: S.current.firstName,
            isRequired: true,
            validationPattern: ValidationPattern.name,
          ),
          'lastName': FormFieldConfig(
            fieldName: S.current.lastName,
            isRequired: true,
            validationPattern: ValidationPattern.name,
          ),
          'phoneNumber': FormFieldConfig(
            fieldName: 'Phone Number',
            isRequired: true,
            validationPattern: ValidationPattern.phone,
          ),
          'email': FormFieldConfig(
            fieldName: S.current.email,
            isRequired: true,
            validationPattern: ValidationPattern.email,
          ),
          'relationship': FormFieldConfig(
            fieldName: 'Relationship',
            isRequired: true,
          ),
        },
      ));

  const factory ParentState({
    required Parents parentInfo,
    required bool isFormValid,
    required Map<String, TextEditingController> controllers,
    required PhoneController phoneController,
    required Map<String, String?> validationErrors,
    required FormValidationManager validationManager,
  }) = _AddStudentFormState;
}
