import 'dart:math' as math;

import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared/shared.dart';
import 'tracking_bloc.dart';
import 'tracking_progress_indicator.dart';
import 'package:shimmer/shimmer.dart';

@RoutePage()
class TrackingMapPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  final int rideId;

  // Default camera position until we get current location
  final CameraPosition defaultCameraPosition = const CameraPosition(
    target: LatLng(28.7041, 77.1025), // Default location
    zoom: 14.4746,
  );

  const TrackingMapPage({
    super.key,
    required this.rideId,
  });

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<TrackingBloc>()..add(TrackingEvent.initial(rideId)),
      child: this,
    );
  }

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
      buildWhen: (previous, current) => previous != current,
      builder: (context, state) {
        final isFullScreen = state.directionMode;

        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: isFullScreen
              ? SystemUiOverlayStyle.light.copyWith(
                  statusBarColor: Colors.transparent,
                )
              : SystemUiOverlayStyle.dark,
          child: Scaffold(
            extendBodyBehindAppBar: true,
            appBar: isFullScreen
                ? PreferredSize(
                    preferredSize: const Size.fromHeight(kToolbarHeight),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Align(
                          alignment: Alignment.topRight,
                          child: _buildConnectionIndicator(state.socketStatus),
                        ),
                      ),
                    ),
                  )
                : AppBar(
                    backgroundColor: Colors.white,
                    elevation: 0,
                    title: const Text('Live Tracking'),
                    actions: [
                      _buildConnectionIndicator(state.socketStatus),
                      const SizedBox(width: 8),
                    ],
                  ),
            body: SafeArea(
              bottom: true,
              top: false,
              maintainBottomViewPadding: true,
              child: Stack(
                children: [
                  // Skeleton loading view or map
                  state.currentLocation == null
                      ? _buildSkeletonLoadingView()
                      : GoogleMap(
                          mapType: MapType.normal,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          initialCameraPosition: _getCameraPosition(state),
                          markers: state.markers,
                          polylines: state.polylines,
                          onMapCreated: (GoogleMapController controller) {
                            context.read<TrackingBloc>().add(
                                TrackingEvent.mapControllerCreated(
                                    controller, rideId));
                          },
                        ),

                  // Progress indicator for trip completion
                  if (state.progress > 0 && !isFullScreen)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 8,
                      left: 16,
                      right: 16,
                      child: TrackingProgressIndicator(
                        progress: state.progress,
                      ),
                    ),

                  // Navigation panel with turn-by-turn directions
                  if (state.directionMode && state.currentLocation != null)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 24,
                      left: 16,
                      right: 16,
                      child: _buildNavigationPanel(context, state),
                    ),

                  // Next stop card for map view mode
                  if (!state.directionMode &&
                      state.currentLocation != null &&
                      state.nextStop != null)
                    Positioned(
                      top: MediaQuery.of(context).padding.top + 80,
                      left: 16,
                      right: 16,
                      child: _buildNextStopCard(context, state),
                    ),

                  // Speed & ETA display in navigation mode
                  if (state.directionMode && state.currentLocation != null)
                    Positioned(
                      bottom: 60,
                      right: 24,
                      child: _buildSpeedAndETACard(state),
                    ),

                  // Notification bar at the bottom of navigation mode
                  if (state.directionMode && state.nextStop != null)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: Container(
                        color: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: Colors.black,
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                state.nextStop?.name ?? 'Next Stop',
                                style: TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              state.estimatedArrivalTime ?? 'Calculating...',
                              style: TextStyle(
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            // Floating action buttons
            floatingActionButton: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Stops list button
                if (state.allStops != null && state.allStops!.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FloatingActionButton.small(
                      heroTag: 'stops',
                      onPressed: () => _showStopsDetails(context, state),
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      child: const Icon(Icons.list),
                    ),
                  ),
                // Recenter button
                FloatingActionButton.small(
                  heroTag: 'recenter',
                  onPressed: () => _recenterMap(context, state),
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  child: const Icon(Icons.my_location),
                ),
              ],
            ),
            floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
            bottomNavigationBar: state.rideDetail != null && !isFullScreen
                ? SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.rideDetail?.route?.name ??
                                      'Trip Details',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  state.rideDetail?.tripType.toTitleCase ?? '',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              context.read<TrackingBloc>().add(
                                  const TrackingEvent.toggleDirectionMode());
                              context.read<TrackingBloc>().add(
                                  TrackingEvent.startTracking(
                                      rideId, state.rideDetail?.status ?? ''));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24),
                              ),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 24, vertical: 12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.navigation, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                    state.rideDetail?.status == 'started'
                                        ? 'Resume Trip'
                                        : 'Start Trip',
                                    style: TextStyle(fontSize: 14)),
                              ],
                            ),
                          )
                        ],
                      ),
                    ),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildNavigationPanel(BuildContext context, TrackingState state) {
    return Card(
      elevation: 8,
      color: Colors.green,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getTurnIcon(state.nextTurnInstruction ?? 'Continue'),
                size: 36,
                color: Colors.green,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.nextTurnInstruction ?? 'Continue straight',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    state.distanceToDestination ?? '',
                    style: TextStyle(color: Colors.white),
                  ),
                  if (state.estimatedTimeOfArrival != null)
                    Text(
                      'ETA: ${state.estimatedTimeOfArrival}',
                      style: TextStyle(fontSize: 12, color: Colors.white),
                    ),
                ],
              ),
            ),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: Colors.red,
                side: BorderSide(color: Colors.red, width: 1.5),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: () async {
                context.read<TrackingBloc>().add(
                      const TrackingEvent.toggleDirectionMode(),
                    );
                final confirm = await _showStopTripDialog(context);
                context
                    .read<TrackingBloc>()
                    .add(TrackingEvent.stopTracking(rideId, confirm ?? false));
              },
              child: Text("Stop Trip",
                  style: TextStyle().buttonLabelStyle(context)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNextStopCard(BuildContext context, TrackingState state) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            Icon(
              Icons.location_on,
              color: Colors.blue.shade700,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    state.nextStop?.name ?? 'Next Stop',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    state.distanceToDestination ?? '',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed: () {
                context
                    .read<TrackingBloc>()
                    .add(const TrackingEvent.toggleDirectionMode());
                context.read<TrackingBloc>().add(TrackingEvent.startTracking(
                    rideId, state.rideDetail?.status ?? ''));
              },
              child: const Text('NAVIGATE'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeedAndETACard(TrackingState state) {
    return Card(
      color: Colors.white.withOpacity(0.9),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${_formatSpeed(state.currentLocation?.speed ?? "0")} km/h',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (state.estimatedTimeOfArrival != null)
              Text(
                state.estimatedTimeOfArrival!,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade800,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSkeletonLoadingView() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Column(
        children: [
          Expanded(
            child: Container(
              color: Colors.white,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Container(
                  height: 20,
                  width: double.infinity,
                  color: Colors.white,
                ),
                const SizedBox(height: 8),
                Container(
                  height: 16,
                  width: double.infinity,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),
                Container(
                  height: 48,
                  width: 120,
                  color: Colors.white,
                ),
              ],
            ),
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

    // Make the Container more compact to avoid overflow
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 2),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showStopTripDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Trip'),
        content:
            const Text('Are you sure you want to stop tracking this trip?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('STOP'),
          ),
        ],
      ),
    );
  }

  void _showStopsDetails(BuildContext context, TrackingState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: 8, bottom: 16),
                height: 4,
                width: 40,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Route Timeline',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: state.allStops?.length ?? 0,
                itemBuilder: (context, index) {
                  // Reverse the order by using reversed index
                  final reversedIndex = (state.allStops!.length - 1) - index;
                  final stop = state.allStops![reversedIndex];
                  final isNextStop = state.nextStop?.id == stop.id;
                  final isLastStop = index == (state.allStops?.length ?? 0) - 1;
                  final isPassed = _isStopPassed(state, stop);
                  final isNearby = _isStopNearby(state, stop);

                  return IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Timeline indicator
                        Column(
                          children: [
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isPassed
                                    ? Colors.green
                                    : isNextStop
                                        ? Colors.blue
                                        : isNearby
                                            ? Colors.orange
                                            : Colors.grey[300],
                                border: Border.all(
                                  color: isPassed
                                      ? Colors.green
                                      : isNextStop
                                          ? Colors.blue
                                          : isNearby
                                              ? Colors.orange
                                              : Colors.grey[400]!,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                isPassed
                                    ? Icons.check
                                    : isNextStop
                                        ? Icons.location_on
                                        : isNearby
                                            ? Icons.near_me
                                            : Icons.circle,
                                size: 12,
                                color: isPassed || isNextStop || isNearby
                                    ? Colors.white
                                    : Colors.grey[500],
                              ),
                            ),
                            if (!isLastStop)
                              Container(
                                width: 2,
                                height: 60,
                                color:
                                    isPassed ? Colors.green : Colors.grey[300],
                              ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        // Stop details
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        stop.name ??
                                            'Stop ${reversedIndex + 1}',
                                        style: TextStyle(
                                          fontWeight: isNextStop || isNearby
                                              ? FontWeight.bold
                                              : FontWeight.w500,
                                          fontSize: 16,
                                          color: isPassed
                                              ? Colors.grey[600]
                                              : Colors.black,
                                        ),
                                      ),
                                    ),
                                    if (isNextStop)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.blue[50],
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Next',
                                          style: TextStyle(
                                            color: Colors.blue[700],
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    if (isNearby && !isNextStop)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.orange[50],
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Nearby',
                                          style: TextStyle(
                                            color: Colors.orange[700],
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    if (isPassed)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.green[50],
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          'Passed',
                                          style: TextStyle(
                                            color: Colors.green[700],
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                                if (stop.address != null &&
                                    stop.address!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      stop.address!,
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                if (isNextStop &&
                                    state.estimatedArrivalTime != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      'ETA: ${state.estimatedArrivalTime}',
                                      style: TextStyle(
                                        color: Colors.blue[700],
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                if (isNearby && !isNextStop)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      _calculateDistance(state, stop),
                                      style: TextStyle(
                                        color: Colors.orange[700],
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _isStopPassed(TrackingState state, dynamic stop) {
    // Add your logic to determine if a stop has been passed
    // This could be based on stop status, sequence, or other criteria
    return false; // Placeholder implementation
  }

  bool _isStopNearby(TrackingState state, dynamic stop) {
    if (state.currentLocation == null ||
        stop.latitude == null ||
        stop.longitude == null) {
      return false;
    }

    try {
      final currentLat = double.parse(state.currentLocation!.latitude);
      final currentLng = double.parse(state.currentLocation!.longitude);
      final stopLat = double.parse(stop.latitude.toString());
      final stopLng = double.parse(stop.longitude.toString());

      // Calculate approximate distance (simple formula)
      final distance = _calculateDistanceBetweenPoints(
          currentLat, currentLng, stopLat, stopLng);
      return distance <= 500; // Within 500 meters
    } catch (e) {
      return false;
    }
  }

  String _calculateDistance(TrackingState state, dynamic stop) {
    if (state.currentLocation == null ||
        stop.latitude == null ||
        stop.longitude == null) {
      return '';
    }

    try {
      final currentLat = double.parse(state.currentLocation!.latitude);
      final currentLng = double.parse(state.currentLocation!.longitude);
      final stopLat = double.parse(stop.latitude.toString());
      final stopLng = double.parse(stop.longitude.toString());

      final distance = _calculateDistanceBetweenPoints(
          currentLat, currentLng, stopLat, stopLng);
      if (distance < 1000) {
        return '${distance.toStringAsFixed(0)} m away';
      } else {
        return '${(distance / 1000).toStringAsFixed(1)} km away';
      }
    } catch (e) {
      return '';
    }
  }

  double _calculateDistanceBetweenPoints(
      double lat1, double lng1, double lat2, double lng2) {
    const double earthRadius = 6371000; // Earth's radius in meters
    final double dLat = (lat2 - lat1) * (math.pi / 180);
    final double dLng = (lng2 - lng1) * (math.pi / 180);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * (math.pi / 180)) *
            math.cos(lat2 * (math.pi / 180)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  // void _showStopsDetails(BuildContext context, TrackingState state) {
  //   showModalBottomSheet(
  //     context: context,
  //     isScrollControlled: true,
  //     backgroundColor: Colors.transparent,
  //     builder: (context) => Container(
  //       height: MediaQuery.of(context).size.height * 0.6,
  //       decoration: const BoxDecoration(
  //         color: Colors.white,
  //         borderRadius: BorderRadius.only(
  //           topLeft: Radius.circular(16),
  //           topRight: Radius.circular(16),
  //         ),
  //       ),
  //       child: Column(
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: [
  //           Center(
  //             child: Container(
  //               margin: const EdgeInsets.only(top: 8, bottom: 16),
  //               height: 4,
  //               width: 40,
  //               decoration: BoxDecoration(
  //                 color: Colors.grey[300],
  //                 borderRadius: BorderRadius.circular(4),
  //               ),
  //             ),
  //           ),
  //           const Padding(
  //             padding: EdgeInsets.symmetric(horizontal: 16),
  //             child: Text(
  //               'Stops on this route',
  //               style: TextStyle(
  //                 fontSize: 20,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           const SizedBox(height: 16),
  //           Expanded(
  //             child: ListView.builder(
  //               itemCount: state.allStops?.length ?? 0,
  //               itemBuilder: (context, index) {
  //                 final stop = state.allStops![index];
  //                 final isNextStop = state.nextStop?.id == stop.id;
  //
  //                 return ListTile(
  //                   leading: CircleAvatar(
  //                     backgroundColor:
  //                         isNextStop ? Colors.blue[100] : Colors.grey[200],
  //                     child: Icon(
  //                       Icons.location_on,
  //                       color: isNextStop ? Colors.blue[700] : Colors.grey[700],
  //                     ),
  //                   ),
  //                   title: Text(
  //                     stop.name ?? 'Stop ${index + 1}',
  //                     style: TextStyle(
  //                       fontWeight:
  //                           isNextStop ? FontWeight.bold : FontWeight.normal,
  //                     ),
  //                   ),
  //                   subtitle: Text(stop.address ?? ''),
  //                   trailing: isNextStop
  //                       ? Chip(
  //                           label: Text('Next'),
  //                           backgroundColor: Colors.blue[50],
  //                           labelStyle: TextStyle(color: Colors.blue[700]),
  //                         )
  //                       : null,
  //                 );
  //               },
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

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
          zoom: 16,
          tilt: state.directionMode ? 45.0 : 0.0,
          bearing: state.directionMode ? heading : 0,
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
        zoom: 15,
        tilt: state.directionMode ? 45.0 : 0.0,
        bearing: state.directionMode ? heading : 0,
      );
    }

    return defaultCameraPosition;
  }

  String _formatSpeed(String speedStr) {
    double? speed = double.tryParse(speedStr);
    if (speed == null) return '0';
    return speed.toStringAsFixed(0);
  }

  String _formatTimeAgo(String? timestamp) {
    if (timestamp == null) return '';

    try {
      final dateTime = DateTime.parse(timestamp);
      final now = DateTime.now();
      final difference = now.difference(dateTime);

      if (difference.inMinutes < 1) {
        return 'just now';
      } else if (difference.inMinutes < 60) {
        return '${difference.inMinutes}m ago';
      } else {
        return '${difference.inHours}h ${difference.inMinutes % 60}m ago';
      }
    } catch (e) {
      return '';
    }
  }

  IconData _getTurnIcon(String instruction) {
    if (instruction.contains('left')) {
      return Icons.turn_left;
    } else if (instruction.contains('right')) {
      return Icons.turn_right;
    } else if (instruction.contains('straight')) {
      return Icons.arrow_upward;
    } else if (instruction.contains('Approaching')) {
      return Icons.location_on;
    } else if (instruction.contains('Prepare')) {
      return Icons.directions_car;
    } else if (instruction.contains('Stop')) {
      return Icons.stop_circle;
    } else {
      return Icons.navigation;
    }
  }
}
