import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:parent/src/modules/trip/trip_details_page.dart';
import 'package:parent/src/navigation/app_router.dart';
import 'package:shared/shared.dart';
import 'package:timelines_plus/timelines_plus.dart';
import 'home_bloc.dart';

@RoutePage()
class HomePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const HomePage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance.get<HomeBloc>()..add(HomeEvent.started()),
      child: this, // this as the child Important!
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.colorScheme.surfaceDim,
      appBar: AppBar(
        backgroundColor: context.theme.colorScheme.surfaceDim,
        title: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            return switch (state) {
              Loaded(
                userInfo: final userInfo,
                busLocation: final busLocation,
                children: final children,
                trips: final trips,
                totalTrips: final totalTrips,
                arrivalTime: final arrivalTime
              ) =>
                Row(
                  children: [
                    Text(
                      "Hello, ${userInfo.displayName}",
                      style: TextStyle(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.start,
                    ),
                    Spacer()
                  ],
                ),
              _ => Row(
                  children: [
                    const Text("Loading...", textAlign: TextAlign.start),
                  ],
                ), // Fallback for when user info is not loaded
            };
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          // Dispatch the LoadChildren event to refresh data
          context.read<HomeBloc>().add(const HomeEvent.started());
          // Wait for a reasonable time to complete the refresh
          return await Future.delayed(const Duration(milliseconds: 1500));
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student Information',
                  style: TextStyle().styleProximaNova(
                    context,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: context.theme.colorScheme.onSurface,
                  ),
                ),
                // _buildOverviewSection(),
                const SizedBox(height: 24),
                // Text(
                //   'Children information',
                //   style: TextStyle().styleProximaNova(
                //     context,
                //     fontSize: 18,
                //     fontWeight: FontWeight.bold,
                //     color: context.theme.colorScheme.onSurface,
                //   ),
                // ),
                _buildChildrenSection(context),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(
                      'Live Tracking',
                      style: TextStyle().styleProximaNova(
                        context,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: context.theme.colorScheme.onSurface,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () {},
                      child: const Text('See all'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                tripTimelineWidget(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewSection() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return switch (state) {
          Loaded(
            userInfo: final userInfo,
            busLocation: final busLocation,
            children: final children,
            trips: final trips,
            totalTrips: final totalTrips,
            arrivalTime: final arrivalTime
          ) =>
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: Card(
                    color: context.theme.cardColor,
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.directions_bus,
                                    color: Colors.blue, size: 36),
                                const SizedBox(height: 8),
                                const Text('Total trips completed',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 11)),
                                Text('$totalTrips Trips',
                                    style: TextStyle().styleProximaNova(context,
                                        color:
                                            context.theme.colorScheme.onSurface,
                                        fontSize: 13)),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward, color: Colors.green),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    color: context.theme.cardColor,
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.location_on,
                                    color: Colors.blue, size: 36),
                                const SizedBox(height: 8),
                                const Text('Arrive to you',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 11)),
                                Text(
                                  '$arrivalTime min.',
                                  style: TextStyle().styleProximaNova(context,
                                      color:
                                          context.theme.colorScheme.onSurface,
                                      fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward, color: Colors.green),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            ),
          _ => const Center(child: CircularProgressIndicator()),
        };
      },
    );
  }

  Widget _buildChildrenSection(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return switch (state) {
          Loaded(
            userInfo: final userInfo,
            busLocation: final busLocation,
            children: final children,
            trips: final trips,
            totalTrips: final totalTrips,
            arrivalTime: final arrivalTime
          ) =>
            Column(
              children: children
                  .map((child) => _buildChildCard(context, child))
                  .toList(),
            ),
          Loading() => Column(
            children: List.generate(2, (_) => _buildChildCardSkeleton(context)),
          ),
          Error(:final String message) =>
            Center(child: Text('Error: $message')),
          Initial() => Column(
            children: List.generate(2, (_) => _buildChildCardSkeleton(context)),
          ),
        };
      },
    );
  }

  Widget _buildChildCard(BuildContext context, Child child) {
    // final isSelected = child.name == 'Mangesh Chandea'; // For demo purposes
    return GestureDetector(
      onTap: () {
        context.router.navigate(StudentProfileRoute(
            studentId: child.student?.id ?? 0,
            student: child.student ?? const StudentInfo()));
      },
      child: Card(
        color: context.theme.cardColor,
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(
                  child.student?.profileImage ??
                      "https://cdn.pixabay.com/photo/2024/09/01/05/47/ai-generated-9012953_1280.jpg",
                ),
                // child: ClipOval(
                //   child: Icon(Icons.person),
                // ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.student?.fullName ?? "",
                      style: const TextStyle().styleProximaNova(
                        context,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: context.theme.colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      'Class: ${child.student?.grade ?? ""}',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    Text(
                      'Today\'s bus: ', //
                      style: const TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: child.status == BusStatus.running.serverValue
                                ? Colors.green
                                : Colors.yellow,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          child.status == BusStatus.running.serverValue
                              ? 'Bus is running'
                              : 'In School',
                          style: TextStyle(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget tripTimelineWidget(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return switch (state) {
          Initial _ => _buildSkeletonTimeline(context),
          Loading() => _buildSkeletonTimeline(context),
          Loaded(
            :final User userInfo,
            :final BusLocation busLocation,
            :final List<Child> children,
            :final List<Child> trips,
            :final int totalTrips,
            :final int arrivalTime
          ) =>
            FixedTimeline.tileBuilder(
              theme: TimelineThemeData(
                nodePosition: 0,
                color: Colors.grey.shade300,
                indicatorTheme: const IndicatorThemeData(
                  size: 20.0,
                ),
                connectorTheme: const ConnectorThemeData(
                  thickness: 2.5,
                ),
              ),
              builder: TimelineTileBuilder.connected(
                connectionDirection: ConnectionDirection.before,
                itemCount: trips.length,
                contentsBuilder: (_, index) {
                  // final trip = trips[index];
                  // final child = children.firstWhere(
                  //   (c) => c.trip?.id == trip.trip?.id,
                  //   orElse: () => Child(student: null, trip: null, status: ''),
                  // );
                  return _buildTripCard(context, trips[index]);
                },
                indicatorBuilder: (_, index) {
                  final trip = trips[index];
                  return _buildIndicator(trip);
                },
                connectorBuilder: (_, index, connectorType) {
                  return const SolidLineConnector();
                },
                firstConnectorBuilder: (_) => Container(),
                lastConnectorBuilder: (_) => Container(),
              ),
            ),
          Error(:final String message) =>
            Center(child: Text('Error: $message')),
        };
        // return state.maybeWhen(
        //   loaded: (_, __, children, trips, ___, ____) {
        //     if (trips.isEmpty) {
        //       return const Center(child: Text('No trips available'));
        //     }
        //
        //     return FixedTimeline.tileBuilder(
        //       theme: TimelineThemeData(
        //         nodePosition: 0,
        //         color: Colors.grey.shade300,
        //         indicatorTheme: const IndicatorThemeData(
        //           size: 20.0,
        //         ),
        //         connectorTheme: const ConnectorThemeData(
        //           thickness: 2.5,
        //         ),
        //       ),
        //       builder: TimelineTileBuilder.connected(
        //         connectionDirection: ConnectionDirection.before,
        //         itemCount: trips.length,
        //         contentsBuilder: (_, index) {
        //           final trip = trips[index];
        //           final child = children.firstWhere(
        //                 (c) => c.trip?.id == trip.id,
        //             orElse: () => Child(student: null, trip: null, status: ''),
        //           );
        //           return _buildTripCard(context, trip, child);
        //         },
        //         indicatorBuilder: (_, index) {
        //           final trip = trips[index];
        //           return _buildIndicator(trip);
        //         },
        //         connectorBuilder: (_, index, connectorType) {
        //           return const SolidLineConnector();
        //         },
        //         firstConnectorBuilder: (_) => Container(),
        //         lastConnectorBuilder: (_) => Container(),
        //       ),
        //     );
        //   },
        //   loading: () => const Center(child: CircularProgressIndicator()),
        //   error: (message) => Center(child: Text('Error: $message')),
        //   orElse: () => const Center(child: Text('No trip data available')),
        //);
      },
    );
  }

  Widget _buildIndicator(Child trip) {
    final status = trip.trip?.status;

    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case 'started':
        statusColor = Colors.green;
        statusIcon = Icons.directions_bus;
        break;
      case 'scheduled':
        statusColor = Colors.orange;
        statusIcon = Icons.schedule;
        break;
      case 'ended':
        statusColor = Colors.blue;
        statusIcon = Icons.check_circle;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.help_outline;
    }

    return DotIndicator(
      size: 30.0,
      color: statusColor,
      child: Icon(
        statusIcon,
        color: Colors.white,
        size: 16.0,
      ),
    );
  }

  Widget _buildTripCard(BuildContext context, Child child) {
    // final startTime = _formatTime(child.trip?.startedAt);
    // final endTime = _formatTime(child.trip?.endedAt);
    final status = child.trip?.status;
    final isActive = status == Status.started.serverValue;
    final tripType = child.trip?.tripType ?? 'N/A';

    Color statusColor;

    switch (status) {
      case 'started':
        statusColor = Colors.green;
        break;
      case 'scheduled':
        statusColor = Colors.orange;
        break;
      case 'ended':
        statusColor = Colors.blue;
        break;
      case 'cancelled':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 0, bottom: 16.0),
      child: GestureDetector(
        onTap: () {
          context.router.navigate(TrackingMapRoute(
              tripId: child.trip?.id ?? 329,
              studentId: child.student?.id ?? 0));
        },
        child: Card(
          elevation: 1,
          color: context.theme.cardColor,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _formatDate(child.trip?.scheduledAt),
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        tripType.toTitleCase,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        status?.toTitleCase ?? "",
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (child.student != null) _buildStudentInfo(context, child),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Icon(Icons.location_on, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        child.pickupStop?.name ?? "",
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(Icons.flag, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        child.dropOffStop?.name ?? 'Unknown destination',
                        style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (isActive) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (child.trip == null || child.student == null) {
                        logE("Trip or student data is missing");
                        return;
                      }
                      context.router.navigate(TrackingMapRoute(
                          tripId: child.trip?.id ?? 0,
                          studentId: child.student?.id ?? 0));
                    },
                    style: ButtonStyle().elevatedButtonStyleSecondarySm(context),
                    child: const Text('Track Bus'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStudentInfo(BuildContext context, Child child) {
    return Row(
      children: [
        CircleAvatar(
          radius: 14,
          backgroundImage: const NetworkImage(
            "https://cdn.pixabay.com/photo/2024/09/01/05/47/ai-generated-9012953_1280.jpg",
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                child.student?.fullName ?? 'Unknown Student',
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
              if (child.student?.grade != null)
                Text(
                  'Grade ${child.student?.grade}',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatTime(String? timeString) {
    if (timeString == null) return 'N/A';
    try {
      final format = DateFormat('HH:mm:ss');
      final dateTime = format.parse(timeString);
      return DateFormat('h:mm a').format(dateTime);
    } catch (e) {
      return timeString;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    try {
      // final format = DateFormat('yyyy-MM-dd');
      // final dateTime = format.parse(date);
      return DateFormat('MMM d').format(date);
    } catch (e) {
      return "";
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'started':
        return 'In Progress';
      case 'scheduled':
        return 'Upcoming';
      case 'ended':
        return 'Completed';
      case 'cancelled':
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  Widget _buildMapSection() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return switch (state) {
          Loaded(
            :final User userInfo,
            :final BusLocation busLocation,
            :final List<Child> children,
            :final List<Trip> trips,
            :final int totalTrips,
            :final int arrivalTime
          ) =>
            Container(
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10), // For demo purposes
                child: MapScreen(stops: [
                  Stop(
                      name: "stop 1",
                      latitude: "28.6139",
                      longitude: "77.2090"),
                  // Stop(name: "stop 2", latitude:"28.6120", longitude:"77.2050"),
                  Stop(
                      name: "stop 3",
                      latitude: "28.6100",
                      longitude: "77.2000"),
                ]),
              ),
            ),
          _ => const Center(child: CircularProgressIndicator()),
        };
      },
    );
  }


// Add a new method for skeleton timeline
  Widget _buildSkeletonTimeline(BuildContext context) {
    return Column(
      children: List.generate(3, (_) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                _skeletonContainer(width: 30, height: 30, borderRadius: 15),
                SizedBox(
                  height: 160,
                  child: VerticalDivider(
                    color: Colors.grey.shade300,
                    thickness: 2.5,
                  ),
                ),
              ],
            ),
            Expanded(child: _buildTripCardSkeleton(context)),
          ],
        );
      }),
    );
  }

  // Create a reusable skeleton container
  Widget _skeletonContainer({
    required double width,
    required double height,
    double borderRadius = 8.0
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }

// Skeleton for the child card
  Widget _buildChildCardSkeleton(BuildContext context) {
    return Card(
      color: context.theme.cardColor,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _skeletonContainer(width: 40, height: 40, borderRadius: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _skeletonContainer(width: 150, height: 18),
                  const SizedBox(height: 8),
                  _skeletonContainer(width: 100, height: 14),
                  const SizedBox(height: 4),
                  _skeletonContainer(width: 120, height: 14),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _skeletonContainer(width: 10, height: 10, borderRadius: 5),
                      const SizedBox(width: 8),
                      _skeletonContainer(width: 100, height: 14),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

// Skeleton for the trip timeline item
  Widget _buildTripCardSkeleton(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 0, bottom: 16.0),
      child: Card(
        elevation: 1,
        color: context.theme.cardColor,
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _skeletonContainer(width: 80, height: 16),
                  const Spacer(),
                  _skeletonContainer(width: 60, height: 24, borderRadius: 12),
                  const SizedBox(width: 8),
                  _skeletonContainer(width: 60, height: 24, borderRadius: 12),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _skeletonContainer(width: 28, height: 28, borderRadius: 14),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _skeletonContainer(width: 120, height: 16),
                      const SizedBox(height: 4),
                      _skeletonContainer(width: 70, height: 12),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _skeletonContainer(width: 14, height: 14),
                  const SizedBox(width: 4),
                  _skeletonContainer(width: 200, height: 14),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  _skeletonContainer(width: 14, height: 14),
                  const SizedBox(width: 4),
                  _skeletonContainer(width: 180, height: 14),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

}

//
// GoogleMap(
// initialCameraPosition: CameraPosition(
// target: busLocation.position,
// zoom: 14,
// ),
// markers: {
// Marker(
// markerId: const MarkerId('busLocation'),
// position: busLocation.position,
// icon: BitmapDescriptor.defaultMarkerWithHue(
// BitmapDescriptor.hueBlue),
// ),
// Marker(
// markerId: MarkerId('home'),
// position: LatLng(28.6100, 77.2000), // For demo purposes
// icon: BitmapDescriptor.defaultMarkerWithHue(
// BitmapDescriptor.hueGreen),
// ),
// },
// polylines: {
// const Polyline(
// polylineId: PolylineId('route'),
// color: Colors.green,
// width: 5,
// points: [
// LatLng(28.6139, 77.2090), // Bus location
// LatLng(28.6120, 77.2050), // Route point
// LatLng(28.6100, 77.2000), // Home location
// ],
// ),
// },
// myLocationEnabled: false,
// compassEnabled: false,
// zoomControlsEnabled: false,
// mapToolbarEnabled: false,
// ),
