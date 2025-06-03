import 'package:admin/src/modules/map/map_widget.dart';
import 'package:auto_route/auto_route.dart';
import 'package:bloc/bloc.dart';
import 'package:collection/collection.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:timelines_plus/timelines_plus.dart';

import '../../../resource/generated/assets.gen.dart';

part 'route_detail_bloc.dart';

part 'route_detail_event.dart';

part 'route_detail_state.dart';

part 'route_detail_page.freezed.dart';

@RoutePage()
class RouteDetailPage extends StatelessWidget implements AutoRouteWrapper {
  final int routeId;

  const RouteDetailPage({
    super.key,
    required this.routeId,
  });

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<RouteDetailBloc>()
        ..add(RouteDetailEvent.fetchRouteDetail(routeId: routeId)),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: BlocBuilder<RouteDetailBloc, RouteDetailState>(
        builder: (context, state) {
          switch (state) {
                  case Initial _:
                    return const Center(child: Text('Loading...'));
                  case Loading _:
                    return const _RouteDetailLoading();
                  case Error(:final message):
                    return Center(
                      child: Text(
                        'Error: $message',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  case Loaded(:final Routes routeDetail):
                    return _RouteDetailContent(routeDetail: routeDetail);
                }
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: BlocBuilder<RouteDetailBloc, RouteDetailState>(
        builder: (context, state) {
         return switch (state) {
           Loaded(:final Routes routeDetail) => Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text('Route ID ${routeDetail.id}'),
               Row(
                 children: [
                   Text(
                     'Route group ${routeDetail.name}',
                     style: const TextStyle(fontSize: 14),
                   ),
                   const SizedBox(
                     width: 6,
                   ),
                   _RouteInfoSection(routeDetail: routeDetail),
                 ],
               ),
               // Route Info Section
             ],
           ),
           _ => const Text('Route Details'),
         };
        },
      ),
      actions: [
        BlocBuilder<RouteDetailBloc, RouteDetailState>(
          builder: (context, state) {
           return switch (state) {
              Loaded _ => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: ElevatedButton(
                  onPressed: () {},
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Manage Route'),
                      const SizedBox(width: 4),
                      const Icon(Icons.keyboard_arrow_down, size: 18),
                    ],
                  ),
                ),
              ),
              _ => const SizedBox.shrink(),
            };
          },
        ),
        const SizedBox(width: 8),
      ],
    );
  }
}

class _RouteDetailLoading extends StatelessWidget {
  const _RouteDetailLoading();

  @override
  Widget build(BuildContext context) {
    // Using dummy data for skeleton loading
    final dummyRoute = Routes(
      name: "0042",
      id: 42,
      totalDistanceText: "8.7 km",
      totalDurationText: "39 min",
      totalStops: 6,
      totalStudents: 40,
      vehicle: Vehicle(capacity: 64),
      stops: List.generate(
        6,
        (index) => Stop(
          name: "Stop ${index + 1}",
          id: index + 1,
          latitude: "0.0",
          longitude: "0.0",
          studentIds: List.generate(3, (i) => i),
          studentsCount: 3,
          students: List.generate(
            3,
            (i) => RideStudent(
              student: StudentInfo(
                fullName: "Student $i",
                grade: "Grade ${5 + (i % 3)}",
                gradeSection: Grade(grade: "A"),
              ),
            ),
          ),
        ),
      ),
    );

    return Skeletonizer(
      enabled: true,
      child: _RouteDetailContent(routeDetail: dummyRoute),
    );
  }
}

class _RouteDetailContent extends StatelessWidget {
  final Routes routeDetail;

