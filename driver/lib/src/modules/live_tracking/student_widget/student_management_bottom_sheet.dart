// Add this widget to your tracking_map_page.dart
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:resources/resources.dart';

class StudentManagementBottomSheet extends StatelessWidget {
  final List<RideStudent> students;
  final Stop currentStop;
  final Function(RideStudent) onTogglePickup;
  final VoidCallback onCompleteStop;

  const StudentManagementBottomSheet({
    super.key,
    required this.students,
    required this.currentStop,
    required this.onTogglePickup,
    required this.onCompleteStop,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.6,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.location_on, color: Colors.blue),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        currentStop.name ?? 'Stop ${currentStop.id}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (currentStop.address != null)
                        Text(
                          currentStop.address!,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Students list
          Expanded(
            child: students.isEmpty
                ? Center(
                    child: Text(S.current.noStudentsAtStop),
                  )
                : ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final student = students[index];
                      return StudentPickupTile(
                        student: student.student,
                        onToggle: () => onTogglePickup(student),
                      );
                    },
                  ),
          ),

          // Complete stop button
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: students.every((s) => s.isPickedUp == true)
                    ? onCompleteStop
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(
                  S.current.completeStop(students.where((s) => s.isPickedUp == true).length, students.length),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StudentPickupTile extends StatelessWidget {
  final StudentInfo? student;
  final VoidCallback onToggle;

  const StudentPickupTile({
    super.key,
    required this.student,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    final isPickedUp = student?.isPickedUp ?? false;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPickedUp ? Colors.green : Colors.grey[300],
          backgroundImage: student?.profileImage != null
              ? NetworkImage(student?.profileImage ?? "")
              : null,
          child: student?.profileImage == null
              ? Text(
            ((student?.firstName ?? "").isNotEmpty
                      ? student?.firstName[0].toUpperCase()
                      : 'S') ?? "" ,
                  style: TextStyle(
                    color: isPickedUp ? Colors.white : Colors.grey[600],
                    fontWeight: FontWeight.bold,
                  ),
                )
              : null,
        ),
        title: Text(
          (student?.fullName ?? "").isNotEmpty ? student?.fullName ?? "" : '${student?.firstName} ${student?.lastName}',
          style: TextStyle(
            fontWeight: FontWeight.w500,
            decoration: isPickedUp ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.current.studentGrade(student?.grade ?? '')),
            Text(S.current.studentRoll(student?.rollNumber ?? '')),
            if (student?.firstParent != null)
              Text(S.current.parentPhone(student?.firstParent?.phoneNumber ?? '')),
          ],
        ),
        // trailing: Switch(
        //   value: isPickedUp,
        //   onChanged: (_) => onToggle(),
        //   activeColor: Colors.green,
        // ),
        onTap: () => _showStudentDetails(context, student),
      ),
    );
  }

  void _showStudentDetails(BuildContext context, StudentInfo? student) {
    showDialog(
      context: context,
      builder: (context) => StudentDetailsDialog(student: student),
    );
  }
}

class StudentDetailsDialog extends StatelessWidget {
  final StudentInfo? student;

  const StudentDetailsDialog({super.key, required this.student});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text((student?.fullName ?? "").isNotEmpty ? student?.fullName ?? "" : '${student?.firstName} ${student?.lastName}'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (student?.profileImage != null)
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundImage: NetworkImage(student?.profileImage ?? ""),
                ),
              ),
            const SizedBox(height: 16),
            _buildDetailRow('Grade', student?.grade),
            _buildDetailRow('Roll Number', student?.rollNumber),
            _buildDetailRow('Admission Number', student?.admissionNumber),
            _buildDetailRow('Age', student?.age.toString()),
            _buildDetailRow('Gender', student?.gender.name),

            if (student?.address != null) ...[
              const SizedBox(height: 8),
              const Text(
                'Address:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(student?.address?.fullAddress ?? ""),
            ],

            if ((student?.parents ?? []).isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text(
                'Parents:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...?student?.parents.map((parent) => parent != null
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${parent.fullName} (${parent.relationship.name})'),
                          Text('Phone: ${parent.phoneNumber}'),
                          Text('Email: ${parent.email}'),
                        ],
                      ),
                    )
                  : const SizedBox.shrink()),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String? value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(child: Text(value ?? "N/A", style: TextStyle(color: Colors.grey[700]))),
        ],
      ),
    );
  }
}