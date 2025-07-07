import 'dart:async';
import 'dart:math';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:driver/src/modules/live_tracking/student_widget/student_management_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared/shared.dart';
import 'navigation_panel/navigation_panel.dart';
import 'tracking_bloc.dart';

@RoutePage()
class TrackingMapPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  final int tripId;
  final String tripStatus;

  const TrackingMapPage({
    super.key,
    required this.tripId,
    required this.tripStatus,
  });

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          getIt<TrackingBloc>()..add(TrackingEvent.initial(tripId)),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TrackingBloc, TrackingState>(
      listener: (context, state) {
        // Show student management bottom sheet when arriving at stop
        if (state.isAtStop && state.currentStop != null) {
          _showStudentManagementSheet(context, state);
        }
      },
      builder: (context, state) {
        return Scaffold(
          body: Stack(
            children: [
              // Your existing Google Map
              _buildGoogleMap(context, state),

              // Navigation panel
              // if (state.directionMode && state.showNavigationPanel)
              Positioned(
                top: MediaQuery.of(context).padding.top + 16,
                left: 0,
                right: 0,
                child: NavigationPanel(
                  currentInstruction: state.nextTurnInstruction,
                  distanceToDestination: state.distanceToDestination,
                  estimatedTimeOfArrival: state.estimatedTimeOfArrival,
                  nextStop: state.nextStop,
                  distanceToNextTurn: state.distanceToNextTurn,
                ),
              ),

              // Your existing controls
              _buildTrackingControls(context, state),
            ],
          ),
        );
      },
    );
  }

  void _showStudentManagementSheet(BuildContext context, TrackingState state) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StudentManagementBottomSheet(
        students: state.studentsAtCurrentStop,
        currentStop: state.currentStop ?? state.nextStop!,
        onTogglePickup: (student) {
          context.read<TrackingBloc>().add(
                TrackingEvent.toggleStudentPickup(student),
              );
        },
        onCompleteStop: () {
          Navigator.of(context).pop();
          context.read<TrackingBloc>().add(
                TrackingEvent.completeStop(state.currentStop!),
              );
        },
      ),
    );
  }

  Widget _buildGoogleMap(BuildContext context, TrackingState state) {
    return GoogleMap(
      onMapCreated: (GoogleMapController controller) {
        context.read<TrackingBloc>().add(
              TrackingEvent.mapControllerCreated(controller, tripId),
            );
      },
      initialCameraPosition: CameraPosition(
        target: state.currentLocation != null
            ? LatLng(
                state.currentLocation!.latitude,
                state.currentLocation!.longitude,
              )
            : const LatLng(0, 0),
        zoom: 14.0,
      ),
      markers: state.markers,
      polylines: state.polylines,
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      compassEnabled: true,
      mapToolbarEnabled: false,
      zoomControlsEnabled: false,
      onTap: (LatLng position) {
        // Handle map tap if needed
      },
    );
  }

  Widget _buildTrackingControls(BuildContext context, TrackingState state) {
    return Positioned(
      bottom: 16,
      left: 16,
      right: 16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Navigation info card
          if (state.nextStop != null) _buildNavigationCard(state),
          const SizedBox(height: 12),

          // Control buttons row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Direction mode toggle
              FloatingActionButton(
                heroTag: "direction_mode",
                onPressed: () {
                  context.read<TrackingBloc>().add(
                        const TrackingEvent.toggleDirectionMode(),
                      );
                },
                backgroundColor:
                    state.directionMode ? Colors.blue : Colors.grey,
                child: Icon(
                  state.directionMode
                      ? Icons.navigation
                      : Icons.navigation_outlined,
                  color: Colors.white,
                ),
              ),

              // Start/Stop tracking
              FloatingActionButton.extended(
                heroTag: "tracking_control",
                onPressed: () {
                  if (state.socketStatus == WebSocketStatus.connected) {
                    context.read<TrackingBloc>().add(
                          TrackingEvent.stopTracking(tripId, true),
                        );
                  } else {
                    context.read<TrackingBloc>().add(
                          TrackingEvent.startTracking(
                              tripId, state.rideDetail?.status ?? ""),
                        );
                  }
                },
                backgroundColor: state.socketStatus == WebSocketStatus.connected
                    ? Colors.red
                    : Colors.green,
                icon: Icon(
                  state.socketStatus == WebSocketStatus.connected
                      ? Icons.stop
                      : Icons.play_arrow,
                  color: Colors.white,
                ),
                label: Text(
                  state.socketStatus == WebSocketStatus.connected
                      ? 'Stop'
                      : 'Start',
                  style: const TextStyle(color: Colors.white),
                ),
              ),

              // Stop details toggle (if at stop)
              // if (state.isAtStop)
              FloatingActionButton(
                heroTag: "stop_details",
                onPressed: () {
                  // context.read<TrackingBloc>().add(
                  //   const TrackingEvent.toggleStopDetails(),
                  // );
                  _showStudentManagementSheet(context, state);
                },
                backgroundColor: Colors.orange,
                child: const Icon(Icons.people, color: Colors.white),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationCard(TrackingState state) {
    return Card(
      elevation: 8,
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Next stop info
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.red),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    state.nextStop?.name ?? 'Unknown Stop',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            if (state.nextStop?.address != null) ...[
              const SizedBox(height: 4),
              Text(
                state.nextStop!.address!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],

            const SizedBox(height: 12),

            // Distance and ETA row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (state.distanceToDestination != null)
                  Row(
                    children: [
                      const Icon(Icons.straighten,
                          size: 16, color: Colors.blue),
                      const SizedBox(width: 4),
                      Text(
                        state.distanceToDestination!,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                if (state.estimatedTimeOfArrival != null)
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 16, color: Colors.green),
                      const SizedBox(width: 4),
                      Text(
                        state.estimatedTimeOfArrival!,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
                if (state.estimatedArrivalTime != null)
                  Row(
                    children: [
                      const Icon(Icons.schedule,
                          size: 16, color: Colors.orange),
                      const SizedBox(width: 4),
                      Text(
                        state.estimatedArrivalTime!,
                        style: const TextStyle(fontSize: 14),
                      ),
                    ],
                  ),
              ],
            ),

            // Turn instruction
            if (state.nextTurnInstruction != null) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  state.nextTurnInstruction!,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

//
//
// @RoutePage()
// class TrackingMapPage extends StatefulWidget
//     with LogMixin
//     implements AutoRouteWrapper {
//   final int tripId;
//   final String tripStatus;
//
//   const TrackingMapPage({
//     super.key,
//     required this.tripId,
//     required this.tripStatus,
//   });
//
//   @override
//   State<TrackingMapPage> createState() => _TrackingMapPageState();
//
//   @override
//   Widget wrappedRoute(BuildContext context) {
//     return BlocProvider(
//       create: (context) =>
//           getIt<TrackingBloc>()..add(TrackingEvent.initial(tripId)),
//       child: this,
//     );
//   }
// }
//
// class _TrackingMapPageState extends State<TrackingMapPage>
//     with TickerProviderStateMixin {
//   GoogleMapController? _mapController;
//   late AnimationController _pulseController;
//   late AnimationController _slideController;
//   Timer? _instructionTimer;
//
//   @override
//   void initState() {
//     super.initState();
//     _pulseController = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     )..repeat();
//
//     _slideController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//
//     // Initialize tracking
//     context.read<TrackingBloc>().add(TrackingEvent.initial(widget.tripId));
//   }
//
//   @override
//   void dispose() {
//     _pulseController.dispose();
//     _slideController.dispose();
//     _instructionTimer?.cancel();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: BlocConsumer<TrackingBloc, TrackingState>(
//         listener: (context, state) {
//           if (state.error != null) {
//             ScaffoldMessenger.of(context).showSnackBar(
//               SnackBar(content: Text(state.error!)),
//             );
//           }
//
//           if (state.isAtStop && !state.showStopDetails) {
//             _showStopArrivalDialog(context, state);
//           }
//         },
//         builder: (context, state) {
//           return Stack(
//             children: [
//               _buildMap(context, state),
//               _buildTopPanel(context, state),
//               if (state.showNavigationPanel)
//                 _buildNavigationPanel(context, state),
//               if (state.showStopDetails) _buildStopDetailsPanel(context, state),
//               _buildBottomControls(context, state),
//               if (state.isLoading) _buildLoadingOverlay(),
//             ],
//           );
//         },
//       ),
//     );
//   }
//
//   Widget _buildMap(BuildContext context, TrackingState state) {
//     return GoogleMap(
//       onMapCreated: (GoogleMapController controller) {
//         _mapController = controller;
//         context.read<TrackingBloc>().add(
//               TrackingEvent.mapControllerCreated(controller, widget.tripId),
//             );
//       },
//       initialCameraPosition: const CameraPosition(
//         target: LatLng(0, 0),
//         zoom: 15,
//       ),
//       markers: state.markers,
//       polylines: state.polylines,
//       myLocationEnabled: false,
//       compassEnabled: true,
//       mapToolbarEnabled: false,
//       zoomControlsEnabled: false,
//       onCameraMove: (CameraPosition position) {
//         _updateNavigationInstructions(context, state, position);
//       },
//     );
//   }
//
//   Widget _buildTopPanel(BuildContext context, TrackingState state) {
//     return Positioned(
//       top: MediaQuery.of(context).padding.top + 10,
//       left: 10,
//       right: 10,
//       child: Card(
//         elevation: 8,
//         child: Container(
//           padding: const EdgeInsets.all(16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Icon(
//                     Icons.directions_bus,
//                     color: _getStatusColor(state.socketStatus),
//                   ),
//                   const SizedBox(width: 8),
//                   Expanded(
//                     child: Text(
//                       'Trip #${widget.tripId}',
//                       style: Theme.of(context).textTheme.titleMedium,
//                     ),
//                   ),
//                   _buildConnectionStatus(state.socketStatus),
//                 ],
//               ),
//               if (state.nextStop != null) ...[
//                 const SizedBox(height: 12),
//                 _buildNextStopInfo(context, state),
//               ],
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildNextStopInfo(BuildContext context, TrackingState state) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: Colors.blue.shade50,
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               AnimatedBuilder(
//                 animation: _pulseController,
//                 builder: (context, child) {
//                   return Transform.scale(
//                     scale: 1.0 + (_pulseController.value * 0.1),
//                     child: Icon(
//                       Icons.location_on,
//                       color: Colors.red,
//                       size: 20,
//                     ),
//                   );
//                 },
//               ),
//               const SizedBox(width: 8),
//               Expanded(
//                 child: Text(
//                   'Next Stop: ${state.nextStop!.name ?? 'Stop ${state.nextStop!.id}'}',
//                   style: Theme.of(context).textTheme.titleSmall?.copyWith(
//                         fontWeight: FontWeight.bold,
//                       ),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               if (state.distanceToDestination != null) ...[
//                 Icon(Icons.straighten, size: 16, color: Colors.grey[600]),
//                 const SizedBox(width: 4),
//                 Text(
//                   state.distanceToDestination!,
//                   style: Theme.of(context).textTheme.bodySmall,
//                 ),
//                 const SizedBox(width: 16),
//               ],
//               if (state.estimatedTimeOfArrival != null) ...[
//                 Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
//                 const SizedBox(width: 4),
//                 Text(
//                   state.estimatedTimeOfArrival!,
//                   style: Theme.of(context).textTheme.bodySmall,
//                 ),
//               ],
//             ],
//           ),
//           if (state.studentsAtCurrentStop.isNotEmpty) ...[
//             const SizedBox(height: 8),
//             Text(
//               '${state.studentsAtCurrentStop.length} students at this stop',
//               style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                     color: Colors.orange[700],
//                     fontWeight: FontWeight.w500,
//                   ),
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNavigationPanel(BuildContext context, TrackingState state) {
//     return Positioned(
//       top: MediaQuery.of(context).padding.top + 160,
//       left: 10,
//       right: 10,
//       child: SlideTransition(
//         position: Tween<Offset>(
//           begin: const Offset(0, -1),
//           end: Offset.zero,
//         ).animate(CurvedAnimation(
//           parent: _slideController,
//           curve: Curves.easeInOut,
//         )),
//         child: Card(
//           elevation: 8,
//           color: Colors.indigo[900],
//           child: Container(
//             padding: const EdgeInsets.all(16),
//             child: Column(
//               children: [
//                 if (state.currentInstruction != null) ...[
//                   Row(
//                     children: [
//                       _buildTurnIcon(state.currentInstruction!),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               state.currentInstruction!,
//                               style: const TextStyle(
//                                 color: Colors.white,
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                             if (state.nextRoadName != null)
//                               Text(
//                                 'onto ${state.nextRoadName}',
//                                 style: const TextStyle(
//                                   color: Colors.white70,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                           ],
//                         ),
//                       ),
//                       if (state.distanceToNextTurn != null)
//                         Text(
//                           '${state.distanceToNextTurn!.toInt()} m',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 18,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                     ],
//                   ),
//                 ],
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTurnIcon(String instruction) {
//     IconData icon = Icons.straight;
//     Color color = Colors.white;
//
//     if (instruction.toLowerCase().contains('left')) {
//       icon = Icons.turn_left;
//       color = Colors.yellow;
//     } else if (instruction.toLowerCase().contains('right')) {
//       icon = Icons.turn_right;
//       color = Colors.yellow;
//     } else if (instruction.toLowerCase().contains('straight')) {
//       icon = Icons.straight;
//       color = Colors.green;
//     } else if (instruction.toLowerCase().contains('u-turn')) {
//       icon = Icons.u_turn_left;
//       color = Colors.red;
//     }
//
//     return Icon(icon, color: color, size: 32);
//   }
//
//   Widget _buildStopDetailsPanel(BuildContext context, TrackingState state) {
//     return Positioned(
//       bottom: 0,
//       left: 0,
//       right: 0,
//       child: Container(
//         height: MediaQuery.of(context).size.height * 0.6,
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black26,
//               blurRadius: 10,
//               offset: Offset(0, -5),
//             ),
//           ],
//         ),
//         child: Column(
//           children: [
//             Container(
//               width: 50,
//               height: 5,
//               margin: const EdgeInsets.symmetric(vertical: 10),
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               child: Row(
//                 children: [
//                   Expanded(
//                     child: Text(
//                       state.currentStop?.name ?? 'Current Stop',
//                       style: Theme.of(context).textTheme.headlineSmall,
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () {
//                       context.read<TrackingBloc>().add(
//                             const TrackingEvent.toggleStopDetails(),
//                           );
//                     },
//                     icon: const Icon(Icons.close),
//                   ),
//                 ],
//               ),
//             ),
//             Expanded(
//               child: _buildStudentsList(context, state),
//             ),
//             _buildStopActions(context, state),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStudentsList(BuildContext context, TrackingState state) {
//     if (state.studentsAtCurrentStop.isEmpty) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.people_outline, size: 64, color: Colors.grey),
//             SizedBox(height: 16),
//             Text(
//               'No students at this stop',
//               style: TextStyle(fontSize: 18, color: Colors.grey),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return ListView.builder(
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       itemCount: state.studentsAtCurrentStop.length,
//       itemBuilder: (context, index) {
//         final student = state.studentsAtCurrentStop[index];
//         return _buildStudentCard(context, student.student, state);
//       },
//     );
//   }
//
//   Widget _buildStudentCard(
//       BuildContext context, StudentInfo? student, TrackingState state) {
//     final isPickedUp = student?.isPickedUp ?? false;
//
//     return Card(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       elevation: 2,
//       child: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 CircleAvatar(
//                   radius: 25,
//                   backgroundColor: isPickedUp ? Colors.green : Colors.orange,
//                   backgroundImage: student?.profileImage != null
//                       ? NetworkImage(student?.profileImage ?? "")
//                       : null,
//                   child: student?.profileImage == null
//                       ? Text(
//                           ((student?.firstName ?? "").isNotEmpty
//                                   ? student?.firstName[0].toUpperCase()
//                                   : 'S') ??
//                               "",
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         )
//                       : null,
//                 ),
//                 const SizedBox(width: 16),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         ((student?.fullName ?? "").isEmpty
//                                 ? '${student?.firstName} ${student?.lastName}'
//                                 : student?.fullName) ??
//                             "",
//                         style:
//                             Theme.of(context).textTheme.titleMedium?.copyWith(
//                                   fontWeight: FontWeight.bold,
//                                 ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         'Grade: ${student?.grade} • Roll: ${student?.rollNumber}',
//                         style: Theme.of(context).textTheme.bodySmall?.copyWith(
//                               color: Colors.grey[600],
//                             ),
//                       ),
//                       if (student?.firstParent != null) ...[
//                         const SizedBox(height: 4),
//                         Text(
//                           'Parent: ${student?.firstParent?.fullName ?? ""}',
//                           style:
//                               Theme.of(context).textTheme.bodySmall?.copyWith(
//                                     color: Colors.grey[600],
//                                   ),
//                         ),
//                       ],
//                     ],
//                   ),
//                 ),
//                 Column(
//                   children: [
//                     Switch(
//                       value: isPickedUp,
//                       onChanged: (value) {
//                         if (student != null) {
//                           // Toggle pickup status
//                           context.read<TrackingBloc>().add(
//                                 TrackingEvent.toggleStudentPickup(student),
//                               );
//                         }
//                       },
//                       activeColor: Colors.green,
//                     ),
//                     Text(
//                       isPickedUp ? 'Picked Up' : 'Waiting',
//                       style: TextStyle(
//                         fontSize: 12,
//                         color: isPickedUp ? Colors.green : Colors.orange,
//                         fontWeight: FontWeight.w500,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//             if (student?.address != null) ...[
//               const SizedBox(height: 12),
//               Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.grey[100],
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Row(
//                   children: [
//                     const Icon(Icons.home, size: 16, color: Colors.grey),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: Text(
//                         ((student?.address!.fullAddress ?? "").isEmpty
//                                 ? '${student?.address!.addressLine1} ${student?.address!.city}'
//                                 : student?.address!.fullAddress) ??
//                             "",
//                         style: Theme.of(context).textTheme.bodySmall,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildStopActions(BuildContext context, TrackingState state) {
//     final allPickedUp = state.studentsAtCurrentStop.every(
//       (student) => student.isPickedUp ?? false,
//     );
//
//     return Container(
//       padding: const EdgeInsets.all(20),
//       child: Row(
//         children: [
//           Expanded(
//             child: ElevatedButton.icon(
//               onPressed: allPickedUp || state.studentsAtCurrentStop.isEmpty
//                   ? () {
//                       if (state.currentStop != null) {
//                         context.read<TrackingBloc>().add(
//                               TrackingEvent.completeStop(state.currentStop!),
//                             );
//                       }
//                     }
//                   : null,
//               icon: const Icon(Icons.check_circle),
//               label: const Text('Complete Stop'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.green,
//                 foregroundColor: Colors.white,
//                 padding: const EdgeInsets.symmetric(vertical: 16),
//               ),
//             ),
//           ),
//           const SizedBox(width: 16),
//           ElevatedButton.icon(
//             onPressed: () {
//               context.read<TrackingBloc>().add(
//                     const TrackingEvent.toggleStopDetails(),
//                   );
//             },
//             icon: const Icon(Icons.map),
//             label: const Text('Back to Map'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.grey[600],
//               foregroundColor: Colors.white,
//               padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildBottomControls(BuildContext context, TrackingState state) {
//     return Positioned(
//       bottom: 20,
//       right: 20,
//       child: Column(
//         children: [
//           FloatingActionButton(
//             heroTag: "navigation",
//             onPressed: () {
//               context.read<TrackingBloc>().add(
//                     const TrackingEvent.toggleNavigationPanel(),
//                   );
//               if (state.showNavigationPanel) {
//                 _slideController.reverse();
//               } else {
//                 _slideController.forward();
//               }
//             },
//             backgroundColor: Colors.indigo,
//             child: Icon(
//               state.showNavigationPanel
//                   ? Icons.navigation_outlined
//                   : Icons.navigation,
//               color: Colors.white,
//             ),
//           ),
//           const SizedBox(height: 12),
//           FloatingActionButton(
//             heroTag: "direction",
//             onPressed: () {
//               context.read<TrackingBloc>().add(
//                     const TrackingEvent.toggleDirectionMode(),
//                   );
//             },
//             backgroundColor: state.directionMode ? Colors.green : Colors.grey,
//             child: Icon(
//               Icons.my_location,
//               color: Colors.white,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildConnectionStatus(WebSocketStatus status) {
//     Color color;
//     IconData icon;
//     String label;
//
//     switch (status) {
//       case WebSocketStatus.connected:
//         color = Colors.green;
//         icon = Icons.wifi;
//         label = 'Connected';
//         break;
//       case WebSocketStatus.connecting:
//         color = Colors.orange;
//         icon = Icons.wifi_tethering;
//         label = 'Connecting';
//         break;
//       case WebSocketStatus.disconnected:
//         color = Colors.red;
//         icon = Icons.wifi_off;
//         label = 'Disconnected';
//         break;
//     }
//
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Icon(icon, color: color, size: 16),
//         const SizedBox(width: 4),
//         Text(
//           label,
//           style: TextStyle(color: color, fontSize: 12),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildLoadingOverlay() {
//     return Container(
//       color: Colors.black54,
//       child: const Center(
//         child: CircularProgressIndicator(),
//       ),
//     );
//   }
//
//   Color _getStatusColor(WebSocketStatus status) {
//     switch (status) {
//       case WebSocketStatus.connected:
//         return Colors.green;
//       case WebSocketStatus.connecting:
//         return Colors.orange;
//       case WebSocketStatus.disconnected:
//         return Colors.red;
//     }
//   }
//
//   void _showStopArrivalDialog(BuildContext context, TrackingState state) {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: Row(
//             children: [
//               Icon(Icons.location_on, color: Colors.red),
//               const SizedBox(width: 8),
//               const Text('Arrived at Stop'),
//             ],
//           ),
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 'You have arrived at ${state.currentStop?.name ?? 'the stop'}',
//                 style: Theme.of(context).textTheme.bodyLarge,
//               ),
//               const SizedBox(height: 12),
//               if (state.studentsAtCurrentStop.isNotEmpty)
//                 Text(
//                   '${state.studentsAtCurrentStop.length} students are waiting at this stop.',
//                   style: Theme.of(context).textTheme.bodyMedium?.copyWith(
//                         color: Colors.orange[700],
//                       ),
//                 ),
//             ],
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//               },
//               child: const Text('Stay on Map'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.of(context).pop();
//                 context.read<TrackingBloc>().add(
//                       const TrackingEvent.toggleStopDetails(),
//                     );
//               },
//               child: const Text('Manage Students'),
//             ),
//           ],
//         );
//       },
//     );
//   }
//
//   void _updateNavigationInstructions(
//       BuildContext context, TrackingState state, CameraPosition position) {
//     if (!state.directionMode || state.nextStop == null) return;
//
//     // Calculate distance to next stop
//     final currentLocation =
//         LatLng(position.target.latitude, position.target.longitude);
//     final nextStopLocation = LatLng(
//       double.parse(state.nextStop!.latitude),
//       double.parse(state.nextStop!.longitude),
//     );
//
//     final distance = _calculateDistance(currentLocation, nextStopLocation);
//     final bearing = _calculateBearing(currentLocation, nextStopLocation);
//
//     String instruction = _getInstructionFromBearing(bearing, distance, context);
//
//     context.read<TrackingBloc>().add(
//           TrackingEvent.updateNavigationInstruction(
//             instruction,
//             distance * 1000, // Convert to meters
//             state.nextStop?.name,
//           ),
//         );
//   }
//
//   double _calculateDistance(LatLng from, LatLng to) {
//     const double earthRadius = 6371; // Earth's radius in kilometers
//     final double lat1Rad = from.latitude * pi / 180;
//     final double lon1Rad = from.longitude * pi / 180;
//     final double lat2Rad = to.latitude * pi / 180;
//     final double lon2Rad = to.longitude * pi / 180;
//
//     final double dLat = lat2Rad - lat1Rad;
//     final double dLon = lon2Rad - lon1Rad;
//
//     final double a = sin(dLat / 2) * sin(dLat / 2) +
//         cos(lat1Rad) * cos(lat2Rad) * sin(dLon / 2) * sin(dLon / 2);
//     final double c = 2 * atan2(sqrt(a), sqrt(1 - a));
//
//     return earthRadius * c;
//   }
//
//   double _calculateBearing(LatLng from, LatLng to) {
//     final double lat1 = from.latitude * pi / 180;
//     final double lng1 = from.longitude * pi / 180;
//     final double lat2 = to.latitude * pi / 180;
//     final double lng2 = to.longitude * pi / 180;
//
//     final double dLon = lng2 - lng1;
//     final double y = sin(dLon) * cos(lat2);
//     final double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);
//
//     double bearing = atan2(y, x) * 180 / pi;
//     return (bearing + 360) % 360;
//   }
//
//   String _getInstructionFromBearing(double bearing, double distance, BuildContext context) {
//     if (distance < 0.05) return "Arriving at destination";
//     if (distance < 0.2) return "Approaching destination";
//
//     if (bearing >= 315 || bearing < 45) {
//       return "Continue straight";
//     } else if (bearing >= 45 && bearing < 135) {
//       return "Turn right";
//     } else if (bearing >= 135 && bearing < 225) {
//       return "Make a U-turn";
//     } else {
//       return "Turn left";
//     }
//   }
// }
