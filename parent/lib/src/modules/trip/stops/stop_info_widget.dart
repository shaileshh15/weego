
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

class StopInfoWidget extends StatelessWidget {
  final RideDetail trip;

  const StopInfoWidget({
    super.key,
    required this.trip,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildNextStopInfo(trip),
        const SizedBox(height: 20),
        _buildTripTimeline(),
      ],
    );
  }

  Widget _buildNextStopInfo(RideDetail trip) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Green minutes box
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "15",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Mins',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Stop information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Next stop',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                const Text(
                  '980 Guy R Brewer Blvd',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Text(
                  '2 Stop away • ETA 8:15 Am',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
                Text(
                  trip.driver?.vehicle?.numberPlate ?? 'MH 12 AR 4568',
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          // Camera icon button
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              icon: const Icon(
                Icons.videocam_outlined,
                color: Colors.green,
                size: 28,
              ),
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripTimeline() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Pickup stop
          _buildTimelineStop(
            icon: Icons.circle_outlined,
            iconColor: Colors.green,
            title: 'Pickup',
            address: '561 green ave',
            student: 'Alka',
            scheduleTime: '8:10 AM',
            actualTime: '8:09 AM',
            showDivider: true,
            studentImage: 'https://example.com/alka.jpg',
          ),

          // Dropoff stop
          _buildTimelineStop(
            icon: Icons.location_on_outlined,
            iconColor: Colors.orange,
            title: 'Dropoff',
            address: 'Hamilton Middle school',
            subAddress: '341 Hmilton Dr',
            student: 'Alka',
            scheduleTime: '8:25 AM',
            currentEta: '8:10 AM',
            studentImage: 'https://example.com/alka.jpg',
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
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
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
                      fontSize: 14,
                    ),
                  ),
                  if (subAddress != null)
                    Text(
                      subAddress,
                      style: TextStyle(
                        fontSize: 14,
                      ),
                    ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundImage: NetworkImage(studentImage ?? ''),
                        child: studentImage == null ? const Icon(Icons.person) : null,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        student,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Right side with times
          SizedBox(
            width: 120,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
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
                  if (actualTime != null) ...[
                    const SizedBox(height: 10),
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
          ),
        ],
      ),
    );
  }
}