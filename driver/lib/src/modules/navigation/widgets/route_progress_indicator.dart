import 'package:flutter/material.dart';

class RouteProgressIndicator extends StatelessWidget {
  const RouteProgressIndicator({
    super.key,
    required this.totalStops,
    required this.currentStopIndex,
    required this.completedStops,
  });

  final int totalStops;
  final int currentStopIndex;
  final List<int> completedStops;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Container(
        padding: const EdgeInsets.all(12), // Reduced padding to give more space
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Icon(
                  Icons.route,
                  color: Theme.of(context).primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Progress', // Shortened from 'Route Progress'
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 12, // Reduced font size
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Vertical progress indicator
            SizedBox(
              width: 100, // Reduced width to fit better
              height: totalStops * 40.0,
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                itemCount: totalStops,
                itemBuilder: (context, index) {
                  return _buildStopIndicator(context, index);
                },
              ),
            ),

            const SizedBox(height: 12),

            // Summary
            Text(
              '${currentStopIndex + 1} of $totalStops',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStopIndicator(BuildContext context, int index) {
    final isCompleted = index < currentStopIndex;
    final isCurrent = index == currentStopIndex;

    Color indicatorColor;
    IconData indicatorIcon;

    if (isCompleted) {
      indicatorColor = Colors.green;
      indicatorIcon = Icons.check_circle;
    } else if (isCurrent) {
      indicatorColor = Theme.of(context).primaryColor;
      indicatorIcon = Icons.radio_button_checked;
    } else {
      indicatorColor = Colors.grey[300]!;
      indicatorIcon = Icons.radio_button_unchecked;
    }

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          // Stop indicator
          Container(
            width: 20, // Reduced from 24 to 20
            height: 20, // Reduced from 24 to 20
            decoration: BoxDecoration(
              color: indicatorColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              indicatorIcon,
              size: 14, // Reduced from 16 to 14
              color: isCompleted || isCurrent ? Colors.white : Colors.grey[500],
            ),
          ),

          const SizedBox(width: 6), // Reduced from 8 to 6

          // Stop number
          Expanded(
            child: Text(
              'Stop ${index + 1}',
              style: TextStyle(
                fontSize: 11, // Reduced from 12 to 11
                fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                color: isCurrent ? Theme.of(context).primaryColor : Colors.grey[600],
              ),
              overflow: TextOverflow.ellipsis, // Add overflow handling
            ),
          ),

          // Connection line (except for last item)
          if (index < totalStops - 1)
            Container(
              width: 2,
              height: 16,
              color: index < currentStopIndex ? Colors.green : Colors.grey[300],
            ),
        ],
      ),
    );
  }
}
