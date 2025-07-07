part of 'stop_bloc.dart';

@freezed
sealed class StopState with _$StopState {
  const factory StopState.initial() = Initial;
  const factory StopState.loading() = Loading;
  const factory StopState.loaded(RideRoutes ride) = Loaded;
  const factory StopState.error(String message) = Error;
}
