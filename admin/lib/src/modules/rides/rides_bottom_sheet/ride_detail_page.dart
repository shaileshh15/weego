import 'package:admin/src/modules/rides/stop_tab/stop_widget.dart';
import 'package:admin/src/resource/generated/assets.gen.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';
import 'ride_bloc.dart';

@RoutePage()
class RideDetailPage extends StatelessWidget implements AutoRouteWrapper {
  final int rideId;

  RideDetailPage({
    super.key,
    required this.rideId,
  });

  final scrollController = ScrollController();

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
        create: (context) => GetIt.instance.get<RideBloc>()
          ..add(RideEvent.fetchRide(rideId: rideId)),
        child: this);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RideBloc, RideState>(
      builder: (context, state) {
        switch (state) {
          case Initial _:
            return const Center(child: Text('Loading...'));
          case Loading _:
            return Center(child: CircularProgressIndicator());
          case Error(:final String message):
            return Center(
              child: Text(
                'Error: $message',
                style: const TextStyle(color: Colors.red),
              ),
            );
          case Loaded(ride: final ride):
            return _loadedView(context, ride);
        }
      },
    );
  }

  Widget _loadedView(BuildContext context, RideDetail ride) {
    final screenHeight = MediaQuery.of(context).size.height;
    return DefaultTabController(
      length: 2,
      child: SingleChildScrollView(
        controller: scrollController,
        child: Column(
          children: [
            // Ride Information Panel
            BlocBuilder<RideBloc, RideState>(
              builder: (context, state) {
                switch (state) {
                  case Loaded(ride: final ride):
                    return _buildRideInfoPanel(ride);
                  default:
                    return const SizedBox.shrink();
                }
              },
            ),

            // Tab Bar
            TabBar(
              labelColor: Colors.green,
              unselectedLabelColor: Colors.grey,
              indicatorColor: Colors.green,
              tabAlignment: TabAlignment.start,
              isScrollable: true,
              tabs: const [
                Tab(text: 'Stops'),
                Tab(text: 'Students'),
                // Tab(text: 'Ride Log'),
              ],
            ),

            // Tab content
            SizedBox(
              height: screenHeight * 0.6, // Use 60% of screen height
              child: TabBarView(
                children: [
                  StopTabWidget(
                    scrollController: scrollController,
                    rideId: ride.id,
                    stops: ride.stops,
                    students: ride.students,
                    rideDetail: ride,
                  ),
                  // _buildStudentsTab(scrollController),
                  _buildRideLogTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRideInfoPanel(RideDetail ride) {
    return Container(
      padding: const EdgeInsets.all(26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ride #${ride.id}',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                ride.scheduledAt?.format("ddd, MMM dd yyyy") ?? "",
                style: TextStyle(
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(width: 16),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.green),
                ),
                child: Text(
                  ride.status.toTitleCase,
                  style: const TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    _infoColumn('Route', ride.route?.name ?? ""),
                    _infoColumn(
                        'Duration', ride.route?.totalDurationText ?? ""),
                    _infoColumn(
                        'Distance', ride.route?.totalDistanceText ?? ""),
                    _infoColumn('Stops', '${ride.stops.length}'),
                    _infoColumn('Students', '${ride.students.length}'),
                    _infoColumn(
                        'Avail. seats', '${ride.vehicle?.capacity.toString()}'),
                    _infoColumn(
                        'Start time', ride.startedAt?.format("hh:mm a") ?? ""),
                    _infoColumn(
                        'End time', ride.endedAt?.format("hh:mm a") ?? ""),
                    _infoColumn('Book by', 'DPS Nagpur'),
                  ],
                ),
              ),
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Driver info
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          CircleAvatar(
                            radius: 70,
                            backgroundColor: Colors.transparent,
                            backgroundImage: Assets.images.bus.image().image,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            ride.driver?.fullName ?? "",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Vehicle info
                    Flexible(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 70,
                            backgroundColor: Colors.transparent,
                            backgroundImage: Assets.images.bus.image().image,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            ride.vehicle?.numberPlate ?? "",
                            style: TextStyle(
                              color: Colors.grey[600],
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
        ],
      ),
    );
  }

  Widget _infoColumn(String label, String value) {
    return IntrinsicWidth(
      stepWidth: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRideLogTab() {
    return BlocBuilder<RideBloc, RideState>(
      builder: (context, state) {
       switch (state) {
          case Initial _:
            return const Center(child: Text('Loading...'));
          case Loading _:
            return const Center(child: CircularProgressIndicator());
          case Error(:final String message):
            return Center(child: Text('Error: $message'));
          case Loaded(ride: final ride):
            // Here we would show a log of events that happened during the ride
            // For now, we'll use a simple placeholder
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.history, size: 48, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'Ride Log',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'View all activities for Ride #${ride.id}',
                    style: TextStyle(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
        }
      },
    );
  }
}
//
// class RideBottomSheet extends StatefulWidget {
//   final int rideId;
//
//   const RideBottomSheet({
//     super.key,
//     required this.rideId,
//   });
//
//   @override
//   State<RideBottomSheet> createState() => _RideBottomSheetState();
// }
//
// class _RideBottomSheetState extends State<RideBottomSheet>
//     with SingleTickerProviderStateMixin {
//   late TabController _tabController;
//
//   @override
//   void initState() {
//     super.initState();
//     _tabController = TabController(length: 2, vsync: this);
//   }
//
//   @override
//   void dispose() {
//     _tabController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return DraggableScrollableSheet(
//       initialChildSize: 0.95,
//       minChildSize: 0.6,
//       maxChildSize: 0.95,
//       expand: false,
//       builder: (context, scrollController) {
//         return BlocProvider(
//           create: (context) => GetIt.instance.get<RideBloc>()
//             ..add(RideEvent.fetchRide(rideId: widget.rideId)),
//           child: BlocBuilder<RideBloc, RideState>(
//             builder: (context, state) {
//               return state.maybeWhen(
//                 initial: () => const Center(child: Text('Loading...')),
//                 loading: () => Center(child: CircularProgressIndicator()),
//                 error: (message) => Center(
//                   child: Text(
//                     'Error: $message',
//                     style: const TextStyle(color: Colors.red),
//                   ),
//                 ),
//                 loaded: (ride) => _loadedView(context, ride, scrollController),
//                 orElse: () => SizedBox.shrink(),
//               );
//             },
//           ),
//         );
//       },
//     );
//   }
//
//   Widget _loadedView(BuildContext context, RideDetail ride,
//       ScrollController scrollController) {
//     return Column(
//       children: [
//         // Handle for dragging
//         Center(
//           child: Container(
//             margin: const EdgeInsets.only(top: 8, bottom: 8),
//             width: 40,
//             height: 4,
//             decoration: BoxDecoration(
//               color: Colors.grey[300],
//               borderRadius: BorderRadius.circular(2),
//             ),
//           ),
//         ),
//
//         // Ride Information Panel
//         BlocBuilder<RideBloc, RideState>(
//           builder: (context, state) {
//             return state.maybeWhen(
//               loaded: (ride) => _buildRideInfoPanel(ride),
//               orElse: () => const SizedBox.shrink(),
//             );
//           },
//         ),
//
//         // Tab Bar
//         TabBar(
//           controller: _tabController,
//           labelColor: Colors.green,
//           unselectedLabelColor: Colors.grey,
//           indicatorColor: Colors.green,
//           tabAlignment: TabAlignment.start,
//           isScrollable: true,
//           tabs: const [
//             Tab(text: 'Stops'),
//             Tab(text: 'Students'),
//             // Tab(text: 'Ride Log'),
//           ],
//         ),
//
//         // Tab content
//         Expanded(
//           child: TabBarView(
//             controller: _tabController,
//             children: [
//               StopTabWidget(
//                 scrollController: scrollController,
//                 rideId: ride.id,
//                 stops: ride.stops,
//                 students: ride.students,
//                 rideDetail: ride,
//               ),
//               // _buildStudentsTab(scrollController),
//               _buildRideLogTab(scrollController),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildRideInfoPanel(RideDetail ride) {
//     return Container(
//       padding: const EdgeInsets.all(26),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Ride #${ride.id}',
//             style: const TextStyle(
//               fontSize: 18,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.start,
//             spacing: 16,
//             children: [
//               Text(
//                 ride.scheduledAt?.format("ddd, MMM dd yyyy") ?? "",
//                 style: TextStyle(
//                   color: Colors.grey[600],
//                 ),
//               ),
//               Container(
//                 padding:
//                     const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//                 decoration: BoxDecoration(
//                   color: Colors.green.withValues(alpha: 0.1),
//                   borderRadius: BorderRadius.circular(16),
//                   border: Border.all(color: Colors.green),
//                 ),
//                 child: Text(
//                   ride.status.toTitleCase,
//                   style: TextStyle(
//                     color: Colors.green,
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           Divider(),
//           const SizedBox(height: 16),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//             children: [
//               Expanded(
//                 child: Wrap(
//                   spacing: 16,
//                   runSpacing: 16,
//                   children: [
//                     _infoColumn('Route', ride.route?.name ?? ""),
//                     _infoColumn(
//                         'Duration', ride.route?.totalDurationText ?? ""),
//                     _infoColumn(
//                         'Distance', ride.route?.totalDistanceText ?? ""),
//                     _infoColumn('Stops', '${ride.stops.length}'),
//                     _infoColumn('Students', '${ride.students.length}'),
//                     _infoColumn(
//                         'Avail. seats', '${ride.vehicle?.capacity.toString()}'),
//                     _infoColumn(
//                         'Start time', ride.startedAt?.format("hh:mm a") ?? ""),
//                     _infoColumn(
//                         'End time', ride.endedAt?.format("hh:mm a") ?? ""),
//                     _infoColumn('Book by', 'DPS Nagpur'),
//                   ],
//                 ),
//               ),
//               Expanded(
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     // Driver info
//                     Expanded(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           CircleAvatar(
//                             radius: 70,
//                             backgroundColor: Colors.transparent,
//                             backgroundImage: Assets.images.bus.image().image,
//                           ),
//                           const SizedBox(width: 12),
//                           Text(
//                             ride.driver?.fullName ?? "",
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//
//                     // Vehicle info
//                     Flexible(
//                       child: Column(
//                         children: [
//                           CircleAvatar(
//                             radius: 70,
//                             backgroundColor: Colors.transparent,
//                             backgroundImage: Assets.images.bus.image().image,
//                           ),
//                           const SizedBox(width: 12),
//                           Text(
//                             ride.vehicle?.numberPlate ?? "",
//                             style: TextStyle(
//                               color: Colors.grey[600],
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _infoColumn(String label, String value) {
//     return IntrinsicWidth(
//       stepWidth: 200,
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: const TextStyle(
//               color: Colors.grey,
//               fontSize: 12,
//             ),
//           ),
//           const SizedBox(height: 4),
//           Text(
//             value,
//             style: const TextStyle(
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Widget _buildStopsTab(ScrollController scrollController) {
//   //   return BlocBuilder<RideBloc, RideState>(
//   //     builder: (context, state) {
//   //       return state.when(
//   //         initial: () => const Center(child: Text('Loading...')),
//   //         loading: () => const Center(child: CircularProgressIndicator()),
//   //         error: (message) => Center(child: Text('Error: $message')),
//   //         loaded: (ride) {
//   //           return _buildTimelineView(ride, scrollController);
//   //         },
//   //       );
//   //     },
//   //   );
//   // }
//
//   Widget _buildRideStartedItem() {
//     return Padding(
//       padding: const EdgeInsets.all(16.0),
//       child: Row(
//         children: [
//           Container(
//             width: 30,
//             height: 30,
//             decoration: BoxDecoration(
//               color: Colors.green,
//               shape: BoxShape.circle,
//               border: Border.all(color: Colors.white, width: 2),
//             ),
//             child: const Icon(Icons.play_arrow, color: Colors.white, size: 18),
//           ),
//           const SizedBox(width: 16),
//           const Text(
//             'Ride started',
//             style: TextStyle(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//           const Spacer(),
//           const Text(
//             '7:51 AM IST',
//             style: TextStyle(
//               color: Colors.grey,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // Widget _buildStopItem(Stop stop) {
//   //   return Padding(
//   //     padding: const EdgeInsets.all(16.0),
//   //     child: Column(
//   //       crossAxisAlignment: CrossAxisAlignment.start,
//   //       children: [
//   //         Row(
//   //           children: [
//   //             Container(
//   //               width: 30,
//   //               height: 30,
//   //               decoration: BoxDecoration(
//   //                 color: Colors.green,
//   //                 shape: BoxShape.circle,
//   //                 border: Border.all(color: Colors.white, width: 2),
//   //               ),
//   //               child: Center(
//   //                 child: Text(
//   //                   '${stop.id}',
//   //                   style: const TextStyle(
//   //                     color: Colors.white,
//   //                     fontWeight: FontWeight.bold,
//   //                   ),
//   //                 ),
//   //               ),
//   //             ),
//   //             const SizedBox(width: 16),
//   //             Expanded(
//   //               child: Column(
//   //                 crossAxisAlignment: CrossAxisAlignment.start,
//   //                 children: [
//   //                   Text(
//   //                     stop.name,
//   //                     style: const TextStyle(
//   //                       fontSize: 16,
//   //                       fontWeight: FontWeight.bold,
//   //                     ),
//   //                   ),
//   //                   Text(
//   //                     'Picked up ${stop.studentsCount} students',
//   //                     style: const TextStyle(
//   //                       color: Colors.grey,
//   //                     ),
//   //                   ),
//   //                 ],
//   //               ),
//   //             ),
//   //             Column(
//   //               crossAxisAlignment: CrossAxisAlignment.end,
//   //               children: [
//   //                 if (stop.scheduledArrival != null)
//   //                   Text(
//   //                     'Scheduled ${_formatTime(stop.scheduledArrival!)}',
//   //                     style: const TextStyle(color: Colors.grey),
//   //                   ),
//   //                 if (stop.actualArrival != null)
//   //                   Text(
//   //                     'Arrived ${_formatTime(stop.actualArrival!)}',
//   //                     style: const TextStyle(color: Colors.grey),
//   //                   ),
//   //                 if (stop.confirmed != null)
//   //                   Text(
//   //                     'Confirmed ${_formatTime(stop.confirmed!)}',
//   //                     style: const TextStyle(color: Colors.grey),
//   //                   ),
//   //               ],
//   //             ),
//   //           ],
//   //         ),
//   //
//   //         // Show students at this stop if there are any
//   //         if (stop.studentIds.isNotEmpty)
//   //           Column(
//   //             children: stop.studentsids
//   //                 .map((student) => _buildStudentItem(student))
//   //                 .toList(),
//   //           ),
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   // Widget _buildTimelineView(Ride ride, ScrollController scrollController) {
//   //   return Row(
//   //     mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//   //     children: [
//   //       Expanded(
//   //         child: Padding(
//   //           padding: const EdgeInsets.symmetric(vertical: 16.0),
//   //           child: Timeline.tileBuilder(
//   //             controller: scrollController,
//   //             theme: TimelineThemeData(
//   //               nodePosition: 0.15,
//   //               connectorTheme: const ConnectorThemeData(
//   //                 thickness: 2.5,
//   //                 color: Colors.grey,
//   //               ),
//   //               indicatorTheme: const IndicatorThemeData(
//   //                 size: 30,
//   //               ),
//   //             ),
//   //             builder: TimelineTileBuilder.connected(
//   //               contentsAlign: ContentsAlign.basic,
//   //               connectionDirection: ConnectionDirection.before,
//   //               itemCount: ride.stops.length + 1,
//   //               // +1 for ride started
//   //               contentsBuilder: (_, index) {
//   //                 if (index == 0) {
//   //                   return _buildRideStartedTimelineContent();
//   //                 } else {
//   //                   return _buildStopTimelineContent(ride.stops[index - 1]);
//   //                 }
//   //               },
//   //               indicatorBuilder: (_, index) {
//   //                 if (index == 0) {
//   //                   return const DotIndicator(
//   //                     color: Colors.green,
//   //                     child: Icon(
//   //                       Icons.play_arrow,
//   //                       color: Colors.white,
//   //                       size: 18,
//   //                     ),
//   //                   );
//   //                 } else {
//   //                   return DotIndicator(
//   //                     color: Colors.green,
//   //                     child: Center(
//   //                       child: Text(
//   //                         '$index',
//   //                         style: const TextStyle(
//   //                           color: Colors.white,
//   //                           fontWeight: FontWeight.bold,
//   //                         ),
//   //                       ),
//   //                     ),
//   //                   );
//   //                 }
//   //               },
//   //               connectorBuilder: (_, index, connectorType) {
//   //                 return const DashedLineConnector(
//   //                   color: Colors.grey,
//   //                   thickness: 1,
//   //                   gap: 4,
//   //                 );
//   //               },
//   //             ),
//   //           ),
//   //         ),
//   //       ),
//   //       // Expanded(
//   //       //     child: BlocProvider(
//   //       //   create: (context) => MapsBloc()..add(const MapsEvent.initialize()),
//   //       //   child: MapScreen(),
//   //       // ))
//   //       Expanded(child: MapWidget(rideId: "rideId"))
//   //     ],
//   //   );
//   // }
//
//   // Widget _buildStudentItem(RideStudent student) {
//   //   return Padding(
//   //     padding: const EdgeInsets.only(bottom: 8.0),
//   //     child: Row(
//   //       children: [
//   //         CircleAvatar(
//   //           backgroundImage: student.profileImage != null
//   //               ? AssetImage(student.profileImage!)
//   //               : null,
//   //           radius: 20,
//   //           child:
//   //               student.profileImage == null ? const Icon(Icons.person) : null,
//   //         ),
//   //         const SizedBox(width: 12),
//   //         Column(
//   //           crossAxisAlignment: CrossAxisAlignment.start,
//   //           children: [
//   //             Text(
//   //               student.fullName,
//   //               style: const TextStyle(
//   //                 fontWeight: FontWeight.bold,
//   //               ),
//   //             ),
//   //             Text(
//   //               'Grade ${student.grade} ${student.grade}',
//   //               style: const TextStyle(
//   //                 color: Colors.grey,
//   //               ),
//   //             ),
//   //           ],
//   //         ),
//   //         const Spacer(),
//   //         if (student.isPickedUp == true)
//   //           Container(
//   //             padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//   //             decoration: BoxDecoration(
//   //               color: Colors.green.withOpacity(0.1),
//   //               borderRadius: BorderRadius.circular(16),
//   //             ),
//   //             child: Row(
//   //               mainAxisSize: MainAxisSize.min,
//   //               children: [
//   //                 const Icon(Icons.check_circle, color: Colors.green, size: 16),
//   //                 const SizedBox(width: 4),
//   //                 const Text(
//   //                   'Picked up',
//   //                   style: TextStyle(
//   //                     color: Colors.green,
//   //                     fontWeight: FontWeight.bold,
//   //                   ),
//   //                 ),
//   //               ],
//   //             ),
//   //           ),
//   //       ],
//   //     ),
//   //   );
//   // }
//
//   // Widget _buildStudentsTab(ScrollController scrollController) {
//   //   return BlocBuilder<RideBloc, RideState>(
//   //     builder: (context, state) {
//   //       return state.when(
//   //         initial: () => const Center(child: Text('Loading...')),
//   //         loading: () => const Center(child: CircularProgressIndicator()),
//   //         error: (message) => Center(child: Text('Error: $message')),
//   //         loaded: (ride) {
//   //           // Get all students from all stops
//   //           final allStudents =
//   //               ride.stops.expand((stop) => stop.students).toList();
//   //
//   //           return ListView.separated(
//   //             controller: scrollController,
//   //             padding: const EdgeInsets.all(16),
//   //             itemCount: allStudents.length,
//   //             separatorBuilder: (context, index) => const Divider(),
//   //             itemBuilder: (context, index) {
//   //               final student = allStudents[index];
//   //               return _buildStudentItem(student);
//   //             },
//   //           );
//   //         },
//   //       );
//   //     },
//   //   );
//   // }
//
//   Widget _buildRideLogTab(ScrollController scrollController) {
//     return BlocBuilder<RideBloc, RideState>(
//       builder: (context, state) {
//         return state.when(
//           initial: () => const Center(child: Text('Loading...')),
//           loading: () => const Center(child: CircularProgressIndicator()),
//           error: (message) => Center(child: Text('Error: $message')),
//           loaded: (ride) {
//             // Here we would show a log of events that happened during the ride
//             // For now, we'll use a simple placeholder
//             return Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   const Icon(Icons.history, size: 48, color: Colors.grey),
//                   const SizedBox(height: 16),
//                   const Text(
//                     'Ride Log',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'View all activities for Ride #${ride.id}',
//                     style: TextStyle(
//                       color: Colors.grey[600],
//                     ),
//                   ),
//                 ],
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
