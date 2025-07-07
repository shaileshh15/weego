// modules/trips/widgets/trip_map_view.dart
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:async';

class TripMapView extends StatefulWidget {
  final List<LatLng> tripCoordinates;
  final String startLocation;
  final String endLocation;

  const TripMapView({
    Key? key,
    required this.tripCoordinates,
    required this.startLocation,
    required this.endLocation,
  }) : super(key: key);

  @override
  State<TripMapView> createState() => _TripMapViewState();
}

class _TripMapViewState extends State<TripMapView> {
  final Completer<GoogleMapController> _controller = Completer();
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  @override
  void initState() {
    super.initState();
    _setMarkersAndPolylines();
  }

  void _setMarkersAndPolylines() {
    if (widget.tripCoordinates.isNotEmpty) {
      final start = widget.tripCoordinates.first;
      final end = widget.tripCoordinates.last;

      _markers = {
        Marker(
          markerId: const MarkerId('start'),
          position: start,
          infoWindow: InfoWindow(title: widget.startLocation),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueYellow),
        ),
        Marker(
          markerId: const MarkerId('end'),
          position: end,
          infoWindow: InfoWindow(title: widget.endLocation),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      };

      _polylines = {
        Polyline(
          polylineId: const PolylineId('trip'),
          points: widget.tripCoordinates,
          color: Colors.blue,
          width: 5,
        ),
      };
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GoogleMap(
          initialCameraPosition: CameraPosition(
            target: widget.tripCoordinates.isNotEmpty
                ? widget.tripCoordinates[0]
                : const LatLng(37.42796133580664, -122.085749655962),
            zoom: 14.0,
          ),
          markers: _markers,
          polylines: _polylines,
          onMapCreated: (GoogleMapController controller) {
            _controller.complete(controller);
            _fitBounds();
          },
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          mapToolbarEnabled: false,
          zoomControlsEnabled: false,
        ),
        Positioned(
          right: 16,
          bottom: 16,
          child: Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(Icons.my_location, color: Colors.green),
                  onPressed: _centerOnCurrentLocation,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: IconButton(
                  icon: const Icon(Icons.fullscreen, color: Colors.black),
                  onPressed: _fitBounds,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _fitBounds() async {
    if (widget.tripCoordinates.isEmpty) return;

    final GoogleMapController controller = await _controller.future;

    double minLat = widget.tripCoordinates.first.latitude;
    double maxLat = widget.tripCoordinates.first.latitude;
    double minLng = widget.tripCoordinates.first.longitude;
    double maxLng = widget.tripCoordinates.first.longitude;

    for (var point in widget.tripCoordinates) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - 0.01, minLng - 0.01),
          northeast: LatLng(maxLat + 0.01, maxLng + 0.01),
        ),
        50,
      ),
    );
  }

  Future<void> _centerOnCurrentLocation() async {
    if (widget.tripCoordinates.isEmpty) return;

    final GoogleMapController controller = await _controller.future;

    controller.animateCamera(
      CameraUpdate.newLatLngZoom(
        widget.tripCoordinates.first,
        16,
      ),
    );
  }
}