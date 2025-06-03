part of 'add_vehicle_bloc.dart';

@freezed
sealed class AddVehicleState with _$AddVehicleState {
  const factory AddVehicleState({
    @Default(Vehicle()) Vehicle vehicle,
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default('') String errorMessage,
    @Default({}) Map<String, String> validationErrors,
    @Default([]) List<Driver> driverSuggestions,
    @Default([]) List<Attendee> attendeeSuggestions,
    @Default(false) bool isSearchingDrivers,
    @Default(false) bool isSearchingAttendees,
  }) = _AddVehicleState;
}
