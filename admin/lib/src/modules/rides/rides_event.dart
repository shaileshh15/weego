part of 'rides_bloc.dart';

@freezed
class RidesEvent with _$RidesEvent {
  const factory RidesEvent.started() = _Started;

  const factory RidesEvent.fetchAllRides(
      int pageSize,
      String? pageToken,
      String? searchQuery,
      String? sortBy,
      bool sortDescending) = _FetchAllRides;
}
