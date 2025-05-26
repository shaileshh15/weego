import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared/shared.dart';
import 'tracking_bloc.dart';
import 'tracking_progress_indicator.dart';

@RoutePage()
class TrackingMapPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  final int tripId;
  //final String viewId = 'map_view_${DateTime.now().millisecondsSinceEpoch}';

  TrackingMapPage({
    super.key,
    required this.tripId,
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
            previous.progress != current.progress ||
            previous.socketStatus != current.socketStatus;
      },
      builder: (context, state) {
        if (state.isLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        return Scaffold(
          appBar: AppBar(
            title: Text('Live Vehicle Trip $tripId '),
            actions: [
              IconButton(
                icon: const Icon(Icons.stop),
                onPressed: () {
                  context.read<TrackingBloc>().add(
                        TrackingEvent.stopTracking(tripId),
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
                  context.read<TrackingBloc>().add(
                      TrackingEvent.mapControllerCreated(controller, tripId));
                },
              ),
              // WebSocket Status Indicator
              Positioned(
                top: 16,
                right: 16,
                child: _buildConnectionIndicator(state.socketStatus),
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


  Widget _buildConnectionIndicator(WebSocketStatus status) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case WebSocketStatus.connected:
        color = Colors.green;
        text = 'Connected';
        icon = Icons.check_circle;
        break;
      case WebSocketStatus.connecting:
        color = Colors.orange;
        text = 'Connecting';
        icon = Icons.autorenew;
        break;
      case WebSocketStatus.disconnected:
        color = Colors.red;
        text = 'Disconnected';
        icon = Icons.error_outline;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(color: color, fontWeight: FontWeight.bold),
          ),
          if (status == WebSocketStatus.connecting)
            Container(
              margin: const EdgeInsets.only(left: 6),
              width: 12,
              height: 12,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
        ],
      ),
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
      create: (context) => getIt<TrackingBloc>()
        ..add(TrackingEvent.plannedRouteLoaded([], tripId)),
      child: this,
    );
  }
}