  const _RouteDetailContent({
    required this.routeDetail,
  });

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Column(
        children: [
          // Route Schedule Section
          _RouteScheduleSection(routeDetail: routeDetail),

          // Tab Bar
          const TabBar(
            labelColor: Colors.green,
            indicatorColor: Colors.green,
            unselectedLabelColor: Colors.grey,
            tabAlignment: TabAlignment.start,
            isScrollable: true,
            tabs: [
              Tab(text: 'Stops'),
              Tab(text: 'Students'),
              Tab(text: 'Calendar'),
              Tab(text: 'Rides'),
            ],
          ),

          // Tab Views
          Expanded(
            child: TabBarView(
              children: [
                _StopsTab(routeDetail: routeDetail),
                const Center(child: Text('Students Tab')),
                const Center(child: Text('Calendar Tab')),
                const Center(child: Text('Rides Tab')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RouteInfoSection extends StatelessWidget {
  final Routes routeDetail;

  const _RouteInfoSection({required this.routeDetail});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green),
      ),
      child: const Text(
        'Active',
        style: TextStyle(
            color: Colors.green, fontWeight: FontWeight.w500, fontSize: 13),
      ),
    );
  }
}

class _RouteScheduleSection extends StatelessWidget {
  final Routes routeDetail;

  const _RouteScheduleSection({required this.routeDetail});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildInfoRow(
            'Effective',
            'Duration',
            'Distance',
            'Stops',
            'Students',
            'Avail. seats',
            'Equipment needed',
          ),
          const SizedBox(height: 4),
          _buildValueRow(
            'Mon, Aug 14, 2025',
            '${routeDetail.totalDurationText}',
            '${routeDetail.totalDistanceText}',
            '${routeDetail.totalStops}',
            '${routeDetail.totalStudents}',
            '${routeDetail.vehicle?.capacity ?? 0}',
            'Yes Show equipment',
          ),
          const SizedBox(height: 16),
          _buildScheduleTable(routeDetail.schedule, routeDetail.driver),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String effective,
    String duration,
    String distance,
    String stops,
    String students,
    String availSeats,
    String equipment,
  ) {
    return Row(
      children: [
        _infoLabel(effective, 2),
        _infoLabel(duration, 1),
        _infoLabel(distance, 1),
        _infoLabel(stops, 1),
        _infoLabel(students, 1),
        _infoLabel(availSeats, 1),
        _infoLabel(equipment, 2),
      ],
    );
  }

  Widget _buildValueRow(
    String effective,
    String duration,
    String distance,
    String stops,
    String students,
    String availSeats,
    String equipment,
  ) {
    return Row(
      children: [
        _infoValue(effective, 2),
        _infoValue(duration, 1),
        _infoValue(distance, 1),
        _infoValue(stops, 1),
        _infoValue(students, 1),
        _infoValue(availSeats, 1),
        _infoValue(equipment, 2, color: Colors.blue),
      ],
    );
  }

  Widget _infoLabel(String text, int flex) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.grey,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _infoValue(String text, int flex, {Color? color}) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          color: color,
        ),
      ),
    );
  }

  Widget _buildScheduleTable(Schedule? schedule, Driver? driver) {
    return Table(
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      columnWidths: const {
        0: FlexColumnWidth(1),
        1: FlexColumnWidth(1),
        2: FlexColumnWidth(1),
        3: FlexColumnWidth(1),
        4: FlexColumnWidth(1),
        5: FlexColumnWidth(1),
        6: FlexColumnWidth(1),
      },
      children: [
        TableRow(
          children: [
            _tableHeader(''),
            _tableHeader('Sun'),
            _tableHeader('Mon'),
            _tableHeader('Tue'),
            _tableHeader('Wed'),
            _tableHeader('Thu'),
            _tableHeader('Fri'),
            _tableHeader('Sat'),
          ],
        ),
        TableRow(
          children: [
            _tableHeader('Start'),
            _tableCell('N/A'),
            _tableCell('2:30 PM ISD'),
            _tableCell('2:30 PM ISD'),
            _tableCell('N/A'),
            _tableCell('2:30 PM ISD'),
            _tableCell('2:30 PM ISD'),
            _tableCell('N/A'),
          ],
        ),
        TableRow(
          children: [
            _tableHeader('Driver'),
            _tableCell('N/A'),
            _tableCell('Johan Deo'),
            _tableCell('Johan Deo'),
            _tableCell('N/A'),
            _tableCell('Johan Deo'),
            _tableCell('Johan Deo'),
            _tableCell('N/A'),
          ],
        ),
      ],
    );
  }

  Widget _tableHeader(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 14,
        ),
      ),
    );
  }

  Widget _tableCell(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 14,
        ),
      ),
    );
  }
}

