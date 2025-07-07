part of 'rides_bloc.dart';

@freezed
sealed class RidesEvent with _$RidesEvent {
  const factory RidesEvent.started() = _Started;

  const factory RidesEvent.fetchAllRides(
      int pageSize,
      String? pageToken,
      Status? status,
      String? sortBy,
      bool sortDescending) = _FetchAllRides;
}
