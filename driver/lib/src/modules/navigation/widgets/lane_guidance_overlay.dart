import 'package:flutter/material.dart';
import '../services/progressive_route_manager.dart';

class LaneGuidanceOverlay extends StatelessWidget {
  const LaneGuidanceOverlay({
    super.key,
    required this.activeSegment,
    required this.currentLane,
    required this.vehicleSpeed,
  });

  final RouteSegment activeSegment;
  final String currentLane;
  final double vehicleSpeed;

  @override
  Widget build(BuildContext context) {
    if (activeSegment.laneGuidance.isEmpty) {
      return const SizedBox.shrink();
    }

    final nextGuidance = activeSegment.laneGuidance.first;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.8),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Lane Visual Indicator
          _buildLaneVisualIndicator(),
          
          const SizedBox(height: 12),
          
          // Navigation Instruction
          Row(
            children: [
              Icon(
                _getManeuverIcon(nextGuidance.maneuver),
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nextGuidance.instruction,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'in ${_formatDistance(nextGuidance.distance)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Current Speed and Lane Info
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSpeedIndicator(),
              _buildCurrentLaneIndicator(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLaneVisualIndicator() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Left Lane
        _buildLaneMarker(
          'LEFT',
          currentLane == 'left',
          activeSegment.laneGuidance.any((g) => g.recommendedLane == 'left'),
        ),
        
        const SizedBox(width: 8),
        
        // Center Lane
        _buildLaneMarker(
          'CENTER',
          currentLane == 'center',
          activeSegment.laneGuidance.any((g) => g.recommendedLane == 'center'),
        ),
        
        const SizedBox(width: 8),
        
        // Right Lane
        _buildLaneMarker(
          'RIGHT',
          currentLane == 'right',
          activeSegment.laneGuidance.any((g) => g.recommendedLane == 'right'),
        ),
      ],
    );
  }

  Widget _buildLaneMarker(String laneName, bool isCurrent, bool isRecommended) {
    Color borderColor;
    Color backgroundColor;
    Color textColor;

    if (isCurrent && isRecommended) {
      // Current lane and recommended - green
      borderColor = Colors.green;
      backgroundColor = Colors.green.withOpacity(0.3);
      textColor = Colors.green;
    } else if (isCurrent) {
      // Current lane but not recommended - blue
      borderColor = Colors.blue;
      backgroundColor = Colors.blue.withOpacity(0.3);
      textColor = Colors.blue;
    } else if (isRecommended) {
      // Recommended but not current - orange
      borderColor = Colors.orange;
      backgroundColor = Colors.orange.withOpacity(0.3);
      textColor = Colors.orange;
    } else {
      // Neither current nor recommended - grey
      borderColor = Colors.grey;
      backgroundColor = Colors.grey.withOpacity(0.2);
      textColor = Colors.grey;
    }

    return Container(
      width: 60,
      height: 40,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border.all(color: borderColor, width: 2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(
        child: Text(
          laneName,
          style: TextStyle(
            color: textColor,
            fontSize: 8,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.speed, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            '${vehicleSpeed.toInt()} km/h',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentLaneIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.alt_route, color: Colors.white, size: 16),
          const SizedBox(width: 6),
          Text(
            '${currentLane.toUpperCase()} LANE',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getManeuverIcon(String maneuver) {
    switch (maneuver.toLowerCase()) {
      case 'turn-left':
        return Icons.turn_left;
      case 'turn-right':
        return Icons.turn_right;
      case 'turn-slight-left':
        return Icons.turn_slight_left;
      case 'turn-slight-right':
        return Icons.turn_slight_right;
      case 'keep-left':
        return Icons.subdirectory_arrow_left;
      case 'keep-right':
        return Icons.subdirectory_arrow_right;
      case 'u-turn':
        return Icons.u_turn_left;
      case 'straight':
        return Icons.straight;
      case 'ramp-left':
        return Icons.ramp_left;
      case 'ramp-right':
        return Icons.ramp_right;
      case 'merge':
        return Icons.merge;
      case 'fork-left':
        return Icons.call_split;
      case 'fork-right':
        return Icons.call_split;
      case 'roundabout-left':
      case 'roundabout-right':
        return Icons.roundabout_left;
      default:
        return Icons.navigation;
    }
  }

  String _formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.toInt()} m';
    } else {
      return '${(distanceInMeters / 1000).toStringAsFixed(1)} km';
    }
  }
}