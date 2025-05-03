part of 'stop_bloc.dart';

@freezed
class StopState with _$StopState {
  const factory StopState.initial() = _Initial;
  const factory StopState.loading() = _Loading;
  const factory StopState.loaded(RideRoutes ride) = _Loadeed;
  const factory StopState.error(String message) = _Error;
}
