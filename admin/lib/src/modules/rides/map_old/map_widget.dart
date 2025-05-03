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
      create: (context) => MapBloc(mapRepository: MapRepository())..add(MapEvent.loadRoute(rideId: "")),
      child: BlocBuilder<MapBloc, MapState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Center(child: Text('Map initializing...')),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (message) => Center(child: Text('Error: $message')),
            loaded: (routePoints, currentLocation, markers, polylines) {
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
            },
          );
        },
      ),
    );
  }
}
