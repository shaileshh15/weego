import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import '../bloc/progressive_navigation_bloc.dart';
import '../services/progressive_route_manager.dart';
import '../widgets/progressive_navigation_map_widget.dart';
import '../widgets/progressive_navigation_controls.dart';
import '../widgets/lane_guidance_overlay.dart';

@RoutePage()
class ProgressiveNavigationPage extends StatelessWidget {
  const ProgressiveNavigationPage({
    super.key,
    required this.tripId,
  });

  final int tripId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance<ProgressiveNavigationBloc>()
        ..add(ProgressiveNavigationEvent.initializeProgressiveNavigation(tripId: tripId)),
      child: _ProgressiveNavigationView(tripId: tripId),
    );
  }
}

class _ProgressiveNavigationView extends StatefulWidget {
  const _ProgressiveNavigationView({required this.tripId});

  final int tripId;

  @override
  State<_ProgressiveNavigationView> createState() => _ProgressiveNavigationViewState();
}

class _ProgressiveNavigationViewState extends State<_ProgressiveNavigationView>
    with LogMixin {
  gmaps.GoogleMapController? _mapController;
  final double cameraZoomLevel = 18;
  final double tilt = 20;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.black,
      body: BlocConsumer<ProgressiveNavigationBloc, ProgressiveNavigationState>(
        listener: (context, state) {
          switch (state) {
            case Initial():
              // No action needed for initial state
              break;
            case Loading():
              // No action needed for loading state
              break;
            case Loaded loadedState:
              // Handle state changes like arrival notifications
              if (loadedState.hasArrivedAtCurrentStop) {
                _showArrivalDialog(context, loadedState.activeSegmentIndex, loadedState.rideDetail.stops);
              }
              
              if (loadedState.allStopsCompleted) {
                _showTripCompletedDialog(context);
              }
              break;
            case Error errorState:
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(errorState.message),
                  backgroundColor: Colors.red,
                ),
              );
              break;
          }
        },
        builder: (context, state) {
          switch (state) {
            case Initial():
              return const Center(child: CircularProgressIndicator());
            
            case Loading():
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Initializing progressive navigation...'),
                  ],
                ),
              );
            
            case Loaded loadedState:
              return _buildLoadedView(
                context,
                loadedState.rideDetail,
                loadedState.routeSegments,
                loadedState.activeSegmentIndex,
                loadedState.polylines,
                loadedState.markers,
                loadedState.vehiclePosition,
                loadedState.vehicleSpeed,
                loadedState.distanceToNextStop,
                loadedState.currentLane,
                loadedState.isNavigationActive,
                loadedState.isStartingTrip,
                loadedState.hasArrivedAtCurrentStop,
                loadedState.allStopsCompleted,
              );
            
            case Error errorState:
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, color: Colors.red, size: 64),
                    const SizedBox(height: 16),
                    Text('Error: ${errorState.message}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        context.read<ProgressiveNavigationBloc>().add(
                          ProgressiveNavigationEvent.initializeProgressiveNavigation(
                            tripId: widget.tripId,
                          ),
                        );
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
              
            default:
              return const Center(
                child: Text('Unknown state'),
              );
          }
        },
      ),
    );
  }

  Widget _buildLoadedView(
    BuildContext context,
    RideDetail rideDetail,
    List<RouteSegment> routeSegments,
    int activeSegmentIndex,
    Set<gmaps.Polyline> polylines,
    Set<gmaps.Marker> markers,
    gmaps.LatLng vehiclePosition,
    double vehicleSpeed,
    double distanceToNextStop,
    String currentLane,
    bool isNavigationActive,
    bool isStartingTrip,
    bool hasArrivedAtCurrentStop,
    bool allStopsCompleted,
  ) {
    return Stack(
      children: [
        // Progressive Navigation Map - Full Screen
        Positioned.fill(
          child: ProgressiveNavigationMapWidget(
            polylines: polylines,
            markers: markers,
            vehiclePosition: vehiclePosition,
            routeSegments: routeSegments,
            activeSegmentIndex: activeSegmentIndex,
            onMapCreated: (controller) {
              _mapController = controller;
              _focusOnActiveSegment(routeSegments, activeSegmentIndex);
            },
            onCameraMove: (position) {
              // Handle camera movements if needed
            },
          ),
        ),

        // Lane Guidance Overlay
        if (isNavigationActive && routeSegments.isNotEmpty && activeSegmentIndex < routeSegments.length)
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: SafeArea(
              child: LaneGuidanceOverlay(
                activeSegment: routeSegments[activeSegmentIndex],
                currentLane: currentLane,
                vehicleSpeed: vehicleSpeed,
              ),
            ),
          ),

        // Progressive Navigation Controls
        Positioned(
          bottom: 20,
          left: 16,
          right: 16,
          child: SafeArea(
            child: ProgressiveNavigationControls(
              rideDetail: rideDetail,
              routeSegments: routeSegments,
              activeSegmentIndex: activeSegmentIndex,
              isNavigationActive: isNavigationActive,
              isStartingTrip: isStartingTrip,
              hasArrivedAtCurrentStop: hasArrivedAtCurrentStop,
              allStopsCompleted: allStopsCompleted,
              onStartTrip: () {
                context.read<ProgressiveNavigationBloc>().add(
                  const ProgressiveNavigationEvent.startProgressiveTrip(),
                );
              },
              onCompleteStop: () {
                context.read<ProgressiveNavigationBloc>().add(
                  const ProgressiveNavigationEvent.completeCurrentStop(),
                );
              },
              onEndTrip: () {
                context.read<ProgressiveNavigationBloc>().add(
                  const ProgressiveNavigationEvent.endProgressiveTrip(),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  void _focusOnActiveSegment(List<RouteSegment> routeSegments, int activeIndex) {
    if (activeIndex < routeSegments.length && _mapController != null) {
      final activeSegment = routeSegments[activeIndex];
      
      // Calculate bounds for the active segment
      double minLat = activeSegment.startLocation.latitude;
      double maxLat = activeSegment.endLocation.latitude;
      double minLng = activeSegment.startLocation.longitude;
      double maxLng = activeSegment.endLocation.longitude;

      if (minLat > maxLat) {
        final temp = minLat;
        minLat = maxLat;
        maxLat = temp;
      }
      if (minLng > maxLng) {
        final temp = minLng;
        minLng = maxLng;
        maxLng = temp;
      }

      final bounds = gmaps.LatLngBounds(
        southwest: gmaps.LatLng(minLat, minLng),
        northeast: gmaps.LatLng(maxLat, maxLng),
      );

      _mapController!.animateCamera(
        gmaps.CameraUpdate.newLatLngBounds(bounds, 100.0),
      );
    }
  }

  void _showArrivalDialog(BuildContext context, int stopIndex, List<Stop> stops) {
    if (stopIndex < stops.length) {
      final stop = stops[stopIndex];
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('🎯 Arrived at Stop'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Stop: ${stop.name.isNotEmpty ? stop.name : 'Stop ${stopIndex + 1}'}'),
              const SizedBox(height: 8),
              Text('Students: ${stop.studentsCount}'),
              const SizedBox(height: 16),
              const Text('Complete this stop to continue to the next segment.'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  void _showTripCompletedDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('🏁 Trip Completed'),
        content: const Text('All stops have been completed successfully!'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.router.pop(); // Return to previous screen
            },
            child: const Text('Finish'),
          ),
        ],
      ),
    );
  }
}