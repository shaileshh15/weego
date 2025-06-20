import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:parent/src/modules/live_tracking/student_info/student_info_widget.dart';
import 'package:parent/src/modules/live_tracking/trip_timeline/trip_timeline_widget.dart';
import 'package:shared/shared.dart';
import '../trip/driverinfo/driver_info_widget.dart';
import 'action_buttons/action_buttons_widget.dart';
import 'bus_info/bus_info_widget.dart';
import 'tracking_bloc.dart';
import 'tracking_progress_indicator.dart';

@RoutePage()
class TrackingMapPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  final int tripId;
  final int studentId;

  //final String viewId = 'map_view_${DateTime.now().millisecondsSinceEpoch}';

  TrackingMapPage({
    super.key,
    required this.tripId,
    required this.studentId,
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
            previous.error != current.error ||
            previous.child != current.child ||
            previous.plannedRoute != current.plannedRoute ||
            previous.mapController != current.mapController ||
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
            title: Text(
              DateTime.now()
                  .toStringWithFormat(DateTimeFormatConstants.uiLongDateTime),
            ),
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
                      TrackingEvent.mapControllerCreated(controller, tripId, studentId));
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

              DraggableScrollableSheet(
                initialChildSize: 0.5,
                minChildSize: 0.25,
                maxChildSize: 0.85,
                builder: (context, scrollController) {
                  return Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Drag handle indicator
                          DragHandleWidget(),

                          // Action buttons row
                          ActionButtonsWidget(),

                          // Student info section
                          DriverInfoWidget(driver: state.ride?.driver),
                          // Bus info section
                          BusInfoWidget(),

                          // Student info section
                          StudentInfoWidget(state.child),

                          // Trip timeline section
                          TripTimelineWidget(pickupRide: state.child?.pickupStop , dropOffRide: state.child?.dropOffStop ),
                        ],
                      ),
                    ),
                  );
                },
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


class DragHandleWidget extends StatelessWidget {
  const DragHandleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 12.0, bottom: 8.0),
        child: Container(
          width: 40,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}