class _StopsTab extends StatelessWidget {
  final Routes routeDetail;

  const _StopsTab({required this.routeDetail});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Timeline view - left side
        Expanded(
          child: Column(
            children: [
              // Day selection buttons
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
                        .mapIndexed((index, e) =>
                        _dayButton(e, DateTime.now().weekday % 7 == index))
                        .toList()),
              ),
              Expanded(child: _buildStopsTimeline())
            ],
          ),
        ),

        // Map view - right side
        Expanded(
          child: Stack(
            children: [
              _buildMapViewSafe(routeDetail),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[800],
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Route Map'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('Stop Photos'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () {},
                    child: const Text('Street View'),
                  ),
                ],
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _dayButton(String day, bool isSelected) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6.0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color:
              isSelected ? Colors.green.withValues(alpha: 0.2) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
              color: isSelected ? Colors.green : Colors.grey.shade300),
        ),
        child: Text(
          day,
          style: TextStyle(
              color: isSelected ? Colors.green : Colors.black,
              fontWeight: FontWeight.w500,
              fontSize: 13),
        ),
      ),
    );
  }

  Widget _buildStopsTimeline() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Timeline.tileBuilder(
        theme: TimelineThemeData(
          nodePosition: 0,
          color: Colors.grey.shade300,
          indicatorTheme: const IndicatorThemeData(
            position: 0,
            size: 20.0,
          ),
          connectorTheme: const ConnectorThemeData(
            thickness: 2.5,
          ),
        ),
        builder: TimelineTileBuilder.connected(
          connectionDirection: ConnectionDirection.before,
          itemCount: routeDetail.stops.length,
          contentsBuilder: (_, index) {
            final stop = routeDetail.stops[index];
            final stopIndex = index + 1;
            final isFirstStop = stopIndex == 1;
            final hasPickups = stop.studentsCount > 0;

            return Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 0, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stop.name ?? 'Stop $stopIndex',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    isFirstStop
                        ? 'Picked up ${stop.studentsCount} students'
                        : 'Dropoff ${stop.studentsCount} students',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 8),

                  // Instructions
                  if (isFirstStop) ...[
                    const Text(
                      'Instructions',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Text('Ensure vehicles are near to student location'),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('Wait time '),
                        const Text(
                          '15 mins',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 24),
                        const Text('Scheduled '),
                        const Text(
                          '2:30 PM ISD',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Text('Pickup '),
                        const Text(
                          '18 Students',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],

                  // Show students if any
                  if (hasPickups) ...[
                    const SizedBox(height: 12),
                    ...stop.students
                        .map((student) => _buildStudentItem(student))
                        .toList(),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Show all 11 students'),
                    ),
                  ],

                  // Show distance and schedule for second stop
                  if (stopIndex == 2) ...[
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        const Text('0.8 km'),
                        const SizedBox(width: 8),
                        const Text('scheduled '),
                        const Text(
                          '2:42 PM ISD',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
          indicatorBuilder: (_, index) {
            final stopIndex = index + 1;
            final isFirstStop = stopIndex == 1;

            return DotIndicator(
              size: 40,
              color: isFirstStop ? Colors.green : Colors.orange,
              border: Border.all(color: Colors.white, width: 2),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
          connectorBuilder: (_, index, type) {
            return SolidLineConnector(
              color: Colors.grey.shade300,
              thickness: 2.5,
            );
          },
        ),
      ),
    );
  }

  // Safe map view to handle invalid coordinates
  Widget _buildMapViewSafe(Routes routeDetail) {
    try {
      double lat = double.tryParse(routeDetail.depotLatitude ?? "") ?? 0.0;
      double lng = double.tryParse(routeDetail.depotLongitude ?? "") ?? 0.0;

      return MapWithRoutesWidget(
        stops: routeDetail.stops,
        origin: LatLng(lat, lng),
        destination: LatLng(lat, lng),
      );
    } catch (e) {
      // Fallback when map can't be displayed
      return Container(
        decoration: BoxDecoration(
          color: Colors.grey[200],
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Center(
          child: Text('Map unavailable - invalid coordinates'),
        ),
      );
    }
  }

  Widget _buildStudentItem(RideStudent student) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Assets.icons.avatar.svg(width: 20, height: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  student.student?.fullName ?? "Student Name",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  "Grade ${student.student?.grade ?? ''} ${student.student?.gradeSection ?? ''}",
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {},
            child: const Text('Student details'),
          ),
        ],
      ),
    );
  }

  Widget _buildMapView(Routes routeDetail) {
    // This would be integrated with Google Maps in the actual implementation

    return MapWithRoutesWidget(
      stops: routeDetail.stops,
      origin: LatLng(double.parse(routeDetail.depotLatitude ?? "0.0"),
          double.parse(routeDetail.depotLongitude ?? "0.0")),
      destination: LatLng(double.parse(routeDetail.depotLatitude ?? "0.0"),
          double.parse(routeDetail.depotLongitude ?? "0.0")),
    );
    // return Container(
    //   decoration: BoxDecoration(
    //     color: Colors.grey[200],
    //     borderRadius: BorderRadius.circular(8),
    //   ),
    //   child: Stack(
    //     children: [
    //       // Placeholder for Google Maps
    //       const Center(
    //         child: Text('Route Map View'),
    //       ),
    //
    //       // Map controls - bottom right
    //       Positioned(
    //         right: 16,
    //         bottom: 16,
    //         child: Column(
    //           children: [
    //             Container(
    //               width: 40,
    //               height: 40,
    //               decoration: BoxDecoration(
    //                 color: Colors.white,
    //                 shape: BoxShape.circle,
    //                 boxShadow: [
    //                   BoxShadow(
    //                     color: Colors.black.withOpacity(0.1),
    //                     blurRadius: 4,
    //                     offset: const Offset(0, 2),
    //                   ),
    //                 ],
    //               ),
    //               child: const Icon(Icons.add),
    //             ),
    //             const SizedBox(height: 8),
    //             Container(
    //               width: 40,
    //               height: 40,
    //               decoration: BoxDecoration(
    //                 color: Colors.white,
    //                 shape: BoxShape.circle,
    //                 boxShadow: [
    //                   BoxShadow(
    //                     color: Colors.black.withOpacity(0.1),
    //                     blurRadius: 4,
    //                     offset: const Offset(0, 2),
    //                   ),
    //                 ],
    //               ),
    //               child: const Icon(Icons.remove),
    //             ),
    //             const SizedBox(height: 8),
    //             Container(
    //               width: 40,
    //               height: 40,
    //               decoration: BoxDecoration(
    //                 color: Colors.white,
    //                 shape: BoxShape.circle,
    //                 boxShadow: [
    //                   BoxShadow(
    //                     color: Colors.black.withOpacity(0.1),
    //                     blurRadius: 4,
    //                     offset: const Offset(0, 2),
    //                   ),
    //                 ],
    //               ),
    //               child: const Icon(Icons.gps_fixed),
    //             ),
    //             const SizedBox(height: 8),
    //             Container(
    //               width: 40,
    //               height: 40,
    //               decoration: BoxDecoration(
    //                 color: Colors.white,
    //                 shape: BoxShape.circle,
    //                 boxShadow: [
    //                   BoxShadow(
    //                     color: Colors.black.withOpacity(0.1),
    //                     blurRadius: 4,
    //                     offset: const Offset(0, 2),
    //                   ),
    //                 ],
    //               ),
    //               child: const Icon(Icons.fullscreen),
    //             ),
    //           ],
    //         ),
    //       ),
    //     ],
    //   ),
    // );
  }
}
