import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../map/maps_bloc.dart';

class MapWithRoutesWidget extends StatelessWidget {
  const MapWithRoutesWidget({super.key, required this.stops, required this.origin, required this.destination});

  final List<Stop> stops;
  final bool withCurrentLocation = false;
  final LatLng origin;
  final LatLng destination;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance.get<MapsBloc>()..add(MapsEvent.initialize(withCurrentLocation, stops, origin, destination)),
      child: BlocBuilder<MapsBloc, MapsState>(
        builder: (context, state) {
          return Scaffold(
            body: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(double.parse(stops.first.latitude),
                    double.parse(stops.first.longitude)),
                zoom: 12,
              ),
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              mapType: MapType.normal,
              markers: state.markers,
              polylines: state.polylines,
              onMapCreated: (GoogleMapController controller) {
                context.read<MapsBloc>().add(MapsEvent.mapCreated(controller));
              },
            ),
            // floatingActionButton: Column(
            //   mainAxisAlignment: MainAxisAlignment.end,
            //   children: [
            //     FloatingActionButton(
            //       heroTag: 'btn1',
            //       onPressed: () {
            //         context.read<MapsBloc>().add(const MapsEvent.drawRoute());
            //       },
            //       child: const Icon(Icons.route),
            //     ),
            //     const SizedBox(height: 16),
            //     FloatingActionButton(
            //       heroTag: 'btn2',
            //       onPressed: () {
            //         context
            //             .read<MapsBloc>()
            //             .add(const MapsEvent.getCurrentLocation());
            //       },
            //       child: const Icon(Icons.my_location),
            //     ),
            //   ],
            // ),
          );
        },
      ),
    );
  }
}
