import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:parent/src/modules/live_tracking/action_buttons/action_buttons_widget.dart';
import 'package:parent/src/modules/live_tracking/bus_info/bus_info_widget.dart';
import 'package:parent/src/modules/live_tracking/student_info/student_info_widget.dart';
import 'package:timelines_plus/timelines_plus.dart';

import '../live_tracking/trip_timeline/trip_timeline_widget.dart';

class TripTrackingPage extends StatelessWidget {
  const TripTrackingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
        ],
      ),
    );
  }
}

class MapViewWidget extends StatelessWidget {
  const MapViewWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: const CameraPosition(
        target: LatLng(43.6532, -79.3832), // Toronto coordinates as placeholder
        zoom: 15,
      ),
      markers: {
        Marker(
          markerId: MarkerId('current_location'),
          position: LatLng(43.6552, -79.3822),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange),
        ),
        Marker(
          markerId: MarkerId('destination'),
          position: LatLng(43.6532, -79.3802),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
        ),
      },
      polylines: {
        const Polyline(
          polylineId: PolylineId('route'),
          points: [
            LatLng(43.6552, -79.3822),
            LatLng(43.6542, -79.3812),
            LatLng(43.6532, -79.3802),
          ],
          color: Colors.green,
          width: 5,
        ),
      },
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
    );
  }
}

class TopAppBarWidget extends StatelessWidget {
  const TopAppBarWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.black),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    "Monday April 29, 2024",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: IconButton(
                icon: const Icon(Icons.notifications_outlined, color: Colors.black),
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}









