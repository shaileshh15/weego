part of 'add_vehicle_bloc.dart';

@freezed
sealed class AddVehicleState with _$AddVehicleState {
  const factory AddVehicleState({
    @Default(Vehicle()) Vehicle vehicle,
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default(false) bool isSuccess,
    @Default('') String errorMessage,
    @Default([]) List<Driver> driverSuggestions,
    @Default([]) List<Attendee> attendeeSuggestions,
    @Default(false) bool isSearchingDrivers,
    @Default(false) bool isSearchingAttendees,
    @Default([]) List<String> uploadedDocuments,
    @Default([]) List<XFile> selectedDocumentFiles,
    required Map<String, TextEditingController> controllers,
    required FormValidationManager validationManager,
  }) = _AddVehicleState;

  factory AddVehicleState.initial() => AddVehicleState(
    vehicle: Vehicle(),
    isLoading: false,
    isSubmitting: false,
    errorMessage: '',
    isSuccess: false,
    driverSuggestions: [],
    attendeeSuggestions: [],
    isSearchingDrivers: false,
    isSearchingAttendees: false,
    uploadedDocuments: [],
    selectedDocumentFiles: [],
    controllers: {
      'vehicleNumber': TextEditingController(),
      'numberPlate': TextEditingController(),
      'model': TextEditingController(),
      'capacity': TextEditingController(),
      'parkingLocation': TextEditingController(),
      'note': TextEditingController(),
    },
    validationManager: FormValidationManager(
      fieldConfigs: {
        'vehicleNumber': FormFieldConfig(
          fieldName: 'Vehicle Number',
          isRequired: false,
          validationPattern: ValidationPattern.alphaNumeric,
        ),
        'numberPlate': FormFieldConfig(
          fieldName: 'Number Plate',
          isRequired: true,
          validationPattern: ValidationPattern.numberPlate,
        ),
        'vehicleType': FormFieldConfig(
          fieldName: 'Vehicle Type',
          isRequired: true,
        ),
        'model': FormFieldConfig(
          fieldName: 'Vehicle Model',
          isRequired: true,
          validationPattern: ValidationPattern.general,
        ),
        'capacity': FormFieldConfig(
          fieldName: 'Capacity',
          isRequired: true,
          validationPattern: ValidationPattern.number,
        ),
        'driverId': FormFieldConfig(
          fieldName: 'Driver',
          isRequired: true,
        ),
        'attendeeId': FormFieldConfig(
          fieldName: 'Attendee',
          isRequired: true,
        ),
        'parkingLocation': FormFieldConfig(
          fieldName: 'Parking Location',
          isRequired: false,
          validationPattern: ValidationPattern.general,
        ),
        'note': FormFieldConfig(
          fieldName: 'Note',
          isRequired: false,
          validationPattern: ValidationPattern.general,
        ),
      },
    ),
  );
}
