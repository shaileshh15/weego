import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:shared/shared.dart';
import '../services/progressive_route_manager.dart';

class ProgressiveNavigationMapWidget extends StatefulWidget {
  const ProgressiveNavigationMapWidget({
    super.key,
    required this.polylines,
    required this.markers,
    required this.vehiclePosition,
    required this.routeSegments,
    required this.activeSegmentIndex,
    required this.onMapCreated,
    this.onCameraMove,
  });

  final Set<gmaps.Polyline> polylines;
  final Set<gmaps.Marker> markers;
  final gmaps.LatLng vehiclePosition;
  final List<RouteSegment> routeSegments;
  final int activeSegmentIndex;
  final Function(gmaps.GoogleMapController) onMapCreated;
  final Function(gmaps.CameraPosition)? onCameraMove;

  @override
  State<ProgressiveNavigationMapWidget> createState() => _ProgressiveNavigationMapWidgetState();
}

class _ProgressiveNavigationMapWidgetState extends State<ProgressiveNavigationMapWidget>
    with LogMixin {
  gmaps.GoogleMapController? _controller;
  Set<gmaps.Marker> _allMarkers = {};

  @override
  void initState() {
    super.initState();
    _updateMarkers();
  }

  @override
  void didUpdateWidget(ProgressiveNavigationMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.vehiclePosition != widget.vehiclePosition ||
        oldWidget.markers != widget.markers) {
      _updateMarkers();
    }
  }

  void _updateMarkers() {
    _allMarkers = Set<gmaps.Marker>.from(widget.markers);
    
    // Add dynamic vehicle marker
    _allMarkers.add(
      gmaps.Marker(
        markerId: const gmaps.MarkerId('vehicle'),
        position: widget.vehiclePosition,
        icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
          gmaps.BitmapDescriptor.hueAzure,
        ),
        infoWindow: const gmaps.InfoWindow(
          title: 'Your Vehicle',
          snippet: 'Current Position',
        ),
        rotation: 0.0, // This would be updated with actual bearing
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      child: gmaps.GoogleMap(
        onMapCreated: (gmaps.GoogleMapController controller) {
          _controller = controller;
          widget.onMapCreated(controller);
          logD('🗺️ Progressive navigation map created');
        },
        onCameraMove: widget.onCameraMove,
        initialCameraPosition: gmaps.CameraPosition(
          target: widget.vehiclePosition,
          zoom: 16.0,
          tilt: 20.0,
        ),
        polylines: widget.polylines,
        markers: _allMarkers,
        myLocationEnabled: false, // We handle vehicle marker manually
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        compassEnabled: true,
        rotateGesturesEnabled: true,
        scrollGesturesEnabled: true,
        tiltGesturesEnabled: true,
        zoomGesturesEnabled: true,
        mapType: gmaps.MapType.normal,
        trafficEnabled: true,
        buildingsEnabled: true,
        indoorViewEnabled: false,
        // Add navigation mode styling
        style: '''[
          {
            "featureType": "poi",
            "elementType": "labels",
            "stylers": [
              {
                "visibility": "off"
              }
            ]
          }
        ]''',
      ),
    );
  }
}