import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:parent/src/resource/generated/assets.gen.dart';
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

    return Timeline.tileBuilder(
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
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              if (tripStudent.student?.fullName != null) ...[
                Row(
                  spacing: 12,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: NetworkImage(
                                  tripStudent.student?.profileImage ?? "https://cdn.pixabay.com/photo/2024/02/12/17/23/ai-generated-8569065_1280.jpg"),
                    ),
                    Column(
                      spacing: 4,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tripStudent.student?.fullName ?? "",
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          "${tripStudent.student?.latitude}  ${tripStudent.student!.longitude}",
                          style: const TextStyle(
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
              _buildTripTimeline(tripStudent),
            ],
          );
        },
        // indicatorBuilder: (_, index) {
        //   final stop = ride.stops[index];
        //   Color color =
        //       stop.isPickUp(studentId) ? Colors.green : Colors.orange;
        //
        //   return DotIndicator(
        //     color: color,
        //     child: Icon(
        //       stop.isPickUp(studentId)
        //           ? Icons.location_on
        //           : Icons.location_off,
        //       color: Colors.white,
        //       size: 16,
        //     ),
        //   );
        // },
        connectorBuilder: (_, index, connectorType) {
          return SolidLineConnector(
            color: Colors.grey[300],
            thickness: 2,
          );
        },
      ),
    );
  }

  Widget _buildTripTimeline(RideStudent student) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Column(
        children: [
          // Pickup stop
          _buildTimelineStop(
            icon: Icons.location_on_outlined,
            iconColor: Colors.green,
            title: 'Pickup',
            address: "${student.student?.latitude}\n${student.student?.longitude}",
            student: student.student?.fullName ?? "",
            scheduleTime: "8:00 AM",
            actualTime: '8:09 AM',
            showDivider: true,
            studentImage: 'https://cdn.pixabay.com/photo/2024/02/12/17/23/ai-generated-8569065_1280.jpg',
          ),
          // Dropoff stop
          _buildTimelineStop(
            icon: Icons.location_on_outlined,
            iconColor: Colors.orange,
            title: 'Dropoff',
            address: "${student.latitude}\n${student.longitude}",
            student: student.student?.fullName ?? "",
            scheduleTime: "2:00 AM",
            currentEta: '2:10 AM',
            studentImage: 'https://cdn.pixabay.com/photo/2024/02/12/17/23/ai-generated-8569065_1280.jpg',
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineStop({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String address,
    String? subAddress,
    required String student,
    String? scheduleTime,
    String? actualTime,
    String? currentEta,
    required bool showDivider,
    String? studentImage,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left side with icon and vertical line
          SizedBox(
            width: 50,
            child: Column(
              children: [
                Icon(
                  icon,
                  color: iconColor,
                  size: 30,
                ),
                if (showDivider)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Colors.grey.shade300,
                    ),
                  ),
              ],
            ),
          ),

          // Middle section with stop details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  address,
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                if (subAddress != null)
                  Text(
                    subAddress,
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                  ),
                const SizedBox(height: 10),
              ],
            ),
          ),

          // Right side with times
          SizedBox(
            width: 120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: 4,
              children: [
                if (scheduleTime != null) ...[
                  const Text(
                    'Scheduled',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    scheduleTime,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
                //SizedBox(height: 10),
                if (actualTime != null) ...[
                  const Text(
                    'Actual',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    actualTime,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
                if (currentEta != null) ...[
                  const SizedBox(height: 10),
                  const Text(
                    'Current ETA',
                    style: TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    currentEta,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

}
