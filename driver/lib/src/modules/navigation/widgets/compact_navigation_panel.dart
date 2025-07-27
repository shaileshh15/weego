import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:domain/domain.dart';
import '../bloc/driver_navigation_bloc.dart';

class CompactNavigationPanel extends StatelessWidget {
  const CompactNavigationPanel({
    super.key,
    required this.rideDetail,
    required this.currentStopIndex,
    required this.studentsAtCurrentStop,
    required this.isNavigationActive,
    required this.hasArrivedAtCurrentStop,
    required this.isStartingTrip,
    this.speedKmh,
    this.estimatedArrivalTime,
  });

  final RideDetail rideDetail;
  final int currentStopIndex;
  final List<RideStudent> studentsAtCurrentStop;
  final bool isNavigationActive;
  final bool hasArrivedAtCurrentStop;
  final bool isStartingTrip;
  final double? speedKmh;
  final String? estimatedArrivalTime;

  @override
  Widget build(BuildContext context) {
    final currentStop = rideDetail.stops[currentStopIndex];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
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
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Current stop info
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: hasArrivedAtCurrentStop
                            ? Colors.green
                            : Colors.blue,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        hasArrivedAtCurrentStop
                            ? Icons.location_on
                            : Icons.directions,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasArrivedAtCurrentStop
                                ? 'Arrived at Stop'
                                : 'Next Stop',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            currentStop.name.isNotEmpty
                                ? currentStop.name
                                : 'Stop ${currentStopIndex + 1}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            '${studentsAtCurrentStop.length} students',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${currentStopIndex + 1} of ${rideDetail.stops.length}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Action buttons with animation
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 250),
                  switchInCurve: Curves.easeInOut,
                  child: _buildCompactActionButtons(
                    context,
                    isNavigationActive: isNavigationActive,
                    isStartingTrip: isStartingTrip,
                    hasArrivedAtCurrentStop: hasArrivedAtCurrentStop,
                    isLastStop: currentStopIndex >= rideDetail.stops.length - 1,
                    currentStop: currentStop,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompactActionButtons(
    BuildContext context, {
    required bool isNavigationActive,
    required bool isStartingTrip,
    required bool hasArrivedAtCurrentStop,
    required bool isLastStop,
    required Stop currentStop,
  }) {
    if (!isNavigationActive) {
      return SizedBox(
        key: ValueKey('start_navigation_$isStartingTrip'),
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: isStartingTrip
              ? null
              : () => context
                  .read<DriverNavigationBloc>()
                  .add(const DriverNavigationEvent.startTrip()),
          icon: isStartingTrip
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              : const Icon(Icons.navigation),
          label: Text(
              isStartingTrip ? 'Starting Navigation...' : 'Start Navigation'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
            backgroundColor: Colors.green,
            foregroundColor: Colors.white,
          ),
        ),
      );
    }

    if (hasArrivedAtCurrentStop) {
      return Row(
        key: const ValueKey('arrived_buttons'),
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => context
                  .read<DriverNavigationBloc>()
                  .add(const DriverNavigationEvent.showStudentDetails()),
              icon: const Icon(Icons.people, size: 18),
              label: const Text('Students'),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => context
                  .read<DriverNavigationBloc>()
                  .add(DriverNavigationEvent.markStopAsCompleted(
                    currentStop.id,
                  )),
              icon: const Icon(Icons.check, size: 18),
              label: Text(isLastStop ? 'End Trip' : 'Complete'),
              style: ElevatedButton.styleFrom(
                backgroundColor: isLastStop ? Colors.red : Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      key: const ValueKey('navigation_buttons'),
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => context
                .read<DriverNavigationBloc>()
                .add(const DriverNavigationEvent.showStudentDetails()),
            icon: const Icon(Icons.people, size: 18),
            label: const Text('Students'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () => context
                .read<DriverNavigationBloc>()
                .add(const DriverNavigationEvent.endTrip(true)),
            icon: const Icon(Icons.stop, size: 18),
            label: const Text('End Trip'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }
}