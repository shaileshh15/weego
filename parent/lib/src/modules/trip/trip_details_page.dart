import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parent/src/app_pages.dart';
import 'package:parent/src/modules/live_tracking/tracking_bloc.dart';
import 'package:parent/src/modules/trip/stops/stop_info_widget.dart';
import 'package:parent/src/modules/trip/trip_bloc.dart';
import 'package:parent/src/modules/trip/trip_timeline_widget.dart';
import 'package:shared/shared.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'driverinfo/driver_info_widget.dart';

@RoutePage()
class TripDetailsPage extends StatelessWidget implements AutoRouteWrapper {
  final int studentId;

  const TripDetailsPage({
    super.key,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text(
          'Monday April 29, 2024',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined, color: Colors.green),
            onPressed: () {},
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<TripBloc, TripState>(
            listener: (context, state) {
              // if (state is _Loaded) {
              //   // Start tracking location once trip is loaded
              //   context.read<TrackingBloc>().add(
              //         LocationEvent.startLocationTracking(tripId),
              //       );
              // }
            },
          ),
        ],
        child: BlocBuilder<TripBloc, TripState>(
          builder: (context, tripState) {
            return BlocBuilder<TrackingBloc, TrackingState>(
              builder: (context, locationState) {
                // Determine current location
                Location? currentLocation = locationState.currentLocation;
                // Build UI based on trip state
                return SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: _buildContent(context, tripState, currentLocation),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent(
      BuildContext context, TripState tripState, Location? currentLocation) {
    tripState.maybeWhen(
      initial: () {
        context.read<TripBloc>().add(TripEvent.fetchTripDetails(studentId));
        return _buildLoadingState();
      },
      loaded: (child, ride, location) {
        return _buildLoadedState(context, ride, location);
      },
      loading: () => _buildLoadingState(),
      error: (error) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error: $error',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context
                    .read<TripBloc>()
                    .add(TripEvent.fetchTripDetails(studentId));
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
      empty: (message) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              message,
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      orElse: () => SizedBox(),
    );
    return SizedBox();
  }

  Widget _buildLoadingState() {
    // Use skeletonizer for loading state
    return Skeletonizer(
      enabled: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 240,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const CircleAvatar(radius: 24),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 100,
                    height: 16,
                    color: Colors.grey[300],
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: 60,
                    height: 12,
                    color: Colors.grey[300],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 120,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadedState(
      BuildContext context, RideDetail trip, Location? currentLocation) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TrackingMapPage(vehicleId: 0),
        // TripMapWidget(
        //   trip: trip,
        //   currentLocation: currentLocation,
        // ),
        if (trip.driver != null) ...[
          const SizedBox(height: 16),
          DriverInfoWidget(driver: trip.driver!),
        ],
        StopInfoWidget(trip: trip),
        const SizedBox(height: 16),
        TripTimelineWidget(
          ride: trip,
          studentId: 1,
        ),
      ],
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<TripBloc>(
          create: (context) =>
              getIt<TripBloc>()..add(TripEvent.fetchTripDetails(studentId)),
        ),
        BlocProvider<TrackingBloc>(
          create: (context) => getIt<TrackingBloc>(),
        ),
      ],
      child: this,
    );
  }
}
