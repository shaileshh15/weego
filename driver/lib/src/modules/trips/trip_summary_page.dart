// modules/trips/trip_summary_page.dart
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:driver/src/modules/trips/trip_summary_bloc.dart';
import 'package:driver/src/navigation/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:shared/shared.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'widgets/trip_card.dart';

@RoutePage()
class TripSummaryPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const TripSummaryPage({super.key, required this.status});

  final Status status;

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<TripSummaryBloc>()
        ..add(const TripSummaryEvent.fetchTrips()),
      child: this,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: BlocBuilder<TripSummaryBloc, TripSummaryState>(
          builder: (context, state) {
            return switch (state) {
              Loaded(
                :final driverName,
                :final busId,
                :final trips,
                :final currentLocation,
                :final expandedTripIndex
              ) =>
                _buildAppBarTitle(driverName, busId),
              _ => _buildAppBarTitle('Loading...', 'Bus #--'),
            };
          },
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: Colors.grey.shade300,
              child: const Icon(Icons.person, color: Colors.grey),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<TripSummaryBloc, TripSummaryState>(
          builder: (context, state) {
            return switch (state) {
              Initial _ => _buildSkeletonView(),
              Loading _ => _buildSkeletonView(),
              Error(message: final message) =>
                _buildErrorView(message, context),
              Empty _ => _buildEmptyView(context),
              Loaded(
                :final driverName,
                :final busId,
                :final trips,
                :final currentLocation
              , :final expandedTripIndex
              ) =>
                _buildLoadedView(
                  context,
                  driverName,
                  busId,
                  trips,
                  currentLocation,
                  expandedTripIndex,
                ),
              _ => _buildSkeletonView(),
            };
          },
        ),
      ),
    );
  }

  Widget _buildAppBarTitle(String driverName, String busId) {
    return Text(
      'Hey, $driverName!',
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildSkeletonView() {
    return Skeletonizer(
      enabled: true,
      child: _buildLoadedView(
        null,
        'Tom Crv',
        'Bus #24',
        _getDummyTrips(),
        const LatLng(37.42796133580664, -122.085749655962),
        0, // expandedTripIndex
      ),
    );
  }

  List<Trip> _getDummyTrips() {
    final now = DateTime.now();
    final morningTime = DateTime(now.year, now.month, now.day, 7, 45);
    final eveningTime = DateTime(now.year, now.month, now.day, 17, 45);

    return [
      Trip(
        id: 1,
        tripType: 'pickup',
        status: 'pending',
        scheduledAt: morningTime,
        startedAt: null,
        endedAt: null,
        totalStops: 5,
        totalStudents: 30,
        route: Routes(
          id: 11,
          name: 'Route 1',
        ),
        vehicle: Vehicle(
          id: 24,
          name: 'Bus #24',
        ),
        driver: Driver(
          id: 101,
          firstName: 'Tom',
          lastName: 'Crv',
        ),
        attendee: null,
      ),
      Trip(
        id: 2,
        tripType: 'dropoff',
        status: 'pending',
        scheduledAt: eveningTime,
        startedAt: null,
        endedAt: null,
        totalStops: 5,
        totalStudents: 30,
        route: Routes(
          id: 12,
          name: 'Route 1',
        ),
        vehicle: Vehicle(
          id: 24,
          name: 'Bus #24',
        ),
        driver: Driver(
          id: 101,
          firstName: 'Tom',
          lastName: 'Crv',
        ),
        attendee: null,
      ),
    ];
  }

  Widget _buildErrorView(String message, BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(
            'Error: $message',
            style: const TextStyle(color: Colors.red),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context
                  .read<TripSummaryBloc>()
                  .add(const TripSummaryEvent.fetchTrips());
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadedView(
    BuildContext? context,
    String driverName,
    String busId,
    List<Trip> trips,
    LatLng currentLocation, int? expandedTripIndex,
  ) {
    // if (trips.isEmpty) {
    //   return context == null ? const SizedBox() : _buildEmptyView(context);
    // }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Today's route summary",
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ...trips.asMap().entries.map((entry) {
            final index = entry.key;
            final trip = entry.value;
            //final isFirst = index == 0;
            final expandedIndex = expandedTripIndex ?? 0;
            final isExpanded = index == expandedIndex;

            return TripCard(
              trip: trip,
              isExpanded: isExpanded,
              isHighlighted: isExpanded,
              onTap: context == null
                  ? null
                  : () {
                context.read<TripSummaryBloc>().add(
                  TripSummaryEvent.expandTrip(index),
                );
              },
              onStartRide: context == null
                  ? null
                  : () {
                      logD("Trip Id ${trip.id}");
                      // context.router
                      //     .navigate(TrackingMapRoute(tripId: trip.id, tripStatus: trip.status));
                      context.router
                          .navigate(DriverNavigationRoute(tripId: trip.id));
                // context.router.navigate(ProgressiveNavigationRoute(tripId: trip.id));
                      // context.read<TripSummaryBloc>().add(
                      //   TripSummaryEvent.startRide(trip.id),
                      // );
                    },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildEmptyView(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.directions_bus_outlined,
              size: 80, color: Colors.grey.shade400),
          const SizedBox(height: 24),
          Text(
            "No trips scheduled for today",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade700,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "Check back later for upcoming trips",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () {
              context
                  .read<TripSummaryBloc>()
                  .add(const TripSummaryEvent.fetchTrips());
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Refresh'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
