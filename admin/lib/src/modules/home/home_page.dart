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

@RoutePage()
class HomePage extends StatelessWidget implements AutoRouteWrapper {
  HomePage({super.key});

  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();
  GoogleMapController? _mapController;

  final CameraPosition _kGooglePlex = CameraPosition(
    target: LatLng(49.18403, -122.84287),
    zoom: 14.4746,
  );

  Set<Marker> _createMarker() {
    return {
      Marker(
        markerId: const MarkerId('live_marker'),
        position: LatLng(49.18403, -122.84287),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.current.dashboard,
                style: TextStyle().titleFontStyle(context),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: CardsGridWidget(),
              ),
              Text(
                "Vehicle Map",
                style: TextStyle().titleFontStyle(context),
              ),
              Container(
                padding: const EdgeInsets.all(18.0),
                height: 500,
                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(15)),
                  child: GoogleMap(
                    markers: _createMarker(),
                    initialCameraPosition: _kGooglePlex,
                    onMapCreated: (GoogleMapController controller) {
                      _mapController = controller;
                      _controller.complete(controller);
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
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
