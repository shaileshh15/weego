part of 'driver_profile_bloc.dart';

@freezed
sealed class DriverProfileState with _$DriverProfileState {
  const factory DriverProfileState.initial(int driverId) = Initial;
  const factory DriverProfileState.loading() = Loading;
  const factory DriverProfileState.loaded({required Driver driver}) = Loaded;
  const factory DriverProfileState.error({required String message}) = Error;
}