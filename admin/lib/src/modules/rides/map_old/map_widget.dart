import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'map_bloc.dart';
import 'map_repository.dart';

class MapWidget extends StatelessWidget {
  final String rideId;

  const MapWidget({
    Key? key,
    required this.rideId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MapBloc(mapRepository: MapRepository())
        ..add(MapEvent.loadRoute(rideId: "")),
      child: BlocBuilder<MapBloc, MapState>(
        builder: (context, state) {
          switch (state) {
            case MapInitial _:
              return const Center(child: Text('Map initializing...'));
            case MapLoading _:
              return const Center(child: CircularProgressIndicator());
            case MapError(:final message):
              return Center(child: Text('Error: ${state.message}'));
            case MapLoaded(
                :final List<LatLng> routePoints,
                :final LatLng currentLocation,
                :final Set<Marker> markers,
                :final Set<Polyline> polylines,
              ):
              return GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: currentLocation,
                  zoom: 14.0,
                ),
                markers: markers,
                polylines: polylines,
                myLocationEnabled: false,
                zoomControlsEnabled: true,
                onMapCreated: (controller) {
                  // Store controller if needed
                },
              );
          }
        },
      ),
    );
  }
}
