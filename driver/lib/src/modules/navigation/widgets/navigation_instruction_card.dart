import 'package:flutter/material.dart';
import 'package:domain/domain.dart';
import '../bloc/driver_navigation_bloc.dart';
import '../model/navigation_instruction.dart';

class NavigationInstructionCard extends StatelessWidget {
  const NavigationInstructionCard({
    super.key,
    this.instruction,
    required this.isPaused,
    required this.isOffRoute,
    required this.isRerouting,
    this.speedKmh,
    this.timeToNextStop,
    this.distanceToNextStop,
  });

  final NavigationInstruction? instruction;
  final bool isPaused;
  final bool isOffRoute;
  final bool isRerouting;
  final double? speedKmh;
  final Duration? timeToNextStop;
  final double? distanceToNextStop;

  @override
  Widget build(BuildContext context) {
    if (instruction == null && !isPaused && !isOffRoute && !isRerouting) {
      return _buildDefaultInstructionCard();
    }

    String instructionText;
    IconData instructionIcon;
    Color cardColor;

    if (isPaused) {
      instructionText = 'Navigation Paused';
      instructionIcon = Icons.pause_circle;
      cardColor = Colors.orange;
    } else if (isRerouting) {
      instructionText = 'Calculating new route...';
      instructionIcon = Icons.route;
      cardColor = Colors.blue;
    } else if (isOffRoute) {
      instructionText = 'Off route - Follow GPS to get back on track';
      instructionIcon = Icons.warning;
      cardColor = Colors.red;
    } else {
      instructionText = instruction?.instruction ?? 'Continue straight';
      instructionIcon = _getInstructionIcon(instruction?.maneuver);
      cardColor = Colors.blue;
    }

    return Card(
      margin: EdgeInsets.zero,
      elevation: 8,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                instructionIcon,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    instructionText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (instruction?.distanceInMeters != null)
                    Text(
                      'in ${_formatDistance(instruction!.distanceInMeters)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
            if (speedKmh != null)
              Column(
                children: [
                  Text(
                    '${speedKmh!.round()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'km/h',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDefaultInstructionCard() {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 8,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.green,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.navigation,
                color: Colors.white,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Continue to destination',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (distanceToNextStop != null && timeToNextStop != null)
                    Text(
                      '${_formatDistance(distanceToNextStop!)} • ${_formatDuration(timeToNextStop!)}',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
            if (speedKmh != null)
              Column(
                children: [
                  Text(
                    '${speedKmh!.round()}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'km/h',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }


  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.inHours > 0) {
      return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
    } else {
      return '${duration.inMinutes}m';
    }
  }

  IconData _getInstructionIcon(NavigationManeuver? maneuver) {
    switch (maneuver) {
      case NavigationManeuver.turnLeft:
        return Icons.turn_left;
      case NavigationManeuver.turnRight:
        return Icons.turn_right;
      case NavigationManeuver.uTurn:
        return Icons.u_turn_left;
      case NavigationManeuver.merge:
        return Icons.merge;
      case NavigationManeuver.exit:
        return Icons.exit_to_app;
      case NavigationManeuver.continue_:
        return Icons.straight;
      case NavigationManeuver.arrive:
        return Icons.location_on;
      case NavigationManeuver.goStraight:
      default:
        return Icons.navigation;
    }
  }
}
