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
    required Map<String, TextEditingController> controllers,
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
        },
      );
}
