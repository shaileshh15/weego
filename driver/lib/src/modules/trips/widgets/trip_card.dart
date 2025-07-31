// modules/trips/widgets/trip_card.dart
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

class TripCard extends StatelessWidget {
  final Trip trip;
  final bool isExpanded;
  final bool isHighlighted;
  final VoidCallback? onTap;
  final VoidCallback? onStartRide;

  const TripCard({
    super.key,
    required this.trip,
    this.isExpanded = false,
    this.isHighlighted = false,
    this.onTap,
    this.onStartRide,
  });

  @override
  Widget build(BuildContext context) {
    Color statusColor;

    switch (trip.status) {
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
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        border: isHighlighted ? Border.all(color: Colors.blue, width: 2) : null,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        color: Colors.white,
      ),
      child: Column(
        children: [
          InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.route, color: Colors.blue, size: 24),
                      const SizedBox(width: 8),
                      Text(
                        'Today\'s Routes for ${trip.route?.name}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey,
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        isExpanded
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        color: Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.directions_bus,
                          color: Colors.grey, size: 20),
                      const SizedBox(width: 4),
                      Text(
                        'Vehicle ${trip.vehicle?.name}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),

                  // Text(
                  //   'Route 1: ${trip.route?.startLocation} to ${trip.endLocation}',
                  //   style: const TextStyle(
                  //     fontSize: 18,
                  //     fontWeight: FontWeight.bold,
                  //   ),
                  // ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        'Date: ${trip.scheduledAt}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.access_time,
                          size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        'Time: ${trip.timing}',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.straighten,
                          size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        'Distance: ${trip.route?.totalDistanceText} KM',
                        style: const TextStyle(fontSize: 16),
                      ),
                      const SizedBox(width: 8),
                      const Text('|'),
                      const SizedBox(width: 8),
                      const Icon(Icons.people, size: 18, color: Colors.grey),
                      const SizedBox(width: 4),
                      // Text(
                      //   'Student Count: ${trip.studentCount}',
                      //   style: const TextStyle(fontSize: 16),
                      // ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.timelapse, size: 18, color: Colors.red),
                      const SizedBox(width: 4),
                      Text(
                        'ETA: ${trip.route?.totalDurationText} Minutes',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            trip.status.toTitleCase,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: statusColor.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            trip.tripType.toTitleCase,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded) ...[
            const SizedBox(height: 8),
            // SizedBox(
            //   height: 240,
            //   child: TripMapView(
            //     tripCoordinates: trip.tripCoordinates,
            //     startLocation: trip.startLocation,
            //     endLocation: trip.endLocation,
            //   ),
            // ),
            const SizedBox(height: 16),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: ElevatedButton(
                onPressed: onStartRide ,//trip.canStartRide ? onStartRide : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: trip.canStartRide
                      ? (trip.status == 'started' ? Colors.orange : Colors.green)
                      : Colors.grey,
                  //minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  _getButtonText(),
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  String _getButtonText() {
    if (trip.status == 'started') {
      return "Continue Ride";
    } else if (trip.status == 'ended' || trip.status == 'completed') {
      return "Trip completed";
    } else if (!trip.canStartRide) {
      return "Wait for your turn";
    } else {
      return "Start Ride";
    }
  }
}
