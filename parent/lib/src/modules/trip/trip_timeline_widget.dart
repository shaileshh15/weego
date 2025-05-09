import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timelines_plus/timelines_plus.dart';

class TripTimelineWidget extends StatelessWidget {
  final RideDetail ride;
  final int studentId;

  const TripTimelineWidget({
    super.key,
    required this.ride,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat('h:mm a');

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Timeline.tileBuilder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        theme: TimelineThemeData(
          nodePosition: 0,
          color: Colors.grey,
          connectorTheme: const ConnectorThemeData(
            thickness: 2.0,
          ),
        ),
        builder: TimelineTileBuilder.connected(
          connectionDirection: ConnectionDirection.before,
          itemCount: ride.getCurrentParentStudent(studentId).length,
          contentsBuilder: (_, index) {
            final tripStudent = ride.getCurrentParentStudent(studentId)[index];
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Text(
                          //   stop.isPickUp(studentId) ? 'Pickup' : 'Dropoff',
                          //   style: TextStyle(
                          //     fontWeight: FontWeight.bold,
                          //     color: stop.isPickUp(studentId) ? Colors.green : Colors.orange,
                          //     fontSize: 16,
                          //   ),
                          // ),
                          Text(
                            tripStudent.student?.address?.addressLine1 ?? "",
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                          // if (!stop.isPickUp(studentId)) Text(tripStudent.student?.fullName ?? ""),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Scheduled',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          // Text(
                          //   timeFormat.format(stop.scheduledTime),
                          //   style: const TextStyle(
                          //     fontWeight: FontWeight.bold,
                          //     fontSize: 16,
                          //   ),
                          // ),
                          // if (stop.reachedAt != null) ...[
                          //   const SizedBox(height: 4),
                          //   Text(
                          //     'Actual',
                          //     style: TextStyle(
                          //       color: Colors.grey[600],
                          //       fontSize: 12,
                          //     ),
                          //   ),
                          //   Text(
                          //     timeFormat.format(stop.reachedAt),
                          //     style: const TextStyle(
                          //       fontWeight: FontWeight.bold,
                          //       fontSize: 16,
                          //     ),
                          //   ),
                          // ],
                        ],
                      ),
                    ],
                  ),
                  if (tripStudent.student?.fullName != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage:
                              tripStudent.student?.profileImage != null
                                  ? NetworkImage(
                                      tripStudent.student?.profileImage ?? "")
                                  : null,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tripStudent.student?.fullName ?? "",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
          indicatorBuilder: (_, index) {
            final stop = ride.stops[index];
            Color color =
                stop.isPickUp(studentId) ? Colors.green : Colors.orange;

            return DotIndicator(
              color: color,
              child: Icon(
                stop.isPickUp(studentId)
                    ? Icons.location_on
                    : Icons.location_off,
                color: Colors.white,
                size: 16,
              ),
            );
          },
          connectorBuilder: (_, index, connectorType) {
            return SolidLineConnector(
              color: Colors.grey[300],
              thickness: 2,
            );
          },
        ),
      ),
    );
  }
}
