part of 'place_bloc.dart';

@freezed
class PlaceState with _$PlaceState {
  const factory PlaceState.initial() = PlaceInitial;
  const factory PlaceState.loading() = PlaceLoading;
  const factory PlaceState.loaded(List<Place> places) = PlaceLoaded;
  const factory PlaceState.error(String message) = PlaceError;
}
