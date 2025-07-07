import 'package:flutter/material.dart';
import 'package:domain/domain.dart';

class NavigationInfoPanel extends StatelessWidget {
  const NavigationInfoPanel({
    super.key,
    required this.rideDetail,
    required this.currentStopIndex,
    required this.studentsAtCurrentStop,
    required this.isNavigationActive,
    required this.hasArrivedAtCurrentStop,
    required this.onStartTrip,
    required this.onEndTrip,
    required this.onShowStudents,
    required this.onMarkStopCompleted,
    required this.onProceedToNext,
  });

  final RideDetail rideDetail;
  final int currentStopIndex;
  final List<RideStudent> studentsAtCurrentStop;
  final bool isNavigationActive;
  final bool hasArrivedAtCurrentStop;
  final VoidCallback onStartTrip;
  final VoidCallback onEndTrip;
  final VoidCallback onShowStudents;
  final VoidCallback onMarkStopCompleted;
  final VoidCallback onProceedToNext;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Trip header
                _buildTripHeader(context),
                const SizedBox(height: 16),

                // Progress indicator
                _buildProgressIndicator(context),
                const SizedBox(height: 16),

                // Next stop info (when navigating)
                if (isNavigationActive && currentStopIndex < rideDetail.stops.length)
                  ...[
                    _buildNextStopInfo(context),
                    const SizedBox(height: 16),
                  ],

                // Student summary
                _buildStudentSummary(context),
                const SizedBox(height: 16),

                // Action buttons
                _buildActionButtons(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTripHeader(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isNavigationActive ? Icons.navigation : Icons.directions_bus,
            color: Theme.of(context).primaryColor,
            size: 24,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                rideDetail.route?.name ?? 'Route ${rideDetail.id}',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Vehicle: ${rideDetail.vehicle?.vehicleNumber ?? 'N/A'}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
        _buildStatusChip(context),
      ],
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color color;
    String text;
    IconData icon;

    if (!isNavigationActive) {
      color = Colors.grey;
      text = 'Ready';
      icon = Icons.play_circle_outline;
    } else if (hasArrivedAtCurrentStop) {
      color = Colors.green;
      text = 'Arrived';
      icon = Icons.check_circle;
    } else {
      color = Colors.blue;
      text = 'En Route';
      icon = Icons.navigation;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context) {
    final progress = (currentStopIndex + 1) / rideDetail.stops.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Route Progress',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${currentStopIndex + 1} of ${rideDetail.stops.length} stops',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(
            Theme.of(context).primaryColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStudentSummary(BuildContext context) {
    final pickupCount = studentsAtCurrentStop.where((rs) => rs.pickupStop != null).length;
    final dropoffCount = studentsAtCurrentStop.where((rs) => rs.dropOffStop != null).length;

    return InkWell(
      onTap: onShowStudents,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            const Icon(Icons.people, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${studentsAtCurrentStop.length} students at this stop',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  if (pickupCount > 0 || dropoffCount > 0)
                    Text(
                      '${pickupCount > 0 ? '$pickupCount pickup' : ''}'
                      '${pickupCount > 0 && dropoffCount > 0 ? ', ' : ''}'
                      '${dropoffCount > 0 ? '$dropoffCount drop-off' : ''}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    if (!isNavigationActive) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: onStartTrip,
          icon: const Icon(Icons.navigation),
          label: const Text('Start Navigation'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    }

    if (hasArrivedAtCurrentStop) {
      final isLastStop = currentStopIndex >= rideDetail.stops.length - 1;

      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onShowStudents,
                  icon: const Icon(Icons.people),
                  label: const Text('View Students'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onMarkStopCompleted,
                  icon: const Icon(Icons.check),
                  label: const Text('Complete Stop'),
                ),
              ),
            ],
          ),
          if (!isLastStop) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onProceedToNext,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Proceed to Next Stop'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onEndTrip,
                icon: const Icon(Icons.stop),
                label: const Text('End Trip'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ],
      );
    }

    // Navigation in progress - simplified buttons
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              flex: 2,
              child: OutlinedButton.icon(
                onPressed: onShowStudents,
                icon: const Icon(Icons.people),
                label: const Text('View Students'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onEndTrip,
                icon: const Icon(Icons.stop, size: 18),
                label: const Text('End'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNextStopInfo(BuildContext context) {
    final currentStop = rideDetail.stops[currentStopIndex];
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: hasArrivedAtCurrentStop ? Colors.green[50] : Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasArrivedAtCurrentStop ? Colors.green[200]! : Colors.blue[200]!,
        ),
      ),
      child: Row(
        children: [
          Icon(
            hasArrivedAtCurrentStop ? Icons.location_on : Icons.directions,
            color: hasArrivedAtCurrentStop ? Colors.green : Colors.blue,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hasArrivedAtCurrentStop ? 'Current Stop' : 'Next Stop',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  currentStop.name.isNotEmpty ? currentStop.name : 'Stop ${currentStopIndex + 1}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          if (hasArrivedAtCurrentStop)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'ARRIVED',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
