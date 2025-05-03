part of 'place_bloc.dart';

@freezed
class PlaceEvent with _$PlaceEvent {
  const factory PlaceEvent.started() = _Started;
  const factory PlaceEvent.search(String query) = _PlaceSearchEvent;
  const factory PlaceEvent.clear() = _PlaceClearEvent;
}
