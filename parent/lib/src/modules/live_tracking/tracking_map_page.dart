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

  TrackingMapPage({
    super.key,
    required this.tripId,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<TrackingBloc, TrackingState>(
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
            return _buildSkeletonLoader(context);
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
                  myLocationEnabled: false,
                  myLocationButtonEnabled: false,
                  zoomControlsEnabled: false,
                  mapToolbarEnabled: false,
                  compassEnabled: false,
                  trafficEnabled: false,
                  buildingsEnabled: false,
                  onMapCreated: (controller) {
                    context.read<TrackingBloc>().add(
                        TrackingEvent.mapControllerCreated(controller, tripId, studentId));
                  },
                ),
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
                            const DragHandleWidget(),
                            ActionButtonsWidget(),
                            DriverInfoWidget(driver: state.ride?.driver),
                            BusInfoWidget(),
                            StudentInfoWidget(state.child),
                            TripTimelineWidget(
                                pickupRide: state.child?.pickupStop,
                                dropOffRide: state.child?.dropOffStop
                            ),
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
      ),
    );
  }

  Widget _buildSkeletonLoader(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Container(
          width: 200,
          height: 20,
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(4),
          ),
        ),
      ),
      body: Stack(
        children: [
          // Map skeleton
          Container(
            color: Colors.grey[200],
            width: double.infinity,
            height: double.infinity,
            child: Center(
              child: SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ),
          ),
      
          // Bottom sheet skeleton
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: MediaQuery.of(context).size.height * 0.5,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                child: Column(
                  spacing: 16,
                  children: [
                    const DragHandleWidget(),
                      
                    // Action buttons skeleton
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: List.generate(4, (index) =>
                            Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: 60,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            )
                        ),
                      ),
                    ),
                      
                    const SizedBox(height: 24),
                      
                    // Driver info skeleton
                    _buildSkeletonCard(context),
                      
                    // Bus info skeleton
                    _buildSkeletonCard(context),
                      
                    // Student info skeleton
                    _buildSkeletonCard(context),
                      
                    // Timeline skeleton
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: double.infinity,
                                  height: 16,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  width: 200,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: Colors.grey[300],
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeletonCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Container(
        width: double.infinity,
        height: 100,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 150,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 100,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 120,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionIndicator(WebSocketStatus status) {
    // Existing connection indicator code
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
    const double cameraZoomLevel = 18.0;
    const double tilt = 20.0;
    
    if (state.plannedRoute.isNotEmpty) {
      return CameraPosition(
        target: LatLng(state.plannedRoute.first.latitude,
            state.plannedRoute.first.longitude),
        zoom: cameraZoomLevel,
        tilt: tilt,
      );
    } else if (state.polylines.isNotEmpty) {
      return CameraPosition(
        target: LatLng(
          state.polylines.first.points.first.latitude,
          state.polylines.first.points.first.longitude,
        ),
        zoom: cameraZoomLevel,
        tilt: tilt,
      );
    } else {
      // Default fallback position
      return const CameraPosition(
        target: LatLng(0.0, 0.0),
        zoom: cameraZoomLevel,
        tilt: tilt,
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