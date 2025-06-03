part of 'ride_bloc.dart';

@freezed
sealed class RideState with _$RideState {
  const factory RideState.initial() = Initial;
  const factory RideState.loading() = Loading;
  const factory RideState.loaded({required RideDetail ride}) = Loaded;
  const factory RideState.error({required String message}) = Error;
}
