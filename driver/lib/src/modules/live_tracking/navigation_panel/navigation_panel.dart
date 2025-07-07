import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:driver/src/services/navigation_instruction_service.dart';

class NavigationPanel extends StatelessWidget {
  final String? currentInstruction;
  final String? distanceToDestination;
  final String? estimatedTimeOfArrival;
  final String? nextRoadName;
  final Stop? nextStop;
  final double? distanceToNextTurn;
  final NavigationInstruction? navigationInstruction;

  const NavigationPanel({
    super.key,
    this.currentInstruction,
    this.distanceToDestination,
    this.estimatedTimeOfArrival,
    this.nextRoadName,
    this.nextStop,
    this.distanceToNextTurn,
    this.navigationInstruction,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Navigation instruction with icon
          if (navigationInstruction != null) ...[
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    navigationInstruction!.icon,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        navigationInstruction!.instruction,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      if (distanceToNextTurn != null)
                        Text(
                          'in ${_formatDistance(distanceToNextTurn!)}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ] else if (currentInstruction != null) ...[
            // Fallback to basic instruction
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    _getInstructionIcon(currentInstruction!),
                    color: Colors.blue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    currentInstruction!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],

          // Next stop info
          if (nextStop != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on,
                    color: Colors.orange,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Next Stop',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          nextStop!.name ?? 'Stop ${nextStop!.id}',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Distance and ETA row
          Row(
            children: [
              if (distanceToDestination != null) ...[
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.straighten,
                    label: 'Distance',
                    value: distanceToDestination!,
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              if (estimatedTimeOfArrival != null) ...[
                Expanded(
                  child: _buildInfoCard(
                    icon: Icons.access_time,
                    label: 'ETA',
                    value: estimatedTimeOfArrival!,
                    color: Colors.blue,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                value,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getInstructionIcon(String instruction) {
    final lower = instruction.toLowerCase();

    if (lower.contains('turn left') || lower.contains('left')) {
      if (lower.contains('sharp')) return Icons.turn_sharp_left;
      if (lower.contains('slight')) return Icons.turn_slight_left;
      return Icons.turn_left;
    } else if (lower.contains('turn right') || lower.contains('right')) {
      if (lower.contains('sharp')) return Icons.turn_sharp_right;
      if (lower.contains('slight')) return Icons.turn_slight_right;
      return Icons.turn_right;
    } else if (lower.contains('u-turn') || lower.contains('turn around')) {
      return Icons.u_turn_left;
    } else if (lower.contains('straight') || lower.contains('continue')) {
      return Icons.straight;
    } else if (lower.contains('arriving') || lower.contains('destination')) {
      return Icons.flag;
    } else if (lower.contains('approaching')) {
      return Icons.location_on;
    } else {
      return Icons.navigation;
    }
  }

  String _formatDistance(double distanceInMeters) {
    if (distanceInMeters < 1000) {
      return '${distanceInMeters.round()} m';
    } else {
      return '${(distanceInMeters / 1000).toStringAsFixed(1)} km';
    }
  }
}