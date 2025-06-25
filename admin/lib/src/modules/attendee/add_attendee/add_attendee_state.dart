part of 'add_attendee_bloc.dart';

@freezed
sealed class AddAttendeeState with _$AddAttendeeState {
  const factory AddAttendeeState({
    required Attendee attendee,
    required bool isSubmitting,
    required bool isSuccess,
    required bool isLoading,
    required String errorMessage,
    required Map<String, String> validationErrors,
    required FormValidationManager validationManager,
    required Map<String, TextEditingController> controllers,
    required PhoneController phoneController,
    required PhoneController emergencyPhoneController,
  }) = _AddAttendeeState;

  factory AddAttendeeState.initial() => AddAttendeeState(
    attendee: Attendee(),
    isSubmitting: false,
    isSuccess: false,
    isLoading: false,
    errorMessage: "",
    validationErrors: {},
    validationManager: FormValidationManager(
      fieldConfigs: {
        'firstName': FormFieldConfig(
          fieldName: 'First Name',
          isRequired: true,
          validationPattern: ValidationPattern.name,
        ),
        'lastName': FormFieldConfig(
          fieldName: 'Last Name',
          isRequired: true,
          validationPattern: ValidationPattern.name,
        ),
        'phoneNumber': FormFieldConfig(
          fieldName: 'Phone Number',
          isRequired: true,
          validationPattern: ValidationPattern.phone,
        ),
        'email': FormFieldConfig(
          fieldName: 'Email',
          isRequired: true,
          validationPattern: ValidationPattern.email,
        ),
        'dateOfBirth': FormFieldConfig(
          fieldName: 'Date of Birth',
          isRequired: true,
        ),
        'aadharNumber': FormFieldConfig(
          fieldName: 'Aadhar Number',
          isRequired: true,
          validationPattern: ValidationPattern.aadhar,
        ),
        'panNumber': FormFieldConfig(
          fieldName: 'PAN Number',
          isRequired: true,
          validationPattern: ValidationPattern.pan,
        ),
        'emergencyContactName': FormFieldConfig(
          fieldName: 'Emergency Contact Name',
          isRequired: true,
          validationPattern: ValidationPattern.name,
        ),
        'emergencyContactPhoneNumber': FormFieldConfig(
          fieldName: 'Emergency Contact Phone',
          isRequired: true,
          validationPattern: ValidationPattern.phone,
        ),
      },
    ),
    controllers: {
      'firstName': TextEditingController(),
      'lastName': TextEditingController(),
      'email': TextEditingController(),
      'dateOfBirth': TextEditingController(),
      'aadharNumber': TextEditingController(),
      'panNumber': TextEditingController(),
      'emergencyContactName': TextEditingController(),
    },
    phoneController: PhoneController(
        initialValue: PhoneNumber(nsn: "", isoCode: IsoCode.IN)
    ),
    emergencyPhoneController: PhoneController(
        initialValue: PhoneNumber(nsn: "", isoCode: IsoCode.IN)
    ),
  );
}