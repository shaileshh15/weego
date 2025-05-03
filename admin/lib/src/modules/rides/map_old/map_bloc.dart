import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'map_repository.dart';

part 'map_event.dart';
part 'map_state.dart';
part 'map_bloc.freezed.dart';
//
// class MapBloc extends Bloc<MapEvent, MapState> {
//   MapBloc() : super(const MapState.initial()) {
//     on<MapEvent>((event, emit) {
//       // TODO: implement event handler
//     });
//   }
// }


class MapBloc extends Bloc<MapEvent, MapState> {
  final MapRepository _mapRepository;

  MapBloc({required MapRepository mapRepository})
      : _mapRepository = mapRepository,
        super(const MapState.initial()) {
    on<_LoadRoute>(_onLoadRoute);
    on<_UpdateCurrentLocation>(_onUpdateCurrentLocation);
    on<_FocusOnStop>(_onFocusOnStop);
  }

  Future<void> _onLoadRoute(
      _LoadRoute event,
      Emitter<MapState> emit,
      ) async {
    emit(const MapState.loading());
    try {
      final routeData = await _mapRepository.getRouteData(event.rideId);
      emit(MapState.loaded(
        routePoints: routeData.routePoints,
        currentLocation: routeData.currentLocation,
        markers: routeData.markers,
        polylines: routeData.polylines,
      ));
    } catch (e) {
      emit(MapState.error(message: e.toString()));
    }
  }

  Future<void> _onUpdateCurrentLocation(
      _UpdateCurrentLocation event,
      Emitter<MapState> emit,
      ) async {
    try {
      final currentState = state;
      if (currentState is _MapLoaded) {
        final updatedMarkers = await _mapRepository.updateVehicleMarker(
          currentState.markers,
          event.location,
        );

        emit(currentState.copyWith(
          currentLocation: event.location,
          markers: updatedMarkers,
        ));
      }
    } catch (e) {
      emit(MapState.error(message: e.toString()));
    }
  }

  Future<void> _onFocusOnStop(
      _FocusOnStop event,
      Emitter<MapState> emit,
      ) async {
    // Implementation to focus map on specific stop
    // This would typically update the camera position
  }
}