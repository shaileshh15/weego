// parent/lib/src/modules/student_profile/widgets/profile_header.dart
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';

class ProfileHeader extends StatelessWidget {
  final String name;
  final String grade;
  final String school;

  const ProfileHeader({
    super.key,
    required this.name,
    required this.grade,
    required this.school,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: const Color(0xFFFDE68A),
            border: Border.all(color: Colors.white, width: 3),
          ),
          child: const Center(
            child: Icon(Icons.person_outline, size: 50, color: Colors.black54),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          'Grade $grade',
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          school,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.black87,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}


class ParentInfoSection extends StatelessWidget {
  final Parents parentInfo;

  const ParentInfoSection({
    super.key,
    required this.parentInfo,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildInfoRow(
          'Father\'s Name',
          parentInfo.fullName ,
        ),
        const SizedBox(height: 24),
        _buildInfoRow(
          'Father\'s Phone Number',
          parentInfo.phoneNumber,
        ),
        const SizedBox(height: 24),
        _buildInfoRow(
          'Father\'s Email ID',
          parentInfo.email,
        ),
        const SizedBox(height: 24),
        _buildInfoRow(
          'Stop Name',
          parentInfo.email,
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}