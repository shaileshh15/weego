part of 'ride_bloc.dart';

@freezed
class RideState with _$RideState {
  const factory RideState.initial() = _Initial;
  const factory RideState.loading() = _Loading;
  const factory RideState.loaded({required RideDetail ride}) = _Loaded;
  const factory RideState.error({required String message}) = _Error;
}
