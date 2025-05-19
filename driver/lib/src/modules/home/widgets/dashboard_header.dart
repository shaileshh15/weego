import 'package:flutter/material.dart';

import '../../../resource/generated/assets.gen.dart';

class DashboardHeader extends StatelessWidget {
  final String driverName;
  final String busId;

  const DashboardHeader({
    super.key,
    required this.driverName,
    required this.busId,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {
            Scaffold.of(context).openDrawer();
          },
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                driverName,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Current bus ID (e.g., "$busId")',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.notifications_none),
          onPressed: () {
            // Show notifications
          },
        ),
        const CircleAvatar(
          radius: 20,
          // backgroundImage: Assets.images.,
        ),
      ],
    );
  }
}