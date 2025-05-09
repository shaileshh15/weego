import 'package:admin/src/modules/rides/stop_tab/stop_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:timelines_plus/timelines_plus.dart';

import '../../map/map_widget.dart';

class StopTabWidget extends StatelessWidget {
  const StopTabWidget(
      {super.key,
      required this.scrollController,
      required this.rideId,
      required this.stops,
      required this.students,
      required this.rideDetail});

  final ScrollController scrollController;
  final int rideId;
  final List<Stop> stops;
  final RideDetail rideDetail;

  final List<RideStudent> students;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<StopBloc>()
        ..add(StopEvent.withAllStops(stops, students)),
      child: BlocBuilder<StopBloc, StopState>(
        builder: (context, state) {
          return state.when(
            initial: () => const Center(child: Text('Loading...')),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (message) => Center(child: Text('Error: $message')),
            loaded: (ride) {
              return _buildTimelineView(ride, scrollController);
            },
          );
        },
      ),
    );
  }

  Widget _buildTimelineView(
      RideRoutes ride, ScrollController scrollController) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Timeline.tileBuilder(
              controller: scrollController,
              theme: TimelineThemeData(
                nodePosition: 0.15,
                connectorTheme: const ConnectorThemeData(
                  thickness: 2.5,
                  color: Colors.grey,
                ),
                indicatorTheme: const IndicatorThemeData(
                  position: 0,
                  size: 30,
                ),
              ),
              builder: TimelineTileBuilder.connected(
                connectionDirection: ConnectionDirection.before,
                // itemCount: processes.length,
                // contentsAlign: ContentsAlign.basic,
                // connectionDirection: ConnectionDirection.before,

                itemCount: ride.stops.length + 1,
                // +1 for ride started
                contentsBuilder: (_, index) {
                  if (index == 0) {
                    return _buildRideStartedTimelineContent();
                  } else {
                    return _buildStopTimelineContent(ride.stops[index - 1]);
                  }
                },
                indicatorBuilder: (_, index) {
                  if (index == 0) {
                    return const DotIndicator(
                      color: Colors.green,
                      child: Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 18,
                      ),
                    );
                  } else {
                    return DotIndicator(
                      color: Colors.green,
                      child: Center(
                        child: Text(
                          '$index',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }
                },
                connectorBuilder: (_, index, connectorType) {
                  return const DashedLineConnector(
                    color: Colors.grey,
                    thickness: 1,
                    gap: 4,
                  );
                },
              ),
            ),
          ),
        ),
        // Expanded(
        //     child: BlocProvider(
        //       create: (context) =>
        //       MapsBloc()
        //         ..add(const MapsEvent.initialize()),
        //       child: MapScreen(),
        //     ))
        // Expanded(child: MapWidget(rideId: "rideId"))
        Expanded(
            child: MapWithRoutesWidget(
          stops: stops,
          origin: LatLng(double.parse(rideDetail.startLatitude ?? "0.0"),
              double.parse(rideDetail.startLongitude ?? "0.0")),
          destination: LatLng(double.parse(rideDetail.endLatitude ?? "0.0"),
              double.parse(rideDetail.endLongitude ?? "0.0")),
        ))
      ],
    );
  }

  Widget _buildRideStartedTimelineContent() {
    return const Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ride started',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            '7:51 AM IST',
            style: TextStyle(
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopTimelineContent(Stop stop) {
    return Padding(
      padding: const EdgeInsets.only(left: 16.0, right: 16.0, bottom: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                stop.id.toString(),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (stop.scheduledArrival != null)
                    Text(
                      'Scheduled ${_formatTime(stop.scheduledArrival!)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  if (stop.reachedAt != null)
                    Text(
                      'Arrived ${_formatTime(stop.reachedAt!)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  if (stop.confirmed != null)
                    Text(
                      'Confirmed ${_formatTime(stop.confirmed!)}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                ],
              ),
            ],
          ),
          SizedBox(
            height: 8,
          ),
          // Students at this stop
          ...stop.students.map((student) => _buildStudentItem(student))
        ],
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')} AM IST';
  }

  Widget _buildStudentItem(RideStudent student) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(student.student?.fullName ?? ""),
          if (student.status == 'picked_up')
            const Icon(Icons.check, color: Colors.green)
          else
            const Icon(Icons.close, color: Colors.red),
        ],
      ),
    );
  }
}
