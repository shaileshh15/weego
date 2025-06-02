

import 'package:flutter/material.dart';

class ActionButtonsWidget extends StatelessWidget {
  const ActionButtonsWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildActionButton(
            icon: Icons.videocam_outlined,
            color: Colors.blue,
            label: "Live CCTV",
          ),
          _buildActionButton(
            icon: Icons.phone_outlined,
            color: Colors.green,
            label: "Call Driver",
          ),
          _buildActionButton(
            icon: Icons.chat_bubble_outline,
            color: Colors.orange,
            label: "Chat",
          ),
          _buildActionButton(
            icon: Icons.warning_outlined,
            color: Colors.red,
            label: "Emergency",
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}