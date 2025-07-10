import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import '../bloc/driver_navigation_bloc.dart';

class NavigationInstructionCard extends StatelessWidget {
  const NavigationInstructionCard({
    super.key,
    required this.instruction,
    this.isPaused = false,
    this.isOffRoute = false,
    this.isRerouting = false,
    this.speedKmh,
  });

  final NavigationInstruction instruction;
  final bool isPaused;
  final bool isOffRoute;
  final bool isRerouting;
  final double? speedKmh;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor.withOpacity(0.1),
              Colors.white,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            // Direction icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Icon(
                _getDirectionIcon(instruction.maneuver),
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            // Instruction details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    instruction.instruction,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.straighten,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDistance(instruction.distanceInMeters),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(
                        Icons.access_time,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDuration(instruction.timeToInstruction),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      if (speedKmh != null) ...[
                        const SizedBox(width: 16),
                        Icon(
                          Icons.speed,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${speedKmh!.round()} km/h',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            // Direction indicator
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                instruction.direction,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getDirectionIcon(NavigationManeuver? maneuver) {
    switch (maneuver) {
      case NavigationManeuver.turnLeft:
        return Icons.turn_left;
      case NavigationManeuver.turnRight:
        return Icons.turn_right;
      case NavigationManeuver.goStraight:
        return Icons.straight;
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
      case NavigationManeuver.roundabout:
        return Icons.roundabout_left;
      case NavigationManeuver.fork:
        return Icons.call_split;
      case NavigationManeuver.keepLeft:
        return Icons.turn_slight_left;
      case NavigationManeuver.keepRight:
        return Icons.turn_slight_right;
      default:
        return Icons.navigation;
    }
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  String _formatDuration(Duration duration) {
    if (duration.inMinutes == 0) {
      return '${duration.inSeconds} sec';
    }
    return '${duration.inMinutes} min';
  }
}
