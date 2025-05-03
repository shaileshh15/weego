part of 'place_bloc.dart';

@freezed
class PlaceState with _$PlaceState {
  const factory PlaceState.initial() = _PlaceInitial;
  const factory PlaceState.loading() = _PlaceLoading;
  const factory PlaceState.loaded(List<Place> places) = _PlaceLoaded;
  const factory PlaceState.error(String message) = _PlaceError;
}
