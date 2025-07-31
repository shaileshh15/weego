import 'package:flutter/material.dart';
import 'package:domain/domain.dart';
import '../services/progressive_route_manager.dart';

class ProgressiveNavigationControls extends StatelessWidget {
  const ProgressiveNavigationControls({
    super.key,
    required this.rideDetail,
    required this.routeSegments,
    required this.activeSegmentIndex,
    required this.isNavigationActive,
    required this.isStartingTrip,
    required this.hasArrivedAtCurrentStop,
    required this.allStopsCompleted,
    required this.onStartTrip,
    required this.onCompleteStop,
    required this.onEndTrip,
  });

  final RideDetail rideDetail;
  final List<RouteSegment> routeSegments;
  final int activeSegmentIndex;
  final bool isNavigationActive;
  final bool isStartingTrip;
  final bool hasArrivedAtCurrentStop;
  final bool allStopsCompleted;
  final VoidCallback onStartTrip;
  final VoidCallback onCompleteStop;
  final VoidCallback onEndTrip;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Trip Status Header
          _buildTripStatusHeader(),
          const SizedBox(height: 16),
          
          // Control Buttons
          _buildControlButtons(),
          
          // Progress Indicators
          if (routeSegments.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildProgressIndicator(),
          ],
        ],
      ),
    );
  }

  Widget _buildTripStatusHeader() {
    String statusText;
    Color statusColor;
    IconData statusIcon;

    if (allStopsCompleted) {
      statusText = 'Trip Completed 🏁';
      statusColor = Colors.green;
      statusIcon = Icons.check_circle;
    } else if (isNavigationActive) {
      statusText = 'Navigation Active 🧭';
      statusColor = Colors.blue;
      statusIcon = Icons.navigation;
    } else if (isStartingTrip) {
      statusText = 'Starting Trip... ⏳';
      statusColor = Colors.orange;
      statusIcon = Icons.hourglass_empty;
    } else {
      statusText = 'Ready to Start 🚀';
      statusColor = Colors.orange;
      statusIcon = Icons.play_arrow;
    }

    return Row(
      children: [
        Icon(statusIcon, color: statusColor, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            statusText,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: statusColor,
            ),
          ),
        ),
        if (activeSegmentIndex < rideDetail.stops.length)
          Text(
            'Stop ${activeSegmentIndex + 1}/${rideDetail.stops.length}',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
      ],
    );
  }

  Widget _buildControlButtons() {
    if (allStopsCompleted) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onEndTrip,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text(
            'End Trip',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    if (!isNavigationActive) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: isStartingTrip ? null : onStartTrip,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: isStartingTrip
              ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    SizedBox(width: 8),
                    Text('Starting...'),
                  ],
                )
              : const Text(
                  'Start Progressive Trip',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: ElevatedButton(
            onPressed: hasArrivedAtCurrentStop ? onCompleteStop : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: hasArrivedAtCurrentStop 
                  ? Colors.green 
                  : Colors.grey.shade300,
              foregroundColor: hasArrivedAtCurrentStop 
                  ? Colors.white 
                  : Colors.grey.shade600,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: Text(
              hasArrivedAtCurrentStop 
                  ? 'Complete Stop' 
                  : 'Approaching Stop...',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 12),
        ElevatedButton(
          onPressed: onEndTrip,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red.shade100,
            foregroundColor: Colors.red.shade700,
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Icon(Icons.stop),
        ),
      ],
    );
  }

  Widget _buildProgressIndicator() {
    final completedSegments = routeSegments.where((s) => s.isCompleted).length;
    final totalSegments = routeSegments.length;
    final progress = totalSegments > 0 ? completedSegments / totalSegments : 0.0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Trip Progress',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey.shade300,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade600),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Completed: $completedSegments',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
            Text(
              'Remaining: ${totalSegments - completedSegments}',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }
}