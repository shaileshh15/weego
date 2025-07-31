import 'package:flutter/material.dart';
import '../services/progressive_route_manager.dart';

class RouteSegmentInfoPanel extends StatelessWidget {
  const RouteSegmentInfoPanel({
    super.key,
    required this.routeSegments,
    required this.activeSegmentIndex,
    required this.distanceToNextStop,
    required this.vehicleSpeed,
  });

  final List<RouteSegment> routeSegments;
  final int activeSegmentIndex;
  final double distanceToNextStop;
  final double vehicleSpeed;

  @override
  Widget build(BuildContext context) {
    if (routeSegments.isEmpty || activeSegmentIndex >= routeSegments.length) {
      return const SizedBox.shrink();
    }

    final activeSegment = routeSegments[activeSegmentIndex];
    final estimatedArrival = _calculateEstimatedArrival();

    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Active Segment Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'ACTIVE SEGMENT',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                'Segment ${activeSegmentIndex + 1}/${routeSegments.length}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Distance and ETA Row
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.location_on,
                  title: 'Distance',
                  value: _formatDistance(distanceToNextStop),
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.access_time,
                  title: 'ETA',
                  value: estimatedArrival,
                  color: Colors.green,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Speed and Lane Info
          Row(
            children: [
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.speed,
                  title: 'Speed',
                  value: '${vehicleSpeed.toInt()} km/h',
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInfoCard(
                  icon: Icons.alt_route,
                  title: 'Route',
                  value: '${(activeSegment.distance / 1000).toStringAsFixed(1)} km',
                  color: Colors.purple,
                ),
              ),
            ],
          ),

          // Lane Guidance Preview
          if (activeSegment.laneGuidance.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildLaneGuidancePreview(activeSegment.laneGuidance),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: color.withOpacity(0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLaneGuidancePreview(List<LaneGuidance> laneGuidance) {
    final upcomingGuidance = laneGuidance.take(2).toList();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.indigo.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.indigo.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.navigation, color: Colors.indigo, size: 16),
              const SizedBox(width: 6),
              const Text(
                'Upcoming Guidance',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.indigo,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...upcomingGuidance.map((guidance) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: _getLaneColor(guidance.recommendedLane),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    guidance.recommendedLane.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 8,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    guidance.instruction,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Colors.indigo,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${(guidance.distance / 1000).toStringAsFixed(1)}km',
                  style: const TextStyle(
                    fontSize: 9,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  String _formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.toInt()} m';
    } else {
      return '${(distanceInMeters / 1000).toStringAsFixed(1)} km';
    }
  }

  String _calculateEstimatedArrival() {
    if (vehicleSpeed <= 0 || distanceToNextStop <= 0) {
      return '--:--';
    }

    final speedMs = vehicleSpeed * 1000 / 3600; // Convert km/h to m/s
    final timeInSeconds = distanceToNextStop / speedMs;
    final timeInMinutes = timeInSeconds / 60;

    if (timeInMinutes < 60) {
      return '${timeInMinutes.toInt()} min';
    } else {
      final hours = timeInMinutes / 60;
      final remainingMinutes = timeInMinutes % 60;
      return '${hours.toInt()}h ${remainingMinutes.toInt()}m';
    }
  }

  Color _getLaneColor(String lane) {
    switch (lane.toLowerCase()) {
      case 'left':
        return Colors.orange;
      case 'right':
        return Colors.green;
      case 'center':
      default:
        return Colors.blue;
    }
  }
}