import 'dart:async';

import 'package:admin/src/modules/home/home_bloc.dart';
import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:resources/resources.dart';
import 'package:shared/shared.dart';

import 'cards_grid.dart';
import 'current_vechiles_details/bus_details_page.dart';

@RoutePage()
class HomePage extends StatelessWidget implements AutoRouteWrapper {
  const HomePage({super.key});

  // final Completer<GoogleMapController> _controller =
  //     Completer<GoogleMapController>();
  // GoogleMapController? _mapController;

  // final CameraPosition _kGooglePlex = CameraPosition(
  //   target: LatLng(49.18403, -122.84287),
  //   zoom: 14.4746,
  // );

  // Set<Marker> _createMarker() {
  //   return {
  //     Marker(
  //       markerId: const MarkerId('live_marker'),
  //       position: LatLng(49.18403, -122.84287),
  //     ),
  //   };
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
            sliver: SliverToBoxAdapter(
              child: Text(
                S.current.dashboard,
                style: TextStyle().titleFontStyle(context),
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            sliver: SliverToBoxAdapter(
              child: CardsGridWidget(),
            ),
          ),

          // Text(
          //   "Vehicle Map",
          //   style: TextStyle().titleFontStyle(context),
          // ),
          SliverPadding(
            padding: const EdgeInsets.all(16.0),
            sliver: SliverToBoxAdapter(
              child: SizedBox( height: MediaQuery.of(context).size.height * 0.8, child: BusDetailsPage()),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance.get<HomeBloc>(),
      child: this, // this as the child Important!
    );
  }
}
