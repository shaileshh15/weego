import 'package:flutter/material.dart';

class TripControlButtons extends StatelessWidget {
  const TripControlButtons({
    super.key,
    required this.isNavigationActive,
    required this.hasArrivedAtCurrentStop,
    required this.onStartTrip,
    required this.onEndTrip,
    this.isPaused = false,
    this.onPauseTrip,
    this.onResumeTrip,
  });

  final bool isNavigationActive;
  final bool isPaused;
  final bool hasArrivedAtCurrentStop;
  final VoidCallback onStartTrip;
  final VoidCallback onEndTrip;
  final VoidCallback? onPauseTrip;
  final VoidCallback? onResumeTrip;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!isNavigationActive)
          FloatingActionButton.extended(
            onPressed: onStartTrip,
            backgroundColor: Colors.green,
            icon: const Icon(Icons.play_arrow, color: Colors.white),
            label: const Text(
              'Start Navigation',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          )
        else if (isPaused)
          FloatingActionButton.extended(
            onPressed: onResumeTrip,
            backgroundColor: Colors.green,
            icon: const Icon(Icons.play_arrow, color: Colors.white),
            label: const Text(
              'Resume',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          )
        else
          FloatingActionButton.extended(
            onPressed: onPauseTrip,
            backgroundColor: Colors.orange,
            icon: const Icon(Icons.pause, color: Colors.white),
            label: const Text(
              'Pause',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),

        const SizedBox(height: 12),

        // Additional control buttons
        if (isNavigationActive) ...[
          const SizedBox(height: 8),
          FloatingActionButton(
            onPressed: onEndTrip,
            backgroundColor: Colors.red,
            mini: true,
            child: const Icon(Icons.stop, color: Colors.white),
          ),
          const SizedBox(height: 8),
          FloatingActionButton(
            onPressed: () => _showTripOptions(context),
            backgroundColor: Colors.blue,
            mini: true,
            child: const Icon(Icons.more_vert, color: Colors.white),
          ),
        ],
      ],
    );
  }

  void _showTripOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.emergency, color: Colors.red),
              title: const Text('Emergency Stop'),
              onTap: () {
                Navigator.pop(context);
                _showEmergencyDialog(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.pause, color: Colors.orange),
              title: const Text('Pause Trip'),
              onTap: () {
                Navigator.pop(context);
                onPauseTrip?.call();
              },
            ),
            ListTile(
              leading: const Icon(Icons.help, color: Colors.blue),
              title: const Text('Get Help'),
              onTap: () {
                Navigator.pop(context);
                // Handle get help
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Emergency Stop'),
        content: const Text(
          'Are you sure you want to perform an emergency stop? This will immediately end the trip and notify dispatch.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onEndTrip();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Emergency Stop'),
          ),
        ],
      ),
    );
  }
}
