part of 'driver_profile_bloc.dart';

@freezed
sealed class DriverProfileEvent with _$DriverProfileEvent {
  const factory DriverProfileEvent.started(int driverId) = Started;
  const factory DriverProfileEvent.refresh(int driverId) = Refresh;
}