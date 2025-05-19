import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared/shared.dart';
import 'tracking_bloc.dart';
import 'tracking_progress_indicator.dart';

@RoutePage()
class TrackingMapPage extends StatelessWidget with LogMixin implements AutoRouteWrapper {
  final int vehicleId;

  //final CameraPosition initialCameraPosition;

  const TrackingMapPage({
    super.key,
    required this.vehicleId,
  });

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TrackingBloc, TrackingState>(
      listenWhen: (previous, current) =>
          previous.error != current.error && current.error != null,
      listener: (context, state) {
        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error!)),
          );
        }
      },
      buildWhen: (previous, current) {
        // logD("buildWhen current: $current previous $previous");
        return previous.markers != current.markers ||
            previous.polylines != current.polylines ||
            previous.isLoading != current.isLoading ||
            previous.progress != current.progress;
      },
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: const Text('Live Vehicle Tracking'),
            actions: [
              IconButton(
                icon: const Icon(Icons.stop),
                onPressed: () {
                  context.read<TrackingBloc>().add(
                        const TrackingEvent.stopTracking(),
                      );
                },
              ),
            ],
          ),
          body: Stack(
            children: [
              GoogleMap(
                initialCameraPosition: _getCameraPosition(state),
                markers: state.markers,
                polylines: state.polylines,
                mapType: MapType.normal,
                myLocationEnabled: true,
                myLocationButtonEnabled: true,
                zoomControlsEnabled: true,
                onMapCreated: (controller) {
                  // Can store controller if needed for later use
                  context
                      .read<TrackingBloc>()
                      .add(TrackingEvent.mapControllerCreated(controller));
                },
              ),
              if (state.isLoading)
                const Center(
                  child: CircularProgressIndicator(),
                ),
              if (state.progress > 0)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 16,
                  child: TrackingProgressIndicator(progress: state.progress),
                ),
            ],
          ),
        );
      },
    );
  }

  CameraPosition _getCameraPosition(TrackingState state) {
    // logD("State $state");
    if (state.plannedRoute.isNotEmpty) {
      return CameraPosition(
        target: LatLng(double.parse(state.plannedRoute.first.latitude),
            double.parse(state.plannedRoute.first.longitude)),
        zoom: 16,
      );
    } else {
      return CameraPosition(
        target: LatLng(
          state.polylines.first.points.first.latitude,
          state.polylines.first.points.first.longitude,
        ),
        zoom: 16.0,
      );
    }
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<TrackingBloc>()..add(TrackingEvent.plannedRouteLoaded([], vehicleId)),
      child: this,
    );
  }
}
