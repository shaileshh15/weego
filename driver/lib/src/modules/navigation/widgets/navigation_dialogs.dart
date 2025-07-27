import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import '../bloc/driver_navigation_bloc.dart';

class NavigationDialogs {
  static Future<bool?> showExitConfirmationDialog(BuildContext context) async {
    if (!context.mounted) return null;

    final navigationBloc = context.read<DriverNavigationBloc>();
    final currentState = navigationBloc.state;

    if (currentState is Loaded && currentState.isNavigationActive) {
      return showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext dialogContext) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.warning_amber, color: Colors.orange),
                SizedBox(width: 8),
                Text('End Trip?'),
              ],
            ),
            content: const Text(
              'Are you sure you want to end this trip? This will stop navigation and close the WebSocket connection.',
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  dialogContext.router.maybePop(false);
                },
                child: const Text('Cancel', style: TextStyle(fontSize: 16)),
              ),
              TextButton(
                onPressed: () async {
                  dialogContext.router.maybePop(false);
                  navigationBloc.add(
                    const DriverNavigationEvent.endTrip(false),
                  );

                  await Future.delayed(const Duration(milliseconds: 300));
                  if (context.mounted) {
                    context.router.maybePop();
                  }
                },
                child: const Text('No', style: TextStyle(fontSize: 16)),
              ),
              ElevatedButton(
                onPressed: () async {
                  dialogContext.router.maybePop(true);
                  navigationBloc.add(
                    const DriverNavigationEvent.endTrip(true),
                  );

                  await Future.delayed(const Duration(milliseconds: 500));
                  if (context.mounted) {
                    context.router.maybePop();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('End Trip', style: TextStyle(fontSize: 16)),
              ),
            ],
          );
        },
      );
    } else {
      return true;
    }
  }

  static Future<void> showArrivalDialog(
    BuildContext context,
    Stop stop,
  ) async {
    if (!context.mounted) return;

    final navigationBloc = context.read<DriverNavigationBloc>();

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Arrived at Stop'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You have arrived at ${stop.name}'),
            const SizedBox(height: 16),
            Text('${stop.studentsCount} students at this stop'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              navigationBloc.add(
                const DriverNavigationEvent.showStudentDetails(),
              );
            },
            child: const Text('View Students'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              navigationBloc.add(
                DriverNavigationEvent.markStopAsCompleted(stop.id),
              );
              navigationBloc.add(
                const DriverNavigationEvent.proceedToNextStop(),
              );
            },
            child: const Text('Complete Stop'),
          ),
        ],
      ),
    );
  }
}

class EndTripConfirmationDialog extends StatelessWidget {
  const EndTripConfirmationDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.warning_amber,
                  size: 48,
                  color: Colors.orange,
                ),
                const SizedBox(height: 16),
                const Text(
                  'End Trip?',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Are you sure you want to end this trip? This action cannot be undone.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => context
                            .read<DriverNavigationBloc>()
                            .add(const DriverNavigationEvent.updateNavigationState(
                                showStudentDetails: false)),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => context
                            .read<DriverNavigationBloc>()
                            .add(const DriverNavigationEvent.endTrip(true)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                        ),
                        child: const Text('End Trip'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}