part of 'add_driver_form_bloc.dart';

@freezed
sealed class AddDriverFormState with _$AddDriverFormState {
  const factory AddDriverFormState({
    required Driver driverInfo,
    required bool isSubmitting,
    required bool isSuccess,
    required String? errorMessage,
    required List<Vehicle> vehicles,
  }) = _AddDriverFormState;

  factory AddDriverFormState.initial() => AddDriverFormState(
    driverInfo: Driver(),
    isSubmitting: false,
    isSuccess: false,
    errorMessage: null,
    vehicles: [],
  );
}