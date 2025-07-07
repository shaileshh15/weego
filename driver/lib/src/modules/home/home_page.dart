import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:driver/src/navigation/app_router.dart';
import 'package:shared/shared.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../resource/generated/assets.gen.dart';
import 'widgets/dashboard_card.dart';
import 'widgets/dashboard_header.dart';
import 'widgets/dashboard_overview_card.dart';
import 'widgets/dashboard_sos_button.dart';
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
          GetIt.instance.get<HomeBloc>()..add(HomeEvent.fetchDashboardData()),
      child: this, // this as the child Important!
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<HomeBloc, HomeState>(
          builder: (context, state) {
            return switch (state) {
              Initial _ => _buildSkeletonView(context),
              Loading _ => _buildSkeletonView(context),
              Error(message: final message) => _buildErrorView(message),
              Loaded(
                driverName: final driverName,
                busId: final busId,
                completedTrips: final completedTrips,
                rating: final rating,
                todayRide: final todayRide,
                upcomingRide: final upcomingRide,
              ) =>
                _buildLoadedView(
                  context,
                  driverName,
                  busId,
                  completedTrips,
                  rating,
                  todayRide,
                  upcomingRide,
                ),
              _ => _buildSkeletonView(context),
            };
          },
        ),
      ),
    );
  }

  Widget _buildSkeletonView(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: _buildLoadedView(
        context,
        "Welcome, Tom!",
        "Bus #24",
        68,
        4.5,
        null,
        null,
      ),
    );
  }

  Widget _buildErrorView(String message) {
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
              // Retry loading
              if (GetIt.instance.isRegistered<HomeBloc>()) {
                GetIt.instance
                    .get<HomeBloc>()
                    .add(const HomeEvent.fetchDashboardData());
              }
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadedView(
    BuildContext context,
    String driverName,
    String busId,
    int completedTrips,
    double rating,
    Trip? todayRide,
    Trip? upcomingRide,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DashboardHeader(driverName: driverName, busId: busId),
          const SizedBox(height: 24),
          const Text(
            "Overview",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DashboardOverviewCard(
                  icon: Assets.images.schoolbus.image(height: 55, width: 55),
                  title: "Total trips completed",
                  value: "$completedTrips Completed Trips",
                  backgroundColor: Colors.grey.shade100,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DashboardOverviewCard(
                  icon: const Icon(Icons.star, color: Colors.amber, size: 32),
                  title: "Performance Rating",
                  value: "$rating (Excellent)",
                  backgroundColor: Colors.grey.shade100,
                  starRating: rating,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            "Quick access dashboard",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DashboardCard(
                  icon: Assets.images.schoolbus.image(height: 40, width: 40),
                  title: "Today's\nRide",
                  backgroundColor: Colors.blue.shade50,
                  onTap: context == null
                      ? null
                      : () {
                          context.router.navigate(
                              TripSummaryRoute(status: Status.scheduled));
                        },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DashboardCard(
                  icon: const Icon(Icons.location_on,
                      color: Colors.red, size: 32),
                  title: "Upcoming\nRide",
                  backgroundColor: Colors.green.shade50,
                  onTap: context == null
                      ? null
                      : () {
                          context.router.navigate(
                              TripSummaryRoute(status: Status.scheduled));
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DashboardCard(
                  icon:
                      const Icon(Icons.person_2, color: Colors.blue, size: 32),
                  title: "Contact\nadmin",
                  backgroundColor: Colors.amber.shade50,
                  onTap: context == null
                      ? null
                      : () {
                          // Navigate to contact admin
                        },
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: DashboardCard(
                  icon: const Icon(Icons.info, color: Colors.blue, size: 32),
                  title: "Need Help?",
                  backgroundColor: Colors.purple.shade50,
                  onTap: context == null
                      ? null
                      : () {
                          // Navigate to help section
                        },
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Debug button for Google Maps test
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              onPressed: () {
                context.router.pushNamed('/maps-test');
              },
              icon: const Icon(Icons.map, color: Colors.white),
              label: const Text('Test Google Maps',
                  style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),

          const SizedBox(height: 16),
          DashboardSOSButton(
            onTap: () {
              // SOS functionality
            },
          ),
        ],
      ),
    );
  }
}
