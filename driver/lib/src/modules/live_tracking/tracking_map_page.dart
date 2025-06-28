import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared/shared.dart';
import 'tracking_bloc.dart';
import 'tracking_progress_indicator.dart';

@RoutePage()
class TrackingMapPage extends StatelessWidget with LogMixin implements AutoRouteWrapper {
  final int rideId;
  final CameraPosition initialCameraPosition;

  const TrackingMapPage({
    super.key,
    required this.rideId,
    this.initialCameraPosition = const CameraPosition(
      target: LatLng(37.42796133580664, -122.085749655962),
      zoom: 14.4746,
    ),
  });

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
        create: (context) => getIt<TrackingBloc>(), child: this);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TrackingBloc, TrackingState>(
      listenWhen: (previous, current) =>
          previous.error != current.error ||  previous.toastMessage != current.toastMessage,
      listener: (context, state) {
        logD("Listing  ${state.toastMessage}");
        if (state.toastMessage != null) {
          logD("state.toastMessage ${state.toastMessage}");
          infoToast(
            context,
            title: state.toastMessage,
          );
        }

        if (state.error != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error!)),
          );
        }
      },
      buildWhen: (previous, current) {
        return previous.markers != current.markers ||
            previous.toastMessage != current.toastMessage ||
            previous.polylines != current.polylines ||
            previous.isLoading != current.isLoading ||
            previous.directionMode != current.directionMode ||
            previous.currentLocation != current.currentLocation ||
            previous.socketStatus != current.socketStatus ||
            previous.nextStop != current.nextStop ||
            previous.progress != current.progress;
      },
      builder: (context, state) {
        return Scaffold(
          body: Stack(
            children: [
              // Main Map
              GoogleMap(
                initialCameraPosition: _getCameraPosition(state),
                markers: state.markers,
                polylines: state.polylines,
                mapType: MapType.normal,
                myLocationEnabled: true,
                myLocationButtonEnabled: false,
                // We'll add our own button
                zoomControlsEnabled: false,
                // Hide default zoom controls
                compassEnabled: !state.directionMode,
                trafficEnabled: true,
                // Show traffic data
                rotateGesturesEnabled: !state.directionMode,
                // Prevent rotation in direction mode
                tiltGesturesEnabled: !state.directionMode,
                // Prevent tilting in direction mode
                onMapCreated: (controller) {
                  context.read<TrackingBloc>().add(
                      TrackingEvent.mapControllerCreated(controller, rideId));
                },
              ),

              // Positioned(
              //   top: 16,
              //   right: 16,
              //   child: _buildConnectionIndicator(state.socketStatus),
              // ),
              // Loading indicator
              if (state.isLoading)
                const Center(child: CircularProgressIndicator()),

              // Navigation direction banner (styled like Google Maps)
              if (state.directionMode)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Column(
                    spacing: 4,
                    children: [
                      // Status bar spacer
                      SizedBox(height: MediaQuery.of(context).padding.top),

                      // Main direction card
                      Container(
                        margin: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.green.shade700,
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.2),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            // Direction header - main direction info
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  // Direction icon
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: const Icon(Icons.arrow_upward,
                                        color: Colors.black, size: 28),
                                  ),
                                  const SizedBox(width: 16),
                                  // Destination details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'towards',
                                          style: TextStyle(
                                            color: Colors.green.shade100,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Text(
                                          // Dynamic next stop name
                                          state.nextStop?.name ??
                                              'Next Destination',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 20,
                                          ),
                                        ),
                                        if (state.nextStop?.address != null)
                                          Text(
                                            state.nextStop!.address!,
                                            style: TextStyle(
                                              color: Colors.green.shade100,
                                              fontSize: 12,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            maxLines: 1,
                                          ),
                                      ],
                                    ),
                                  ),
                                  // Action button
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      backgroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 8),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                    ),
                                    onPressed: () {
                                      // Show stops details dialog
                                      _showStopsDetails(context, state);
                                    },
                                    child: Text(
                                      'Show details',
                                      style: TextStyle(
                                          color: Colors.green.shade700),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Optional secondary direction info (e.g. "Then turn left")
                            if (state.nextTurnInstruction != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 12),
                                color: Colors.green.shade800,
                                child: Row(
                                  children: [
                                    const Text(
                                      'Then',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Icon(
                                      _getTurnIcon(state.nextTurnInstruction!),
                                      color: Colors.white,
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),

                      _buildConnectionIndicator(state.socketStatus)
                    ],
                  ),
                ),

              // Speed indicator (bottom left)
              if (state.directionMode &&
                  state.currentLocation?.speed.isNotEmpty == true)
                Positioned(
                  left: 16,
                  bottom: 120,
                  child: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.7),
                      shape: BoxShape.circle,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _formatSpeed(state.currentLocation!.speed),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Text(
                          'km/h',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),

              // Bottom controls bar with ETA and distance
              if (state.directionMode)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 100,
                    color: Colors.black.withValues(alpha: 0.8),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Close navigation button
                        IconButton(
                          icon: const Icon(Icons.close,
                              color: Colors.white, size: 28),
                          onPressed: () async {
                            final shouldStop =
                                await _showStopTripDialog(context);
                            if (!context.mounted) return;
                            context
                                .read<TrackingBloc>()
                                .add(const TrackingEvent.toggleDirectionMode());
                            context.read<TrackingBloc>().add(
                                TrackingEvent.stopTracking(
                                    rideId, shouldStop ?? false));
                          },
                        ),
                        // ETA and distance
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              state.estimatedTimeOfArrival ?? '-- min',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.bold,
                                fontSize: 20,
                              ),
                            ),
                            Text(
                              '${state.distanceToDestination ?? '--'} • ${state.estimatedArrivalTime ?? '--'}',
                              style: const TextStyle(
                                  color: Colors.white70, fontSize: 14),
                            ),
                          ],
                        ),
                        // Settings button
                        IconButton(
                          icon: const Icon(Icons.settings, color: Colors.white),
                          onPressed: () {
                            // Show navigation settings
                          },
                        ),
                      ],
                    ),
                  ),
                ),

              // App bar when not in direction mode
              if (!state.directionMode)
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top,
                      left: 8,
                      right: 8,
                      bottom: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.6),
                          Colors.transparent,
                        ],
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          icon:
                              const Icon(Icons.arrow_back, color: Colors.white),
                          onPressed: () => context.router.maybePop(),
                        ),
                        const Expanded(
                          child: Text(
                            'Live Vehicle Tracking',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        // IconButton(
                        //   icon:
                        //       const Icon(Icons.navigation, color: Colors.white),
                        //   tooltip: 'Switch to Direction mode',
                        //   onPressed: () async {
                        //     final shouldStop =
                        //         await _showStopTripDialog(context);
                        //     if (shouldStop == true) {
                        //       if (!context.mounted) return;
                        //       context.read<TrackingBloc>().add(
                        //           const TrackingEvent.toggleDirectionMode());
                        //       context
                        //           .read<TrackingBloc>()
                        //           .add(TrackingEvent.startTracking(rideId, ""));
                        //     }
                        //   },
                        // ),
                        // IconButton(
                        //   icon: const Icon(Icons.stop, color: Colors.white),
                        //   onPressed: () {
                        //     context
                        //         .read<TrackingBloc>()
                        //         .add(TrackingEvent.stopTracking(rideId));
                        //   },
                        // ),
                      ],
                    ),
                  ),
                ),

              // Recenter button
              Positioned(
                bottom: state.directionMode ? 80 : 20,
                right: 16,
                child: FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.gps_fixed, color: Colors.black87),
                  onPressed: () => _recenterMap(context, state),
                ),
              ),

              // Progress indicator
              if (state.progress > 0 && !state.directionMode)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 70, // Make room for the recenter button
                  child: TrackingProgressIndicator(progress: state.progress),
                ),
            ],
          ),
        );
      },
    );
  }

  Future<bool?> _showStopTripDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Trip?'),
        content: const Text('Are you sure you want to stop the trip?'),
        actions: [
          TextButton(
            onPressed: () => context.router.maybePop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => context.router.maybePop(true),
            child: const Text('Stop'),
          ),
        ],
      ),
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

  String _formatSpeed(String speedStr) {
    double? speed = double.tryParse(speedStr);
    if (speed == null) return '0';
    return speed.toStringAsFixed(0);
  }

  IconData _getTurnIcon(String instruction) {
    // Map instruction text to appropriate icon
    if (instruction.contains('left')) {
      return Icons.turn_left;
    } else if (instruction.contains('right')) {
      return Icons.turn_right;
    } else if (instruction.contains('straight')) {
      return Icons.arrow_upward;
    } else {
      return Icons.arrow_forward;
    }
  }

  void _showStopsDetails(BuildContext context, TrackingState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          children: [
            // Handle indicator
            Container(
              margin: const EdgeInsets.symmetric(vertical: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'Trip Stops',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: state.allStops?.length ?? 0,
                itemBuilder: (context, index) {
                  final stop = state.allStops![index];
                  final isNextStop = state.nextStop?.id == stop.id;

                  return ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isNextStop ? Colors.green : Colors.grey[300],
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: isNextStop ? Colors.white : Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      stop.name ?? 'Stop ${stop.id}',
                      style: TextStyle(
                        fontWeight:
                            isNextStop ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                    subtitle: Text(stop.address ?? ''),
                    trailing: isNextStop
                        ? const Icon(Icons.navigate_next, color: Colors.green)
                        : null,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _recenterMap(BuildContext context, TrackingState state) {
    if (state.currentLocation == null || state.mapController == null) return;

    final latitude = double.parse(state.currentLocation!.latitude);
    final longitude = double.parse(state.currentLocation!.longitude);
    double heading = 0;

    if (state.currentLocation!.heading.isNotEmpty) {
      heading = double.tryParse(state.currentLocation!.heading) ?? 0;
    }

    state.mapController!.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(latitude, longitude),
          zoom: 17.0,
          bearing: state.directionMode ? heading : 0,
          tilt: state.directionMode ? 45.0 : 0,
        ),
      ),
    );
  }

  CameraPosition _getCameraPosition(TrackingState state) {
    if (state.currentLocation != null) {
      final latitude = double.parse(state.currentLocation!.latitude);
      final longitude = double.parse(state.currentLocation!.longitude);
      double heading = 0;

      if (state.currentLocation!.heading.isNotEmpty) {
        heading = double.tryParse(state.currentLocation!.heading) ?? 0;
      }

      return CameraPosition(
        target: LatLng(latitude, longitude),
        zoom: 17.0,
        bearing: state.directionMode ? heading : 0,
        tilt: state.directionMode ? 20.0 : 0,
      );
    }
    return initialCameraPosition;
  }
}
