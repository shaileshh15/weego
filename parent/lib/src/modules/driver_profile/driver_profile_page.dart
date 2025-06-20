import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';
import 'driver_profile_bloc.dart';

@RoutePage()
class DriverProfilePage extends StatelessWidget with LogMixin implements AutoRouteWrapper {
  const DriverProfilePage({super.key, required this.driverId});
  final int driverId;
  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<DriverProfileBloc>()..add(DriverProfileEvent.started(driverId)),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.router.pop(),
        ),
        title: const Text('Driver Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<DriverProfileBloc, DriverProfileState>(
          builder: (context, state) {
            return switch (state) {
              Loading() => const Center(child: CircularProgressIndicator()),
              Loaded(:final Driver driver) => _buildProfileContent(context, driver),
              Error(:final String message) => Center(child: Text('Error: $message')),
              _ => const Center(child: Text('No driver data available')),
            };
          },
        ),
      ),
    );
  }

  Widget _buildProfileContent(BuildContext context, Driver driver) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          _buildProfileHeader(context, driver),
          const SizedBox(height: 24),
          _buildStatsSection(driver),
          const SizedBox(height: 24),
          _buildPerformanceSection(driver),
          const SizedBox(height: 24),
          //_buildAchievementsSection(driver),
          //const SizedBox(height: 24),
          _buildVehicleDetailsSection(driver.vehicle),
          // const SizedBox(height: 24),
          // _buildDocumentsSection(driver.documents),
        ],
      ),
    );
  }

  Widget _buildProfileHeader(BuildContext context, Driver driver) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            CircleAvatar(
              radius: 70,
              backgroundColor: Colors.grey.shade200,
              backgroundImage: driver.profileImage != null
                  ? NetworkImage(driver.profileImage!)
                  : null,
              child: driver.profileImage == null
                  ? const Icon(Icons.person, size: 70, color: Colors.grey)
                  : null,
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.green,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              padding: const EdgeInsets.all(6),
              child: const Icon(Icons.verified_user, color: Colors.white, size: 16),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          driver.fullName,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          '#${driver.id}',
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.green.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Professional Driver',
            style: TextStyle(color: Colors.green, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsSection(Driver driver) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildStatItem(Icons.directions_bus, '${driver.routes.length}', 'Trips'),
        _buildStatItem(Icons.calendar_today, '${driver.panNumber}', 'Years'),
        _buildStatItem(Icons.star, "5", 'Rating'),
      ],
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: Colors.blue),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildPerformanceSection(Driver driver) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Performance',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildPerformanceItem('Acceptance Rate', '0%', Colors.green),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildPerformanceItem('Completion Rate', '20%', Colors.green),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildPerformanceItem('On-time Rate', '80%', Colors.green),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildPerformanceItem('Customer Rating', "5", Colors.orange),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPerformanceItem(String label, String value, Color valueColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAchievementsSection(Driver driver) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Achievements',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            // for (final achievement in driver.achievements)
            //   Expanded(
            //     child: _buildAchievementItem(
            //       achievement.icon,
            //       achievement.title,
            //       achievement.date,
            //       achievement.iconColor,
            //     ),
            //   ),
          ],
        ),
      ],
    );
  }

  Widget _buildAchievementItem(IconData icon, String title, String date, Color iconColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(right: 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 28),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(
            date,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildVehicleDetailsSection(Vehicle? vehicle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vehicle Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildVehicleDetailItem('Make', vehicle?.model ?? ""),
            ),
            Expanded(
              child: _buildVehicleDetailItem('Year', vehicle?.model ?? ""),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildVehicleDetailItem('License', vehicle?.numberPlate ??""),
            ),
            Expanded(
              child: _buildVehicleDetailItem('Color', vehicle?.vehicleType.sererValue ?? ""),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVehicleDetailItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey.shade600),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  // Widget _buildDocumentsSection(List<Document> documents) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       const Text(
  //         'Documents',
  //         style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //       ),
  //       const SizedBox(height: 16),
  //       ...documents.map((doc) => _buildDocumentItem(doc)),
  //     ],
  //   );
  // }

  // Widget _buildDocumentItem(Document document) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 16.0),
  //     child: Row(
  //       mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //       children: [
  //         Text(
  //           document.name,
  //           style: const TextStyle(fontSize: 16),
  //         ),
  //         Icon(
  //           document.isVerified ? Icons.check_circle : Icons.pending,
  //           color: document.isVerified ? Colors.green : Colors.orange,
  //         ),
  //       ],
  //     ),
  //   );
  // }
}