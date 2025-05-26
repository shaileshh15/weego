import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:parent/src/modules/trip/trip_details_page.dart';
import 'package:parent/src/navigation/app_router.dart';
import 'package:shared/shared.dart';
import 'home_bloc.dart';

@RoutePage()
class HomePage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const HomePage({super.key});

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance.get<HomeBloc>()..add(HomeEvent.started()),
      child: this, // this as the child Important!
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.colorScheme.surfaceDim,
      appBar: AppBar(
        backgroundColor: context.theme.colorScheme.surfaceDim,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hey, Samantha!',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: const [
                Icon(Icons.location_on, color: Colors.green, size: 14),
                SizedBox(width: 4),
                Text(
                  'No.57, Ramakrishanan Road, Ch-06',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Overview',
                style: TextStyle().styleProximaNova(
                  context,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: context.theme.colorScheme.onSurface,
                ),
              ),
              _buildOverviewSection(),
              const SizedBox(height: 24),
              Text(
                'Children information',
                style: TextStyle().styleProximaNova(
                  context,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: context.theme.colorScheme.onSurface,
                ),
              ),
              _buildChildrenSection(context),
              const SizedBox(height: 24),
              Row(
                children: [
                  Text(
                    'Live Tracking',
                    style: TextStyle().styleProximaNova(
                      context,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: context.theme.colorScheme.onSurface,
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                    },
                    child: const Text('See all'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // _buildMapSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewSection() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return state.maybeWhen(
          loaded: (busLocation, _, totalTrips, arrivalTime) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: Card(
                    color: context.theme.cardColor,
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.directions_bus,
                                    color: Colors.blue, size: 36),
                                const SizedBox(height: 8),
                                const Text('Total trips completed',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 11)),
                                Text('$totalTrips Trips',
                                    style: TextStyle().styleProximaNova(context,
                                        color:
                                            context.theme.colorScheme.onSurface,
                                        fontSize: 13)),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward, color: Colors.green),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    color: context.theme.cardColor,
                    elevation: 1,
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.start,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.location_on,
                                    color: Colors.blue, size: 36),
                                const SizedBox(height: 8),
                                const Text('Arrive to you',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 11)),
                                Text(
                                  '$arrivalTime min.',
                                  style: TextStyle().styleProximaNova(context,
                                      color:
                                          context.theme.colorScheme.onSurface,
                                      fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.arrow_forward, color: Colors.green),
                        ],
                      ),
                    ),
                  ),
                )
              ],
            );
          },
          orElse: () => const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  Widget _buildChildrenSection(BuildContext context) {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return state.maybeWhen(
          loaded: (busLocation, children, _, __) {
            return Column(
              children: children
                  .map((child) => _buildChildCard(context, child))
                  .toList(),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (message) => Center(child: Text('Error: $message')),
          orElse: () => const Center(child: Text('No children data available')),
        );
      },
    );
  }

  Widget _buildChildCard(BuildContext context, Child child) {
    // final isSelected = child.name == 'Mangesh Chandea'; // For demo purposes

    return Card(
      color: context.theme.cardColor,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Column(
              children: [
                CircleAvatar(
                  radius: 20,
                  child: ClipOval(
                    child: Icon(Icons.person),
                  ),
                ),
                SizedBox(
                  height: 80,
                )
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    child.student?.fullName ?? "",
                    style: const TextStyle().styleProximaNova(
                      context,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: context.theme.colorScheme.onSurface,
                    ),
                  ),
                  Text(
                    "School", //child.school
                    style: const TextStyle(color: Colors.blue),
                  ),
                  Text(
                    'Class: ${child.student?.gradeSection?.label ?? ""}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                  Text(
                    'Today\'s bus: ', //${child.busNumber}
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: Colors.grey,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        // child.status == BusStatus.running
                        //     ? 'Bus is running'
                        //:
                        'In School',
                        style: TextStyle(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            ElevatedButton(
              onPressed: () {
                // context.router.navigate(TrackingMapRoute(tripId: child.trip?.id ?? 32));
                context.router.navigate(TripDetailsRoute(studentId: child.student?.id ?? 0));
              },
              style: ButtonStyle().elevatedButtonStyleSecondarySm(context),
              child: const Text('Track Bus'),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildMapSection() {
    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        return state.maybeWhen(
          loaded: (busLocation, _, __, ___) {
            return Container(
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.1),
                    spreadRadius: 1,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10), // For demo purposes
                child: MapScreen(stops: [
                  Stop(
                      name: "stop 1",
                      latitude: "28.6139",
                      longitude: "77.2090"),
                  // Stop(name: "stop 2", latitude:"28.6120", longitude:"77.2050"),
                  Stop(
                      name: "stop 3",
                      latitude: "28.6100",
                      longitude: "77.2000"),
                ]),
              ),
            );
          },
          orElse: () => const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }
}

//
// GoogleMap(
// initialCameraPosition: CameraPosition(
// target: busLocation.position,
// zoom: 14,
// ),
// markers: {
// Marker(
// markerId: const MarkerId('busLocation'),
// position: busLocation.position,
// icon: BitmapDescriptor.defaultMarkerWithHue(
// BitmapDescriptor.hueBlue),
// ),
// Marker(
// markerId: MarkerId('home'),
// position: LatLng(28.6100, 77.2000), // For demo purposes
// icon: BitmapDescriptor.defaultMarkerWithHue(
// BitmapDescriptor.hueGreen),
// ),
// },
// polylines: {
// const Polyline(
// polylineId: PolylineId('route'),
// color: Colors.green,
// width: 5,
// points: [
// LatLng(28.6139, 77.2090), // Bus location
// LatLng(28.6120, 77.2050), // Route point
// LatLng(28.6100, 77.2000), // Home location
// ],
// ),
// },
// myLocationEnabled: false,
// compassEnabled: false,
// zoomControlsEnabled: false,
// mapToolbarEnabled: false,
// ),
