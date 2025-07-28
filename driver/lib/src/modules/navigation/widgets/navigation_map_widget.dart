import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:geolocator/geolocator.dart';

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
    this.isLoading = false,
    this.onRecenterNeeded,
    this.onRecenterMethodAvailable,
  });

  final Location? currentLocation;
  final RideDetail rideDetail;
  final List<gmaps.LatLng> polylinePoints;
  final int currentStopIndex;
  final bool isNavigationActive;
  final Function(gmaps.GoogleMapController)? onMapCreated;
  final Function(gmaps.CameraPosition)? onCameraMove;
  final VoidCallback? onCameraIdle;
  final bool isLoading;
  final Function(bool)? onRecenterNeeded; // Callback when re-center state changes
  final Function(VoidCallback)? onRecenterMethodAvailable; // Callback to provide re-center method to parent

  @override
  State<NavigationMapWidget> createState() => _NavigationMapWidgetState();
}

class _NavigationMapWidgetState extends State<NavigationMapWidget>
    with LogMixin, TickerProviderStateMixin {
  gmaps.GoogleMapController? _mapController;
  final Set<gmaps.Marker> _markers = {};
  final Set<gmaps.Polyline> _polylines = {};

  final double cameraZoomLevel = 18;
  final double tilt = 20;

  // Performance optimization: Cache markers to avoid recreating
  final Map<String, gmaps.BitmapDescriptor> _markerIconCache = {};
  
  // Loading animation components
  AnimationController? _loadingAnimationController;
  AnimationController? _pulseAnimationController;
  Timer? _loadingRouteTimer;
  final Set<gmaps.Polyline> _loadingPolylines = {};
  final Set<gmaps.Marker> _loadingMarkers = {};
  List<gmaps.LatLng> _loadingSampleRoute = [];
  Position? _currentDevicePosition;
  Location? _lastLocation;

  // Performance optimization: Track if markers need update
  bool _markersNeedUpdate = false;

  // Performance optimization: Location-based marker updates

  // Track marker states to detect changes
  final Map<String, String> _markerStates = {};

  // Zoom-based marker sizing
  double _currentZoomLevel = 15.0;
  double _lastZoomLevel = 15.0;

  // Re-center functionality
  bool _isUserControllingCamera = false;
  bool _showRecenterButton = false;
  DateTime _lastCameraUpdate = DateTime.now();
  DateTime _lastUserInteraction = DateTime.now();  // Track when user last interacted
  gmaps.CameraPosition? _currentCameraPosition;
  
  // Location change tracking
  Location? _lastProcessedLocation;
  static const double _locationUpdateThresholdMeters = 5.0; // Only update if moved 5+ meters
  
  // Prevent concurrent marker updates
  bool _isUpdatingMarkers = false;
  
  // Safety wrapper for all camera animations
  Future<void> _safeCameraAnimation(String operation, Future<void> Function() animation, {bool force = false}) async {
    // Check if widget is still mounted before proceeding
    if (!mounted) {
      logD('📷 ❌ $operation BLOCKED - widget not mounted');
      return;
    }
    
    if (_mapController == null) {
      logD('📷 ❌ $operation BLOCKED - no map controller');
      return;
    }
    
    if (!force && _isUserControllingCamera) {
      logD('📷 ❌ $operation BLOCKED - user is controlling camera');
      return;
    }
    
    logD('📷 🤖 AUTOMATIC $operation${force ? ' (FORCED)' : ''}');
    
    // Check mounted again before setState
    if (mounted) {
      setState(() {
        _lastCameraUpdate = DateTime.now();
      });
    }
    
    try {
      await animation();
      if (mounted) {
        logD('📷 ✅ AUTOMATIC $operation completed');
      }
    } catch (e) {
      if (mounted) {
        logE('📷 ❌ Error in $operation: $e');
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _initializeVehicleMarker();
    
    // Start getting location early for better initial positioning
    _initializeCurrentLocation();
    
    // Provide re-center function to parent
    widget.onRecenterMethodAvailable?.call(recenterOnVehicle);
    
    if (widget.isLoading) {
      _setupLoadingAnimation();
      _getCurrentLocationForLoading();
    }
  }

  @override
  void didUpdateWidget(NavigationMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Check if navigation state changed
    if (oldWidget.isNavigationActive != widget.isNavigationActive) {
      if (widget.isNavigationActive && widget.currentLocation != null && !_isUserControllingCamera) {
        // Navigation just started - zoom to vehicle (only if user isn't controlling)
        logD('🗺️ Navigation started - switching to vehicle view');
        _zoomToVehicle();
      } else if (!widget.isNavigationActive) {
        // Navigation stopped - show entire route
        logD('🗺️ Navigation stopped - switching to route overview');
        _fitMapToRoute();
      }
    }
    
    logD('🔄 didUpdateWidget - Stop changed: ${oldWidget.currentStopIndex != widget.currentStopIndex}, Polyline changed: ${oldWidget.polylinePoints != widget.polylinePoints}');
    
    // Always call _updateMapData - it will handle location change detection internally
    if (oldWidget.currentLocation != widget.currentLocation ||
        oldWidget.currentStopIndex != widget.currentStopIndex ||
        oldWidget.polylinePoints != widget.polylinePoints) {
      logD('📱 Calling _updateMapData due to widget changes');
      _updateMapData();
    } else {
      logD('🚫 Skipping _updateMapData - no widget changes detected');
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

  void _initializeCurrentLocation() async {
    try {
      logD('📍 Pre-loading current location for better initial positioning...');
      
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          distanceFilter: 10,
        ),
      );
      
      if (mounted) {
        setState(() {
          _currentDevicePosition = position;
        });
        logD('📍 Pre-loaded location: ${position.latitude}, ${position.longitude}');
      }
    } catch (e) {
      logD('📍 Could not pre-load location: $e (will use fallback)');
    }
  }

  double _getBestInitialLatitude() {
    // Priority: 1. Current device position, 2. Widget location, 3. First stop, 4. Fallback
    if (_currentDevicePosition != null) {
      return _currentDevicePosition!.latitude;
    }
    
    if (widget.currentLocation != null) {
      return widget.currentLocation!.latitude;
    }
    
    if (widget.rideDetail.stops.isNotEmpty) {
      return widget.rideDetail.stops.first.latitude;
    }
    
    // Fallback to San Francisco
    return 37.7749;
  }

  double _getBestInitialLongitude() {
    // Priority: 1. Current device position, 2. Widget location, 3. First stop, 4. Fallback
    if (_currentDevicePosition != null) {
      return _currentDevicePosition!.longitude;
    }
    
    if (widget.currentLocation != null) {
      return widget.currentLocation!.longitude;
    }
    
    if (widget.rideDetail.stops.isNotEmpty) {
      return widget.rideDetail.stops.first.longitude;
    }
    
    // Fallback to San Francisco
    return -122.4194;
  }

  @override
  Widget build(BuildContext context) {
    return gmaps.GoogleMap(
              onMapCreated: (gmaps.GoogleMapController controller) {
      _mapController = controller;
      widget.onMapCreated?.call(controller);
      logD('🗺️ Google Map created');

      // Get current location in parallel to improve initial positioning
      _getCurrentLocationAndUpdateCamera();

      // Set initial view based on navigation state
      if (widget.isNavigationActive) {
        // If navigation is active, zoom to vehicle (only if user isn't controlling)
        if (widget.currentLocation != null && !_isUserControllingCamera) {
          logD('🗺️ Map created during active navigation - zooming to vehicle');
          _updateMapData();
          _zoomToVehicle();
        } else if (widget.currentLocation != null) {
          logD('🗺️ Map created during active navigation - user controlling camera, skipping zoom');
          _updateMapData();
        }
      } else {
        // If navigation not started, show entire route
        logD('🗺️ Map created before navigation - showing entire route');
        _updateMapData();
        // Wait a moment for markers to be added before fitting bounds
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) {
            _fitMapToRoute();
          }
        });
      }
              },
              initialCameraPosition: gmaps.CameraPosition(
      target: gmaps.LatLng(
        _getBestInitialLatitude(),
        _getBestInitialLongitude(),
      ),
      zoom: widget.isLoading ? 15.0 : cameraZoomLevel,
      tilt: tilt,
              ),
              markers: () {
      final markersToUse = widget.isLoading ? _loadingMarkers : _markers;
      // logD('🗺️ GoogleMap using ${widget.isLoading ? "LOADING" : "NAVIGATION"} markers: ${markersToUse.length} total');
      // logD('   isLoading: ${widget.isLoading}, isNavigationActive: ${widget.isNavigationActive}');
      // logD('   _loadingMarkers: ${_loadingMarkers.length}, _markers: ${_markers.length}');
      return markersToUse;
              }(),
              polylines: widget.isLoading ? _loadingPolylines : _polylines,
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
      _currentCameraPosition = position;
      widget.onCameraMove?.call(position);

      // Detect user camera interaction during navigation
      if (widget.isNavigationActive && !widget.isLoading) {
        _detectUserCameraControl();
      }
              },
              onCameraIdle: () {
      if ((_currentZoomLevel - _lastZoomLevel).abs() > 0.5) {
        _lastZoomLevel = _currentZoomLevel;
        _updateMarkersForZoomChange();
      }
      widget.onCameraIdle?.call();

      // Check if we should show re-center button
      if (widget.isNavigationActive && !widget.isLoading) {
        _checkIfNeedsRecentering();
      }
              },
            );
  }

  void _updateMapData() {
    logD('📍 Updating map data with location: ${widget.currentLocation?.latitude}, ${widget.currentLocation?.longitude}');
    logD('🎮 Navigation state - isLoading: ${widget.isLoading}, isNavigationActive: ${widget.isNavigationActive}');

    // Check if location has changed significantly enough to warrant marker update
    final shouldUpdateMarkers = _hasLocationSignificantlyChanged(
      _lastProcessedLocation, 
      widget.currentLocation
    );

    logD('📍 Marker update check - shouldUpdateMarkers: $shouldUpdateMarkers, _markersNeedUpdate: $_markersNeedUpdate');
    if (shouldUpdateMarkers && widget.currentLocation != null) {
      final distance = _lastProcessedLocation != null 
        ? Geolocator.distanceBetween(
            _lastProcessedLocation!.latitude,
            _lastProcessedLocation!.longitude,
            widget.currentLocation!.latitude,
            widget.currentLocation!.longitude,
          )
        : 0.0;
      logD('   Location moved: ${distance.toStringAsFixed(1)}m (threshold: ${_locationUpdateThresholdMeters}m)');
    }

    if (shouldUpdateMarkers || _markersNeedUpdate) {
      _updateMarkersOptimized();
      _lastProcessedLocation = widget.currentLocation;
      _markersNeedUpdate = false;
    }

    _updatePolylines();
  }

  void _updateMarkersOptimized() async {
    if (_isUpdatingMarkers) {
      logD('🔒 Marker update already in progress, skipping...');
      return;
    }
    
    _isUpdatingMarkers = true;
    try {
      logD('🎯 Starting marker update. Current markers: ${_markers.length}');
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
        logD('   Stop position: ${stop.latitude}, ${stop.longitude}');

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

      final removedCount = _markers.where((marker) => marker.markerId.value.startsWith('stop_')).length;
      _markers.removeWhere((marker) => marker.markerId.value.startsWith('stop_'));
      logD('🗑️ Removed $removedCount stop markers');
      _markers.addAll(newStopMarkers);
      logD('🏁 Stop markers updated. New stop markers: ${newStopMarkers.length}, Total markers: ${_markers.length}');

      // Add vehicle marker if current location is available
      if (widget.currentLocation != null) {
        logD('🚗 Adding vehicle marker at: ${widget.currentLocation!.latitude}, ${widget.currentLocation!.longitude}');
        await _addVehicleMarkerOptimized(widget.currentLocation!);
      }
      if (mounted) {
        setState(() {});
      }
    } finally {
      _isUpdatingMarkers = false;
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

  List<List<gmaps.LatLng>> _splitPolylineByStops( List<gmaps.LatLng> polylinePoints, List<Stop> stops, int currentStopIndex, ) {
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

  int _findClosestPolylinePoint( List<gmaps.LatLng> polylinePoints, gmaps.LatLng targetLocation, int startIndex, ) {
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

  double _calculateRouteDirection(Location currentLocation) {
    if (widget.polylinePoints.isEmpty) {
      logD('🧭 No polyline points available, using GPS heading');
      return double.tryParse(currentLocation.heading) ?? 0.0;
    }

    final currentPoint = gmaps.LatLng(
      currentLocation.latitude,
      currentLocation.longitude,
    );

    logD('🧭 Current location: ${currentPoint.latitude}, ${currentPoint.longitude}');
    logD('🧭 Total polyline points: ${widget.polylinePoints.length}');

    // Find the closest point on the route
    int closestIndex = _findClosestPolylinePoint(
      widget.polylinePoints,
      currentPoint,
      0,
    );

    logD('🧭 Closest polyline index: $closestIndex');

    // Look ahead to find the next point for direction calculation
    gmaps.LatLng? nextPoint;
    
    // Look ahead to get direction - reduced for more responsive steering
    const double lookAheadDistance = 30.0; // meters
    
    for (int i = closestIndex + 1; i < widget.polylinePoints.length; i++) {
      final distance = _calculateDistanceBetweenPoints(currentPoint, widget.polylinePoints[i]);
      if (distance >= lookAheadDistance) {
        nextPoint = widget.polylinePoints[i];
        logD('🧭 Found next point at index $i, distance: ${distance.toStringAsFixed(1)}m');
        break;
      }
    }

    // If no point is far enough, use a nearby point (3-5 points ahead)
    if (nextPoint == null && closestIndex < widget.polylinePoints.length - 1) {
      final lookAheadIndex = math.min(closestIndex + 5, widget.polylinePoints.length - 1);
      nextPoint = widget.polylinePoints[lookAheadIndex];
      logD('🧭 Using point at index $lookAheadIndex (${lookAheadIndex - closestIndex} points ahead)');
    }

    // If still no next point, fallback to GPS heading
    if (nextPoint == null) {
      logD('🧭 No next point found, falling back to GPS heading');
      return double.tryParse(currentLocation.heading) ?? 0.0;
    }

    logD('🧭 Next point: ${nextPoint.latitude}, ${nextPoint.longitude}');

    // Calculate bearing from current position to next point
    final bearing = _calculateBearing(currentPoint, nextPoint);
    logD('🧭 Calculated route bearing: ${bearing.toStringAsFixed(1)}°');
    
    return bearing;
  }

  double _calculateBearing(gmaps.LatLng from, gmaps.LatLng to) {
    final lat1Rad = from.latitude * (math.pi / 180);
    final lat2Rad = to.latitude * (math.pi / 180);
    final deltaLngRad = (to.longitude - from.longitude) * (math.pi / 180);

    final y = math.sin(deltaLngRad) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) - 
              math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLngRad);

    final bearingRad = math.atan2(y, x);
    final bearingDeg = bearingRad * (180 / math.pi);

    // Normalize to 0-360 degrees
    return (bearingDeg + 360) % 360;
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

  Future<void> _addVehicleMarkerOptimized(Location currentLocation) async {
    final speed = double.tryParse(currentLocation.speed ?? '0') ?? 0.0;
    final isMoving = speed > 1.0;

    // Calculate route direction for map rotation
    final gpsHeading = double.tryParse(currentLocation.heading) ?? 0.0;
    final routeHeading = _calculateRouteDirection(currentLocation);

    logD('🧭 GPS heading: $gpsHeading°, Route heading: $routeHeading°');

    // Rotate map to match route direction (only if user isn't controlling)
    if (!_isUserControllingCamera) {
      _updateMapBearing(currentLocation, routeHeading);
    } else {
      logD('🎮 Map bearing update skipped - user is controlling camera');
    }

    // Vehicle marker now always points up (no rotation needed)
    final markerKey = _createMarkerCacheKey(0.0, isMoving, speed);
    gmaps.BitmapDescriptor? markerIcon = _markerIconCache[markerKey];

    if (markerIcon == null) {
      logD('🎨 Creating new vehicle marker icon: key=$markerKey');
      markerIcon = await _createVehicleMarkerBitmap(
        heading: 0.0, // Always point up
        isMoving: isMoving,
        speed: speed,
      );
      if (markerIcon != null) {
        _markerIconCache[markerKey] = markerIcon;
        logD('✅ Vehicle marker icon created and cached successfully');
      } else {
        logE('❌ Failed to create vehicle marker icon');
        return; // Don't add marker if icon creation failed
      }
    } else {
      logD('♻️ Using cached vehicle marker icon: key=$markerKey');
    }

    if (_markerIconCache.length > 12) {
      final oldestKey = _markerIconCache.keys.first;
      _markerIconCache.remove(oldestKey);
    }

    final hadVehicleMarker = _markers.any((marker) => marker.markerId.value == 'vehicle');
    _markers.removeWhere((marker) => marker.markerId.value == 'vehicle');
    if (hadVehicleMarker) {
      logD('🗑️ Removed existing vehicle marker');
    }

    final vehicleMarker = gmaps.Marker(
      markerId: const gmaps.MarkerId('vehicle'),
      position: gmaps.LatLng(
        currentLocation.latitude,
        currentLocation.longitude,
      ),
      icon: markerIcon,
      infoWindow: gmaps.InfoWindow(
        title: 'Your Location',
        snippet: 'Route Direction: ${routeHeading.toStringAsFixed(0)}° • Speed: ${speed.toStringAsFixed(1)} m/s • ${isMoving ? 'Moving' : 'Stationary'}',
      ),
      anchor: const Offset(0.5, 0.5),
    );
    
    _markers.add(vehicleMarker);
    logD('🚗 Vehicle marker added successfully. Total markers: ${_markers.length}');

    _lastLocation = currentLocation;
  }

  Future<gmaps.BitmapDescriptor> createStopMarkerBitmap( String text, Color color, {int size = 80}) async {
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

  Future<gmaps.BitmapDescriptor> _createVehicleMarkerBitmap({ double heading = 0.0, bool isMoving = false, double speed = 0.0, double? customSize, }) async {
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

    // Draw arrow pointing upward (map will be rotated instead)
    final Path path = Path();
    path.moveTo(size.width * 0.5, size.height * 0.2);  // Top point
    path.lineTo(size.width * 0.3, size.height * 0.7);  // Bottom left
    path.lineTo(size.width * 0.5, size.height * 0.6);  // Middle notch
    path.lineTo(size.width * 0.7, size.height * 0.7);  // Bottom right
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
    // Add version for fixed up-pointing vehicle markers with map rotation
    return 'nav_v9_${roundedHeading}_${speedCategory}_$zoomCategory';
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

  void _updateMapBearing(Location currentLocation, double routeHeading) async {
    if (!widget.isNavigationActive) {
      logD('🗺️ ❌ Map bearing update BLOCKED - Navigation not active');
      return;
    }
    
    await _safeCameraAnimation('MAP BEARING UPDATE', () async {
      final currentPosition = gmaps.CameraPosition(
        target: gmaps.LatLng(
          currentLocation.latitude,
          currentLocation.longitude,
        ),
        zoom: 18.0, // Close zoom during navigation
        bearing: routeHeading, // Rotate map to match route direction
        tilt: tilt,
      );

      await _mapController!.animateCamera(
        gmaps.CameraUpdate.newCameraPosition(currentPosition),
      );
    });
  }

  gmaps.LatLngBounds _calculateRouteBounds() {
    if (widget.rideDetail.stops.isEmpty) {
      // If no stops, use current location or default
      final lat = widget.currentLocation?.latitude ?? 0.0;
      final lng = widget.currentLocation?.longitude ?? 0.0;
      return gmaps.LatLngBounds(
        southwest: gmaps.LatLng(lat - 0.01, lng - 0.01),
        northeast: gmaps.LatLng(lat + 0.01, lng + 0.01),
      );
    }

    double minLat = widget.rideDetail.stops.first.latitude;
    double maxLat = widget.rideDetail.stops.first.latitude;
    double minLng = widget.rideDetail.stops.first.longitude;
    double maxLng = widget.rideDetail.stops.first.longitude;

    // Include all stops in bounds calculation
    for (final stop in widget.rideDetail.stops) {
      minLat = math.min(minLat, stop.latitude);
      maxLat = math.max(maxLat, stop.latitude);
      minLng = math.min(minLng, stop.longitude);
      maxLng = math.max(maxLng, stop.longitude);
    }

    // Include current location if available
    if (widget.currentLocation != null) {
      minLat = math.min(minLat, widget.currentLocation!.latitude);
      maxLat = math.max(maxLat, widget.currentLocation!.latitude);
      minLng = math.min(minLng, widget.currentLocation!.longitude);
      maxLng = math.max(maxLng, widget.currentLocation!.longitude);
    }

    // Add padding to bounds
    const double padding = 0.005; // About 500 meters
    return gmaps.LatLngBounds(
      southwest: gmaps.LatLng(minLat - padding, minLng - padding),
      northeast: gmaps.LatLng(maxLat + padding, maxLng + padding),
    );
  }

  Future<void> _fitMapToRoute() async {
    await _safeCameraAnimation('FIT MAP TO ROUTE', () async {
      final bounds = _calculateRouteBounds();
      await _mapController!.animateCamera(
        gmaps.CameraUpdate.newLatLngBounds(bounds, 100.0), // 100px padding
      );
    });
  }

  Future<void> _zoomToVehicle() async {
    if (widget.currentLocation == null) {
      logD('🎯 ❌ Zoom to vehicle BLOCKED - no current location');
      return;
    }

    await _safeCameraAnimation('ZOOM TO VEHICLE', () async {
      final vehiclePosition = gmaps.CameraPosition(
        target: gmaps.LatLng(
          widget.currentLocation!.latitude,
          widget.currentLocation!.longitude,
        ),
        zoom: 18.0, // Close zoom for turn-by-turn navigation
        bearing: _calculateRouteDirection(widget.currentLocation!),
        tilt: tilt,
      );

      await _mapController!.animateCamera(
        gmaps.CameraUpdate.newCameraPosition(vehiclePosition),
      );
    });
  }

  void _detectUserCameraControl() {
    final now = DateTime.now();
    final timeSinceLastProgrammaticUpdate = now.difference(_lastCameraUpdate);
    
    logD('🎮 Camera move detected - Time since last programmatic update: ${timeSinceLastProgrammaticUpdate.inMilliseconds}ms, User controlling: $_isUserControllingCamera');
    
    // If camera moved and it's been more than 300ms since our last programmatic update,
    // assume it's user interaction. Once user starts controlling, stay in that mode
    // until they explicitly re-center
    if (timeSinceLastProgrammaticUpdate.inMilliseconds > 300) {
      if (!_isUserControllingCamera) {
        if (mounted) {
          setState(() {
            _isUserControllingCamera = true;
            _lastUserInteraction = now;
          });
        }
        logD('🎮 ✅ User is now controlling camera - BLOCKING all automatic updates');
      } else {
        // Update last user interaction time to keep user control active
        _lastUserInteraction = now;
        logD('🎮 📱 User continues controlling camera');
      }
    }
  }

  void _checkIfNeedsRecentering() {
    logD('🎯 Checking recentering - User controlling: $_isUserControllingCamera, Has location: ${widget.currentLocation != null}, Has camera position: ${_currentCameraPosition != null}');
    
    // Only check recentering when user IS controlling camera AND we have required data
    if (!_isUserControllingCamera || widget.currentLocation == null || _currentCameraPosition == null) {
      logD('🎯 Recentering check skipped - User not controlling: ${!_isUserControllingCamera}, No location: ${widget.currentLocation == null}, No camera pos: ${_currentCameraPosition == null}');
      
      // Hide re-center button when user is not controlling
      if (!_isUserControllingCamera && _showRecenterButton) {
        if (mounted) {
          setState(() {
            _showRecenterButton = false;
          });
        }
        
        // Notify parent widget that re-center is no longer needed
        widget.onRecenterNeeded?.call(false);
        
        logD('🎯 Re-center button hidden - user not controlling camera');
      }
      return;
    }

    try {
      final vehiclePosition = gmaps.LatLng(
        widget.currentLocation!.latitude,
        widget.currentLocation!.longitude,
      );

      // Calculate distance between camera center and vehicle
      final distance = _calculateDistanceBetweenPoints(
        _currentCameraPosition!.target,
        vehiclePosition,
      );

      final zoomDiff = (_currentCameraPosition!.zoom - 18.0).abs();
      
      logD('🎯 Distance from vehicle: ${distance.toStringAsFixed(1)}m, Zoom diff: ${zoomDiff.toStringAsFixed(1)}');

      // Show re-center button if camera is more than 10 meters from vehicle (very sensitive for testing)
      // or zoom level is slightly different from navigation zoom
      final needsRecentering = distance > 10 || zoomDiff > 0.2;

      logD('🎯 Needs recentering: $needsRecentering (distance: ${distance > 10}, zoom: ${zoomDiff > 0.2})');

      if (needsRecentering != _showRecenterButton) {
        if (mounted) {
          setState(() {
            _showRecenterButton = needsRecentering;
          });
        }
        
        // Notify parent widget about re-center state change
        widget.onRecenterNeeded?.call(needsRecentering);
        
        logD('🎯 Re-center button: ${needsRecentering ? 'shown' : 'hidden'}');
      }
    } catch (e) {
      logE('Error checking recentering: $e');
    }
  }

  // Public method for parent widget to call
  void recenterOnVehicle() {
     _recenterOnVehicle();
  }

  void _recenterOnVehicle() async {
    if (widget.currentLocation == null) {
      logD('🎯 ❌ Cannot re-center - no current location');
      return;
    }

    logD('🎯 👤 USER REQUESTED re-center - resetting user control flags');
    if (mounted) {
      setState(() {
        _isUserControllingCamera = false;
        _showRecenterButton = false;
      });
    }

    // Notify parent that re-center is no longer needed
    widget.onRecenterNeeded?.call(false);

    logD('🎯 👤 Re-centering on vehicle (user requested)');
    
    // Force the camera animation since this is user-requested
    await _safeCameraAnimation('USER RECENTER', () async {
      final vehiclePosition = gmaps.CameraPosition(
        target: gmaps.LatLng(
          widget.currentLocation!.latitude,
          widget.currentLocation!.longitude,
        ),
        zoom: 18.0,
        bearing: _calculateRouteDirection(widget.currentLocation!),
        tilt: tilt,
      );

      await _mapController!.animateCamera(
        gmaps.CameraUpdate.newCameraPosition(vehiclePosition),
      );
    }, force: true);
  }

  void _getCurrentLocationAndUpdateCamera() async {
    try {
      logD('📍 Getting current location in parallel with map creation...');
      
      // Get current location with high accuracy
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 0,
        ),
      );
      
      logD('📍 Got current location: ${position.latitude}, ${position.longitude}');
      
      // Update camera to current location if no existing location or if we're in loading state
      if (_mapController != null && (widget.currentLocation == null || widget.isLoading)) {
        await _safeCameraAnimation('INITIAL LOCATION POSITIONING', () async {
          final cameraPosition = gmaps.CameraPosition(
            target: gmaps.LatLng(position.latitude, position.longitude),
            zoom: widget.isLoading ? 15.0 : cameraZoomLevel,
            tilt: tilt,
          );
          
          await _mapController!.animateCamera(
            gmaps.CameraUpdate.newCameraPosition(cameraPosition),
          );
        });
      }
      
      // Update device position for future use
      if (mounted) {
        setState(() {
          _currentDevicePosition = position;
        });
      }
      
    } catch (e) {
      logE('Error getting current location: $e');
      // Fallback to existing behavior if location fails
    }
  }

  bool _hasLocationSignificantlyChanged(Location? oldLocation, Location? newLocation) {
    // If either location is null, consider it changed
    if (oldLocation == null || newLocation == null) {
      return oldLocation != newLocation;
    }

    // If we have a last processed location, use that for comparison
    final comparisonLocation = _lastProcessedLocation ?? oldLocation;

    // Calculate distance between old and new location
    final distance = Geolocator.distanceBetween(
      comparisonLocation.latitude,
      comparisonLocation.longitude,
      newLocation.latitude,
      newLocation.longitude,
    );

    final hasChanged = distance >= _locationUpdateThresholdMeters;
    
    if (hasChanged) {
      logD('📍 Location changed significantly: ${distance.toStringAsFixed(1)}m');
    }
    
    return hasChanged;
  }

  void _setupLoadingAnimation() {
    _loadingAnimationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _pulseAnimationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    _pulseAnimationController?.repeat(reverse: true);
  }

  Future<void> _getCurrentLocationForLoading() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _createDefaultLoadingRoute();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          _createDefaultLoadingRoute();
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _createDefaultLoadingRoute();
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 5),
      );

      if (mounted) {
        setState(() {
          _currentDevicePosition = position;
        });
        
        _createLoadingRouteAroundLocation(position);
        _startLoadingAnimation();
      }
    } catch (e) {
      logE('Error getting current location for loading: $e');
      _createDefaultLoadingRoute();
    }
  }

  void _createDefaultLoadingRoute() {
    _loadingSampleRoute = [
      const gmaps.LatLng(37.7749, -122.4194),
      const gmaps.LatLng(37.7849, -122.4094),
      const gmaps.LatLng(37.7949, -122.3994),
      const gmaps.LatLng(37.8049, -122.3894),
      const gmaps.LatLng(37.8149, -122.3794),
    ];
    _startLoadingAnimation();
  }

  void _createLoadingRouteAroundLocation(Position position) {
    final lat = position.latitude;
    final lng = position.longitude;
    
    _loadingSampleRoute = [
      gmaps.LatLng(lat, lng),
      gmaps.LatLng(lat + 0.005, lng + 0.008),
      gmaps.LatLng(lat + 0.012, lng + 0.015),
      gmaps.LatLng(lat + 0.018, lng + 0.005),
      gmaps.LatLng(lat + 0.025, lng + 0.012),
    ];
  }

  void _startLoadingAnimation() {
    if (!widget.isLoading) return;
    
    _loadingRouteTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted || !widget.isLoading) {
        timer.cancel();
        return;
      }
      _updateLoadingAnimation();
    });
  }

  void _updateLoadingAnimation() {
    if (_loadingSampleRoute.isEmpty || !mounted) return;
    
    setState(() {
      _loadingPolylines.clear();
      _loadingMarkers.clear();
      
      final animationProgress = (_loadingAnimationController!.value * _loadingSampleRoute.length).floor();
      if (animationProgress > 0) {
        final visiblePoints = _loadingSampleRoute.take(animationProgress + 1).toList();
        
        _loadingPolylines.add(
          gmaps.Polyline(
            polylineId: const gmaps.PolylineId('loading_route'),
            points: visiblePoints,
            color: Colors.blue.withOpacity(0.8),
            width: 6,
            patterns: [
              gmaps.PatternItem.dash(20),
              gmaps.PatternItem.gap(10),
            ],
          ),
        );
        
        for (int i = 0; i < visiblePoints.length; i++) {
          _loadingMarkers.add(
            gmaps.Marker(
              markerId: gmaps.MarkerId('loading_stop_$i'),
              position: visiblePoints[i],
              icon: gmaps.BitmapDescriptor.defaultMarkerWithHue(
                i == visiblePoints.length - 1 
                  ? gmaps.BitmapDescriptor.hueBlue 
                  : gmaps.BitmapDescriptor.hueGreen,
              ),
            ),
          );
        }
      }
    });
    
    if (_loadingAnimationController!.value >= 1.0) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && widget.isLoading) {
          _loadingAnimationController!.reset();
          _loadingAnimationController!.forward();
        }
      });
    } else {
      _loadingAnimationController!.forward();
    }
  }

  @override
  void dispose() {
    _loadingAnimationController?.dispose();
    _pulseAnimationController?.dispose();
    _loadingRouteTimer?.cancel();
    _markerIconCache.clear();
    _markers.clear();
    _polylines.clear();
    _markerStates.clear();
    super.dispose();
  }
}