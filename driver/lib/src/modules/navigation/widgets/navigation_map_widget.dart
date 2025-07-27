import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';

class NavigationMapWidget extends StatefulWidget {
  const NavigationMapWidget({
    super.key,
    required this.currentLocation,
    required this.rideDetail,
    required this.polylinePoints,
    required this.currentStopIndex,
    required this.isNavigationActive,
    this.onMapCreated,
    this.onCameraMove,
    this.onCameraIdle,
  });

  final Location? currentLocation;
  final RideDetail rideDetail;
  final List<gmaps.LatLng> polylinePoints;
  final int currentStopIndex;
  final bool isNavigationActive;
  final Function(gmaps.GoogleMapController)? onMapCreated;
  final Function(gmaps.CameraPosition)? onCameraMove;
  final VoidCallback? onCameraIdle;

  @override
  State<NavigationMapWidget> createState() => _NavigationMapWidgetState();
}

class _NavigationMapWidgetState extends State<NavigationMapWidget>
    with LogMixin {
  gmaps.GoogleMapController? _mapController;
  final Set<gmaps.Marker> _markers = {};
  final Set<gmaps.Polyline> _polylines = {};

  final double cameraZoomLevel = 18;
  final double tilt = 20;

  // Performance optimization: Cache markers to avoid recreating
  final Map<String, gmaps.BitmapDescriptor> _markerIconCache = {};
  Location? _lastLocation;

  // Performance optimization: Track if markers need update
  bool _markersNeedUpdate = false;

  // Performance optimization: Throttle marker updates
  DateTime _lastMarkerUpdate = DateTime.now();
  static const Duration _markerUpdateThreshold = Duration(milliseconds: 500);

  // Track marker states to detect changes
  final Map<String, String> _markerStates = {};

  // Zoom-based marker sizing
  double _currentZoomLevel = 15.0;
  double _lastZoomLevel = 15.0;

  @override
  void initState() {
    super.initState();
    _initializeVehicleMarker();
  }

  @override
  void didUpdateWidget(NavigationMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (oldWidget.currentLocation != widget.currentLocation ||
        oldWidget.currentStopIndex != widget.currentStopIndex ||
        oldWidget.polylinePoints != widget.polylinePoints) {
      _updateMapData();
    }
  }

  void _initializeVehicleMarker() async {
    final defaultKey = _createMarkerCacheKey(0.0, false, 0.0);
    _markerIconCache[defaultKey] = await _createVehicleMarkerBitmap(
      heading: 0.0,
      isMoving: false,
      speed: 0.0,
    );
  }

  @override
  Widget build(BuildContext context) {
    return gmaps.GoogleMap(
      onMapCreated: (gmaps.GoogleMapController controller) {
        _mapController = controller;
        widget.onMapCreated?.call(controller);
        _enableMyLocation();
        // Add initial markers when map is ready
        if (widget.currentLocation != null) {
          logD('🗺️ Map created with current location: ${widget.currentLocation!.latitude}, ${widget.currentLocation!.longitude}');
          _updateMapData();
        } else {
          logD('🗺️ Map created but no current location available');
        }
      },
      initialCameraPosition: gmaps.CameraPosition(
        target: gmaps.LatLng(
          widget.currentLocation?.latitude ?? 0.0,
          widget.currentLocation?.longitude ?? 0.0,
        ),
        zoom: cameraZoomLevel,
      ),
      markers: _markers,
      polylines: _polylines,
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: false,
      trafficEnabled: false,
      buildingsEnabled: false,
      mapType: gmaps.MapType.normal,
      onCameraMove: (gmaps.CameraPosition position) {
        _currentZoomLevel = position.zoom;
        widget.onCameraMove?.call(position);
      },
      onCameraIdle: () {
        if ((_currentZoomLevel - _lastZoomLevel).abs() > 0.5) {
          _lastZoomLevel = _currentZoomLevel;
          _updateMarkersForZoomChange();
        }
        widget.onCameraIdle?.call();
      },
    );
  }

  void _updateMapData() {
    logD('📍 Updating map data with location: ${widget.currentLocation?.latitude}, ${widget.currentLocation?.longitude}');

    final now = DateTime.now();
    final shouldUpdateMarkers = now.difference(_lastMarkerUpdate) > _markerUpdateThreshold;

    if (shouldUpdateMarkers || _markersNeedUpdate) {
      _updateMarkersOptimized();
      _lastMarkerUpdate = now;
      _markersNeedUpdate = false;
    }

    _updatePolylines();
  }

  void _updateMarkersOptimized() async {
    final newStopMarkers = <gmaps.Marker>{};

    // Add stop markers
    for (int i = 0; i < widget.rideDetail.stops.length; i++) {
      final stop = widget.rideDetail.stops[i];
      final isCurrentStop = i == widget.currentStopIndex;
      final isCompleted = i < widget.currentStopIndex;

      final stopMarkerId = 'stop_$i';
      final existingMarker = _markers.where((m) => m.markerId.value == stopMarkerId).firstOrNull;

      bool needsUpdate = existingMarker == null;
      if (existingMarker != null) {
        needsUpdate = _needsStopMarkerUpdate(existingMarker, isCurrentStop, isCompleted);
      }

      if (needsUpdate) {
        final currentState = '${isCurrentStop ? 'current' : ''}${isCompleted ? 'completed' : 'pending'}';
        _markerStates[stopMarkerId] = currentState;

        logD('🏁 Creating updated marker for stop $i: current=$isCurrentStop, completed=$isCompleted');

        newStopMarkers.add(
          gmaps.Marker(
            markerId: gmaps.MarkerId(stopMarkerId),
            position: gmaps.LatLng(stop.latitude, stop.longitude),
            icon: isCurrentStop
                ? await createStopMarkerBitmap('${i + 1}', Colors.blue, size: 40)
                : isCompleted
                    ? await createStopMarkerBitmap('${i + 1}', Colors.green, size: 40)
                    : await createStopMarkerBitmap('${i + 1}', Colors.red, size: 40),
            infoWindow: gmaps.InfoWindow(
              title: stop.name.isNotEmpty ? stop.name : 'Stop ${i + 1}',
              snippet: isCurrentStop
                  ? '${stop.studentsCount} students - Current Stop'
                  : isCompleted
                      ? '${stop.studentsCount} students - Completed'
                      : '${stop.studentsCount} students - Pending',
            ),
          ),
        );
      } else {
        if (existingMarker != null) {
          newStopMarkers.add(existingMarker);
        }
      }
    }

    _markers.removeWhere((marker) => marker.markerId.value.startsWith('stop_'));
    _markers.addAll(newStopMarkers);

    // Add vehicle marker if current location is available
    if (widget.currentLocation != null) {
      logD('🚗 Adding vehicle marker at: ${widget.currentLocation!.latitude}, ${widget.currentLocation!.longitude}');
      _addVehicleMarkerOptimized(widget.currentLocation!);
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _updatePolylines() {
    _polylines.clear();

    if (widget.polylinePoints.isNotEmpty) {
      _drawProgressiveRoute(widget.polylinePoints);
    }

    if (mounted) {
      setState(() {});
    }
  }

  void _drawProgressiveRoute(List<gmaps.LatLng> polylinePoints) {
    final stops = widget.rideDetail.stops;
    final currentStopIndex = widget.currentStopIndex;

    if (stops.isEmpty) return;

    gmaps.LatLng? currentLocation;
    if (widget.currentLocation != null) {
      currentLocation = gmaps.LatLng(
        widget.currentLocation!.latitude,
        widget.currentLocation!.longitude,
      );
    } else if (polylinePoints.isNotEmpty) {
      currentLocation = polylinePoints.first;
    }

    if (currentLocation == null) return;

    final routeSegments = _splitPolylineByStops(polylinePoints, stops, currentStopIndex);

    for (int i = 0; i < routeSegments.length; i++) {
      final segment = routeSegments[i];
      if (segment.isEmpty) continue;

      Color polylineColor;
      double opacity;
      int width;
      List<gmaps.PatternItem> patterns = [];

      if (i < currentStopIndex) {
        polylineColor = Colors.grey;
        opacity = 0.4;
        width = 4;
        patterns = [
          gmaps.PatternItem.dash(10),
          gmaps.PatternItem.gap(5),
        ];
      } else if (i == currentStopIndex) {
        polylineColor = Theme.of(context).primaryColor;
        opacity = 1.0;
        width = 8;
        patterns = [];
      } else {
        polylineColor = Colors.blue;
        opacity = 0.9;
        width = 5;
        patterns = [
          gmaps.PatternItem.dot,
          gmaps.PatternItem.gap(3),
        ];
      }

      _polylines.add(
        gmaps.Polyline(
          polylineId: gmaps.PolylineId('route_segment_$i'),
          points: segment,
          color: polylineColor.withOpacity(opacity),
          width: width,
          patterns: patterns,
          startCap: gmaps.Cap.roundCap,
          endCap: gmaps.Cap.roundCap,
          jointType: gmaps.JointType.round,
          geodesic: true,
        ),
      );
    }
  }

  List<List<gmaps.LatLng>> _splitPolylineByStops(
    List<gmaps.LatLng> polylinePoints,
    List<Stop> stops,
    int currentStopIndex,
  ) {
    if (polylinePoints.isEmpty || stops.isEmpty) {
      return [polylinePoints];
    }

    final segments = <List<gmaps.LatLng>>[];
    var currentSegment = <gmaps.LatLng>[];
    var currentPolylineIndex = 0;

    for (int stopIndex = 0; stopIndex < stops.length; stopIndex++) {
      final stop = stops[stopIndex];
      final stopLocation = gmaps.LatLng(stop.latitude, stop.longitude);

      int closestPointIndex = _findClosestPolylinePoint(
        polylinePoints,
        stopLocation,
        currentPolylineIndex,
      );

      for (int i = currentPolylineIndex; i <= closestPointIndex && i < polylinePoints.length; i++) {
        currentSegment.add(polylinePoints[i]);
      }

      if (currentSegment.isNotEmpty && currentSegment.last != stopLocation) {
        currentSegment.add(stopLocation);
      }

      if (currentSegment.isNotEmpty) {
        segments.add(List.from(currentSegment));
        currentSegment = [stopLocation];
      }

      currentPolylineIndex = closestPointIndex;
    }

    for (int i = currentPolylineIndex + 1; i < polylinePoints.length; i++) {
      currentSegment.add(polylinePoints[i]);
    }

    if (currentSegment.length > 1) {
      segments.add(currentSegment);
    }

    return segments;
  }

  int _findClosestPolylinePoint(
    List<gmaps.LatLng> polylinePoints,
    gmaps.LatLng targetLocation,
    int startIndex,
  ) {
    if (polylinePoints.isEmpty) return 0;

    double minDistance = double.infinity;
    int closestIndex = startIndex;

    for (int i = startIndex; i < polylinePoints.length; i++) {
      final point = polylinePoints[i];
      final distance = _calculateDistanceBetweenPoints(point, targetLocation);

      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }

      if (i > startIndex && distance > minDistance * 2) {
        break;
      }
    }

    return closestIndex;
  }

  double _calculateDistanceBetweenPoints(gmaps.LatLng point1, gmaps.LatLng point2) {
    const double earthRadius = 6371000;

    final lat1Rad = point1.latitude * (math.pi / 180);
    final lat2Rad = point2.latitude * (math.pi / 180);
    final deltaLatRad = (point2.latitude - point1.latitude) * (math.pi / 180);
    final deltaLngRad = (point2.longitude - point1.longitude) * (math.pi / 180);

    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(deltaLngRad / 2) *
            math.sin(deltaLngRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  bool _needsStopMarkerUpdate(gmaps.Marker existingMarker, bool isCurrentStop, bool isCompleted) {
    final markerId = existingMarker.markerId.value;
    final currentState = '${isCurrentStop ? 'current' : ''}${isCompleted ? 'completed' : 'pending'}';
    final previousState = _markerStates[markerId];

    final needsUpdate = previousState != currentState;

    if (needsUpdate) {
      logD('🏁 Stop marker $markerId state changed: $previousState → $currentState');
      _markerStates[markerId] = currentState;
    }

    return needsUpdate;
  }

  void _addVehicleMarkerOptimized(Location currentLocation) async {
    final speed = double.tryParse(currentLocation.speed ?? '0') ?? 0.0;
    final isMoving = speed > 1.0;

    double heading = double.tryParse(currentLocation.heading) ?? 0.0;
    final correctedHeading = (heading + 180) % 360;

    logD('🧭 Original heading: $heading°, Corrected heading: $correctedHeading°');

    final markerKey = _createMarkerCacheKey(correctedHeading, isMoving, speed);
    gmaps.BitmapDescriptor? markerIcon = _markerIconCache[markerKey];

    if (markerIcon == null) {
      markerIcon = await _createVehicleMarkerBitmap(
        heading: correctedHeading,
        isMoving: isMoving,
        speed: speed,
      );
      _markerIconCache[markerKey] = markerIcon;

      if (_markerIconCache.length > 12) {
        final oldestKey = _markerIconCache.keys.first;
        _markerIconCache.remove(oldestKey);
      }
    }

    _markers.removeWhere((marker) => marker.markerId.value == 'vehicle');

    _markers.add(
      gmaps.Marker(
        markerId: const gmaps.MarkerId('vehicle'),
        position: gmaps.LatLng(
          currentLocation.latitude,
          currentLocation.longitude,
        ),
        icon: markerIcon,
        infoWindow: gmaps.InfoWindow(
          title: 'Your Location',
          snippet: 'Heading: ${heading.toStringAsFixed(0)}° • Speed: ${speed.toStringAsFixed(1)} m/s • ${isMoving ? 'Moving' : 'Stationary'}',
        ),
        anchor: const Offset(0.5, 0.5),
      ),
    );

    _lastLocation = currentLocation;
  }

  Future<gmaps.BitmapDescriptor> createStopMarkerBitmap(
      String text, Color color, {int size = 80}) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    
    final double radius = size / 2;
    final double shadowOffset = 3.0;
    final double borderWidth = 3.0;

    final Paint shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawCircle(
      Offset(radius + shadowOffset, radius + shadowOffset), 
      radius, 
      shadowPaint
    );

    final Paint borderPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(radius, radius), radius, borderPaint);

    final Paint circlePaint = Paint()..color = color;
    canvas.drawCircle(
      Offset(radius, radius), 
      radius - borderWidth, 
      circlePaint
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: radius * 0.9,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        radius - textPainter.width / 2,
        radius - textPainter.height / 2,
      ),
    );

    final image = await recorder.endRecording().toImage(size, size);
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();

    return gmaps.BitmapDescriptor.bytes(pngBytes);
  }

  Future<gmaps.BitmapDescriptor> _createVehicleMarkerBitmap({
    double heading = 0.0,
    bool isMoving = false,
    double speed = 0.0,
    double? customSize,
  }) async {
    // Use fixed size similar to stop markers (40px)
    final markerSize = customSize ?? 40.0;

    logD('🎨 Creating 2D circular navigation marker with heading: $heading degrees, isMoving: $isMoving, speed: ${speed.toStringAsFixed(1)}, size: ${markerSize.toStringAsFixed(1)}px');

    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Size size = Size(markerSize, markerSize);

    final Paint circlePaint = Paint()..color = Colors.blue;
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), size.width / 2, circlePaint);

    final Paint arrowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Path path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.2);
    path.lineTo(size.width * 0.3, size.height * 0.7);
    path.lineTo(size.width * 0.5, size.height * 0.6);
    path.lineTo(size.width * 0.7, size.height * 0.7);
    path.close();

    canvas.drawPath(path, arrowPaint);

    final img = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);

    return gmaps.BitmapDescriptor.bytes(data!.buffer.asUint8List());
  }

  String _createMarkerCacheKey(double heading, bool isMoving, double speed) {
    final roundedHeading = (heading / 30).round() * 30;
    final speedCategory = speed < 1
        ? 'stationary'
        : speed < 10
            ? 'slow'
            : 'fast';
    final zoomCategory = _getZoomCategory(_currentZoomLevel);
    // Add version for fixed size vehicle markers and thinner borders
    return 'nav_v4_${roundedHeading}_${speedCategory}_$zoomCategory';
  }

  double _calculateMarkerSize(double zoomLevel) {
    // Base size: 30px at zoom level 15 (much smaller for better visibility)
    const double baseSize = 30.0;
    const double baseZoom = 15.0;

    // Scale factor based on zoom level - smaller increments
    final scaleFactor = (zoomLevel - baseZoom) * 0.1 + 1.0;
    final size = baseSize * scaleFactor;

    // Clamp size between 20 and 50 pixels (much smaller range)
    return size.clamp(20.0, 50.0);
  }

  String _getZoomCategory(double zoomLevel) {
    if (zoomLevel < 12) return 'far';
    if (zoomLevel < 16) return 'medium';
    if (zoomLevel < 19) return 'close';
    return 'very_close';
  }

  void _updateMarkersForZoomChange() {
    _markerIconCache.clear();
    _markersNeedUpdate = true;

    if (_lastLocation != null) {
      _addVehicleMarkerOptimized(_lastLocation!);
    }
  }

  void _enableMyLocation() async {
    try {
      // Map style can be set via GoogleMap.style property
    } catch (e) {
      logE('Error enabling location: $e');
    }
  }

  @override
  void dispose() {
    _markerIconCache.clear();
    _markers.clear();
    _polylines.clear();
    _markerStates.clear();
    super.dispose();
  }
}