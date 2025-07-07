// presentation/pages/bus_details_page.dart
import 'package:admin/src/modules/home/current_vechiles_details/widgets/bus_card.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';
import 'package:skeletonizer/skeletonizer.dart';

import 'bus_trips_bloc.dart';

class BusDetailsPage extends StatelessWidget {
  const BusDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          context
              .read<BusTripsBloc>()
              .add(const BusTripsEvent.refreshRequested());
          return await Future.delayed(const Duration(milliseconds: 1500));
        },
        child: BlocProvider(
          create: (context) => GetIt.instance.get<BusTripsBloc>(param1: null)
            ..add(BusTripsEvent.started()),
          child: BlocBuilder<BusTripsBloc, BusTripsState>(
            builder: (context, state) {
              final bool showTitle = state is! Empty;
              return CustomScrollView(
                slivers: [
                  if (showTitle)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding:
                            const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
                        child: Text(
                          'Bus Details',
                          style: TextStyle().titleFontStyle(context),
                        ),
                      ),
                    ),
                  switch (state) {
                    Initial() => SliverToBoxAdapter(child: const SizedBox()),
                    Empty() => SliverToBoxAdapter(
                        child: const SizedBox.shrink(),
                      ),
                    Loading() => _buildSkeletonLoading(context),
                    Loaded(:final trips) => _buildTripsListSliver(trips),
                    Error(:final message) => SliverToBoxAdapter(
                        child: Center(
                          child: Text(
                            'Error: $message',
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      ),
                    _ => SliverToBoxAdapter(child: const SizedBox.shrink()),
                  },
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonLoading(BuildContext context) {
    return SliverToBoxAdapter(
      child: Skeletonizer(
        enabled: true,
        child: _buildContent(
          context,
          List.generate(
            4,
            (index) => Trip(
              id: index,
              tripType: 'regular',
              status: 'active',
              scheduledAt: DateTime.now(),
              startedAt: DateTime.now(),
              endedAt: DateTime.now().add(const Duration(hours: 1)),
              startLatitude: '21.1458',
              startLongitude: '79.0882',
              endLatitude: '21.1702',
              endLongitude: '79.0602',
              totalStops: 8,
              totalStudents: 25,
              route: Routes(
                id: index,
                name: 'Route ${index + 1}',
                depotLatitude: 'DPS, Mahal',
                depotLongitude: 'Shradha Socity, Manewada',
              ),
              vehicle: Vehicle(
                id: index,
                numberPlate: 'MH 12 0489',
                vehicleType: VehicleType.large_bus,
                capacity: 40,
              ),
              driver: Driver(
                id: index,
                fullName: 'Mohan Sharma',
                phoneNumber: '9876543210',
              ),
              attendee: Attendee(
                id: index,
                fullName: 'Attendee Name',
                phoneNumber: '9876543211',
              ),
            ),
          ),
        ),
      ),
    );
  }

  SliverList _buildTripsListSliver(List<Trip> trips) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => BusCard(trip: trips[index]),
        childCount: trips.length,
      ),
    );
  }

  Widget _buildContent(BuildContext context, List<Trip> trips) {
    return RefreshIndicator(
      onRefresh: () async {
        if (context != null) {
          context
              .read<BusTripsBloc>()
              .add(const BusTripsEvent.refreshRequested());
        }
        return await Future.delayed(const Duration(milliseconds: 1500));
      },
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16.0),
        children: [
          Text(
            'Bus Details',
            style: TextStyle().titleFontStyle(context),
          ),
          const SizedBox(height: 16),
          ...trips.map((trip) => BusCard(trip: trip)).toList(),
        ],
      ),
    );
  }
}
