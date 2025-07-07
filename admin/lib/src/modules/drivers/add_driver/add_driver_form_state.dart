part of 'add_driver_form_bloc.dart';

@freezed
sealed class AddDriverFormState with _$AddDriverFormState {
  const factory AddDriverFormState({
    required Driver driverInfo,
    required bool isSubmitting,
    required bool isLoading,
    required bool isSuccess,
    required String? errorMessage,
    required List<Vehicle> vehicles,
    required PhoneController phoneController,
    required PhoneController emergencyPhoneController,
    required Map<String, TextEditingController> controllers,
    required Map<String, String?> validationErrors,
    required FormValidationManager validationManager,
  }) = _AddDriverFormState;

  factory AddDriverFormState.initial() => AddDriverFormState(
      driverInfo: Driver(),
      isSubmitting: false,
      isLoading: false,
      isSuccess: false,
      errorMessage: null,
      vehicles: [],
      phoneController: PhoneController(
          initialValue: PhoneNumber(nsn: "", isoCode: IsoCode.IN)),
      emergencyPhoneController: PhoneController(
          initialValue: PhoneNumber(nsn: "", isoCode: IsoCode.IN)),
      controllers: {
        'firstName': TextEditingController(),
        'lastName': TextEditingController(),
        'email': TextEditingController(),
        'dateOfBirth': TextEditingController(),
        'emergencyContactNumber': TextEditingController(),
        'licenseNumber': TextEditingController(),
        'aadharNumber': TextEditingController(),
        'panNumber': TextEditingController(),
        'licenseValidityUpto': TextEditingController(),
        'emergencyContactName': TextEditingController(),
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
            fieldName: 'Driver Phone',
            isRequired: true,
            validationPattern: ValidationPattern.phone,
          ),
          'email': FormFieldConfig(
            fieldName: S.current.email,
            isRequired: true,
            validationPattern: ValidationPattern.email,
          ),
          'aadharNumber': FormFieldConfig(
            fieldName: S.current.addharNo,
            isRequired: true,
            validationPattern: ValidationPattern.aadhar,
          ),
          'panNumber': FormFieldConfig(
            fieldName: S.current.panCardNo,
            isRequired: false,
            validationPattern: ValidationPattern.pan,
          ),
          'licenseNumber': FormFieldConfig(
            fieldName: S.current.licenceNo,
            isRequired: true,
            validationPattern: ValidationPattern.licenseNumber,
          ),
          'licenseValidityUpto': FormFieldConfig(
            fieldName: S.current.licenceExpDate,
            isRequired: true,
          ),
          'emergencyContactName': FormFieldConfig(
            fieldName: 'Emergency Contact Name',
            isRequired: true,
            validationPattern: ValidationPattern.name,
          ),
          'emergencyContactPhoneNumber': FormFieldConfig(
            fieldName: 'Emergency Contact Phone Number',
            isRequired: true,
            validationPattern: ValidationPattern.phone,
          ),
        },
      ),
  );

}
