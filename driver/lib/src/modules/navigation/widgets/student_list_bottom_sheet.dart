import 'package:flutter/material.dart';
import 'package:domain/domain.dart';
import '../bloc/driver_navigation_bloc.dart';

class StudentListBottomSheet extends StatefulWidget {
  const StudentListBottomSheet({
    super.key,
    required this.students,
    required this.onStudentChecked,
    required this.onClose,
    this.currentStop,
    this.isPickupStop = true,
    this.onStopCompleted,
  });

  final List<RideStudent> students;
  final Function(int studentId, bool isPresent) onStudentChecked;
  final VoidCallback onClose;
  final Stop? currentStop;
  final bool isPickupStop;
  final VoidCallback? onStopCompleted;

  @override
  State<StudentListBottomSheet> createState() => _StudentListBottomSheetState();
}

class _StudentListBottomSheetState extends State<StudentListBottomSheet> {
  late Map<int, bool> _studentStatus;

  @override
  void initState() {
    super.initState();
    _studentStatus = {
      for (final rideStudent in widget.students)
        rideStudent.student?.id ?? 0: rideStudent.isPickedUp ?? false
    };
  }

  @override
  Widget build(BuildContext context) {
    // Filter students based on current stop and pickup/dropoff status
    final pickupStudents = widget.students.where((rs) => 
      _isStudentAtCurrentStop(rs, isPickup: true)).toList();
    final dropoffStudents = widget.students.where((rs) => 
      _isStudentAtCurrentStop(rs, isPickup: false)).toList();
    
    final allCurrentStudents = widget.isPickupStop ? pickupStudents : dropoffStudents;
    final completedCount = allCurrentStudents.where((rs) => 
      _studentStatus[rs.student?.id ?? 0] == true).length;

    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          // Header with stop information
          _buildHeader(allCurrentStudents.length, completedCount),
          
          // Progress indicator
          _buildProgressIndicator(allCurrentStudents.length, completedCount),
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: const EdgeInsets.only(top: 12),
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
                const Icon(Icons.people, size: 24),
                const SizedBox(width: 8),
                Text(
                  'Students at this stop',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Student list
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (pickupStudents.isNotEmpty) ...[
                  _buildSectionHeader('Pickup Students', pickupStudents.length, Colors.green),
                  const SizedBox(height: 8),
                  ...pickupStudents.map((rideStudent) => _buildStudentCard(rideStudent, true)),
                  const SizedBox(height: 16),
                ],

                if (dropoffStudents.isNotEmpty) ...[
                  _buildSectionHeader('Drop-off Students', dropoffStudents.length, Colors.red),
                  const SizedBox(height: 8),
                  ...dropoffStudents.map((rideStudent) => _buildStudentCard(rideStudent, false)),
                ],
              ],
            ),
          ),

          // Action buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(top: BorderSide(color: Colors.grey[200]!)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _markAllPresent,
                    child: const Text('Mark All Present'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _completeStop,
                    child: const Text('Complete Stop'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.people, size: 20, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentCard(RideStudent rideStudent, bool isPickup) {
    final student = rideStudent.student;
    if (student == null) return const SizedBox.shrink();

    final isPresent = _studentStatus[student.id] ?? false;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isPickup
              ? Colors.green.withOpacity(0.1)
              : Colors.red.withOpacity(0.1),
          child: student.profileImage != null
              ? ClipOval(
                  child: Image.network(
                    student.profileImage!,
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.person,
                      color: isPickup ? Colors.green : Colors.red,
                    ),
                  ),
                )
              : Icon(
                  Icons.person,
                  color: isPickup ? Colors.green : Colors.red,
                ),
        ),
        title: Text(
          '${student.firstName} ${student.lastName}',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (student.grade.isNotEmpty)
              Text('Grade: ${student.grade}'),
            if (student.parents.isNotEmpty)
              Text('Parent: ${student.parents}'),
            Text('Status: ${rideStudent.status}'),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Call parent button
            if (student.parents.isNotEmpty)
              IconButton(
                onPressed: () => _callParent(student.parents.first?.phoneNumber ?? ''),
                icon: const Icon(Icons.phone, color: Colors.blue),
              ),
            // Present/Absent toggle
            Checkbox(
              value: isPresent,
              onChanged: (value) => _toggleStudentStatus(student.id, value ?? false),
              activeColor: Colors.green,
            ),
          ],
        ),
        onTap: () => _showStudentDetails(rideStudent),
      ),
    );
  }

  void _toggleStudentStatus(int studentId, bool isPresent) {
    setState(() {
      _studentStatus[studentId] = isPresent;
    });
    widget.onStudentChecked(studentId, isPresent);
  }

  void _markAllPresent() {
    setState(() {
      for (final rideStudent in widget.students) {
        final studentId = rideStudent.student?.id ?? 0;
        _studentStatus[studentId] = true;
        widget.onStudentChecked(studentId, true);
      }
    });
  }

  void _completeStop() {
    // Filter students for current stop only
    final currentStopStudents = _getCurrentStopStudents();
    
    // Validate that all current stop students have been accounted for
    final unaccountedStudents = currentStopStudents
        .where((rideStudent) => !(_studentStatus[rideStudent.student?.id ?? 0] ?? false))
        .toList();

    if (unaccountedStudents.isNotEmpty) {
      _showUnaccountedStudentsDialog(unaccountedStudents);
    } else {
      // Mark stop as completed and proceed to next stop
      _markStopCompleted();
      widget.onClose();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Stop completed successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  List<RideStudent> _getCurrentStopStudents() {
    if (widget.currentStop == null) return widget.students;
    
    return widget.students.where((rideStudent) => 
      (widget.isPickupStop && rideStudent.pickupStop?.id == widget.currentStop!.id) ||
      (!widget.isPickupStop && rideStudent.dropOffStop?.id == widget.currentStop!.id)
    ).toList();
  }

  void _markStopCompleted() {
    if (widget.currentStop != null && widget.onStopCompleted != null) {
      widget.onStopCompleted!();
    }
  }

  void _showUnaccountedStudentsDialog(List<RideStudent> unaccountedStudents) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Unaccounted Students'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('The following students have not been marked as present:'),
            const SizedBox(height: 8),
            ...unaccountedStudents.map((rideStudent) => Text('• ${rideStudent.student?.firstName} ${rideStudent.student?.lastName}')),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Continue Checking'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onClose();
            },
            child: const Text('Complete Anyway'),
          ),
        ],
      ),
    );
  }

  void _showStudentDetails(RideStudent rideStudent) {
    final student = rideStudent.student;
    if (student == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${student.firstName} ${student.lastName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Grade: ${student.grade}'),
            const SizedBox(height: 8),
            Text('Parent Contact: ${student.parents}'),
            const SizedBox(height: 8),
            Text('Type: ${rideStudent.pickupStop != null ? "Pickup" : "Drop-off"}'),
            // if (rideStudent.notes != null && rideStudent.notes!.isNotEmpty) ...[
            //   const SizedBox(height: 8),
            //   Text('Notes: ${rideStudent.notes}'),
            // ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
          if (student.parents.isNotEmpty)
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _callParent(student.parents.first?.phoneNumber ?? '');
              },
              child: const Text('Call Parent'),
            ),
        ],
      ),
    );
  }

  void _callParent(String phoneNumber) {
    // Implement phone call functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Calling $phoneNumber...'),
        action: SnackBarAction(
          label: 'Cancel',
          onPressed: () {},
        ),
      ),
    );
  }

  Widget _buildHeader(int totalStudents, int completedCount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                widget.isPickupStop ? Icons.directions_bus : Icons.home,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(width: 8),
              Text(
                widget.currentStop?.name ?? (widget.isPickupStop ? 'Pickup Stop' : 'Drop-off Stop'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: widget.onClose,
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.currentStop?.address.isNotEmpty == true)
            Text(
              widget.currentStop!.address,
              style: TextStyle(color: Colors.grey[600]),
            ),
        ],
      ),
    );
  }

  Widget _buildProgressIndicator(int totalStudents, int completedCount) {
    final progress = totalStudents > 0 ? completedCount / totalStudents : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${widget.isPickupStop ? "Picked up" : "Dropped off"}: $completedCount/$totalStudents',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              progress == 1.0 ? Colors.green : Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  bool _isStudentAtCurrentStop(RideStudent rideStudent, {required bool isPickup}) {
    if (widget.currentStop == null) return true;
    
    if (isPickup) {
      return rideStudent.pickupStop?.id == widget.currentStop!.id;
    } else {
      return rideStudent.dropOffStop?.id == widget.currentStop!.id;
    }
  }
}
