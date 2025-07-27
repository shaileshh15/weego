import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/driver_navigation_bloc.dart';

class NavigationStatusOverlay extends StatelessWidget {
  const NavigationStatusOverlay({
    super.key,
    required this.isPaused,
    required this.isOffRoute,
    required this.isRerouting,
  });

  final bool isPaused;
  final bool isOffRoute;
  final bool isRerouting;

  @override
  Widget build(BuildContext context) {
    String message;
    Color backgroundColor;
    IconData icon;

    if (isPaused) {
      message = 'Trip is paused';
      backgroundColor = Colors.orange;
      icon = Icons.pause_circle;
    } else if (isRerouting) {
      message = 'Calculating new route...';
      backgroundColor = Colors.blue;
      icon = Icons.route;
    } else {
      return const SizedBox.shrink();
    }

    return Card(
      color: backgroundColor,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            if (isPaused)
              TextButton(
                onPressed: () => context
                    .read<DriverNavigationBloc>()
                    .add(const DriverNavigationEvent.resumeTrip()),
                child: const Text(
                  'Resume',
                  style: TextStyle(color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}