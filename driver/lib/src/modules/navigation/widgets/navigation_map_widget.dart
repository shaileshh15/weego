import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:geolocator/geolocator.dart';
import 'package:collection/collection.dart';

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
      return;
    }
    
    if (_mapController == null) {
      return;
    }
    
    if (!force && _isUserControllingCamera) {
      return;
    }
    
    // Check mounted again before setState
    if (mounted) {
      setState(() {
        _lastCameraUpdate = DateTime.now();
      });
    }
    
    try {
      await animation();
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
        _zoomToVehicle();
      } else if (!widget.isNavigationActive) {
        // Navigation stopped - show entire route
        _fitMapToRoute();
      }
    }
    
    // Handle polyline updates when route changes
    if (oldWidget.polylinePoints != widget.polylinePoints) {
      _updatePolylines();
    }

    // Handle stop marker updates only when current stop changes
    if (oldWidget.currentStopIndex != widget.currentStopIndex) {
      _updateStopMarkersOnly();
    }

    // Always call _updateMapData - it will handle location change detection internally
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

      // Get current location in parallel to improve initial positioning
     // _getCurrentLocationAndUpdateCamera();

      // Initialize polylines and stop markers on map creation
      _updatePolylines();
      _updateStopMarkersOnly();

      // Set initial view based on navigation state
      if (widget.isNavigationActive) {
        // If navigation is active, zoom to vehicle (only if user isn't controlling)
        if (widget.currentLocation != null && !_isUserControllingCamera) {
          _updateMapData();
          _zoomToVehicle();
        } else if (widget.currentLocation != null) {
          _updateMapData();
        }
      } else {
        // If navigation not started, show entire route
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
    // Reduced logging for performance
    if (widget.currentLocation != null && DateTime.now().second % 10 == 0) { // Log every 10 seconds
      logD('📍 Map update: ${widget.currentLocation!.latitude.toStringAsFixed(4)}, ${widget.currentLocation!.longitude.toStringAsFixed(4)}');
    }

    // Check if location has changed significantly enough to warrant vehicle marker update
    final shouldUpdateVehicleMarker = _hasLocationSignificantlyChanged(
      _lastProcessedLocation, 
      widget.currentLocation
    );

    // Update vehicle marker only when location changes significantly
    if (shouldUpdateVehicleMarker && widget.currentLocation != null) {
      _updateVehicleMarkerOnly();
      _lastProcessedLocation = widget.currentLocation;
    }

    // Stop markers are updated separately when stops actually change (handled in didUpdateWidget)

    // Polylines are updated only when they change (handled in didUpdateWidget)
  }

  void _updateMarkersOptimized() async {
    if (_isUpdatingMarkers) {
      logD('🔒 Marker update already in progress, skipping...');
      return;
    }
    
    _isUpdatingMarkers = true;
    try {
      // Marker update started
      final newStopMarkers = <gmaps.Marker>{};

    // Add stop markers
    for (int i = 0; i < widget.rideDetail.stops.length; i++) {
      final stop = widget.rideDetail.stops[i];
      final nextUncompletedIndex = _findNextUncompletedStopIndex(widget.rideDetail.stops);
      final isCurrentStop = i == nextUncompletedIndex;
      final isCompleted = widget.rideDetail.stops[i].completed;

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
                    ? await createStopMarkerBitmap('${i + 1}', Colors.green, size: 50)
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

      // Add vehicle marker - controlled by NavigationMapWidget for display
      if (widget.currentLocation != null) {
        // Adding vehicle marker
        await _addVehicleMarkerOptimized(widget.currentLocation!);
      }
      if (mounted) {
        setState(() {});
      }
    } finally {
      _isUpdatingMarkers = false;
    }
  }

  /// Update only vehicle marker when location changes
  void _updateVehicleMarkerOnly() async {
    if (widget.currentLocation != null) {
      // Adding vehicle marker
      await _addVehicleMarkerOptimized(widget.currentLocation!);
      if (mounted) {
        setState(() {});
      }
    }
  }

  /// Update only stop markers when current stop changes
  void _updateStopMarkersOnly() async {
    if (_isUpdatingMarkers) return;
    
    _isUpdatingMarkers = true;
    try {
      final newStopMarkers = <gmaps.Marker>{};

      // Add stop markers
      for (int i = 0; i < widget.rideDetail.stops.length; i++) {
        final stop = widget.rideDetail.stops[i];
        final nextUncompletedIndex = _findNextUncompletedStopIndex(widget.rideDetail.stops);
        final isCurrentStop = i == nextUncompletedIndex;
        final isCompleted = widget.rideDetail.stops[i].completed;

        final stopMarkerId = 'stop_$i';
        final existingMarker = _markers.where((m) => m.markerId.value == stopMarkerId).firstOrNull;

        bool needsUpdate = existingMarker == null;
        if (existingMarker != null) {
          needsUpdate = _needsStopMarkerUpdate(existingMarker, isCurrentStop, isCompleted);
        }

        if (needsUpdate) {
          final currentState = '${isCurrentStop ? 'current' : ''}${isCompleted ? 'completed' : 'pending'}';
          _markerStates[stopMarkerId] = currentState;

          newStopMarkers.add(
            gmaps.Marker(
              markerId: gmaps.MarkerId(stopMarkerId),
              position: gmaps.LatLng(stop.latitude, stop.longitude),
              icon: isCurrentStop
                  ? await createStopMarkerBitmap('${i + 1}', Colors.blue, size: 40)
                  : isCompleted
                      ? await createStopMarkerBitmap('${i + 1}', Colors.green, size: 50)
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

      // Remove old stop markers and add new ones
      final removedCount = _markers.where((marker) => marker.markerId.value.startsWith('stop_')).length;
      _markers.removeWhere((marker) => marker.markerId.value.startsWith('stop_'));
      _markers.addAll(newStopMarkers);

      if (mounted) {
        setState(() {});
      }
    } finally {
      _isUpdatingMarkers = false;
    }
  }

  void _updatePolylines() {
    logD('🛣️ POLYLINE UPDATE STARTED');
    logD('   Polyline points: ${widget.polylinePoints.length}');
    logD('   Ride stops: ${widget.rideDetail.stops.length}');
    logD('   Current stop index: ${widget.currentStopIndex}');
    logD('🔍 DEBUG: First few polyline points: ${widget.polylinePoints.take(5).toList()}');
    logD('🔍 DEBUG: Current polylines count before clear: ${_polylines.length}');
    
    _polylines.clear();

    if (widget.polylinePoints.isNotEmpty) {
      _drawColorProgressiveRoute(widget.polylinePoints);
      logD('🔍 DEBUG: Polylines count after draw: ${_polylines.length}');
    } else {
      logD('⚠️ DEBUG: No polyline points to draw!');
    }

    if (mounted) {
      setState(() {});
    }
  }

  /// Find the index of the next uncompleted stop
  int _findNextUncompletedStopIndex(List<Stop> stops) {
    for (int i = 0; i < stops.length; i++) {
      if (!stops[i].completed) {
        return i;
      }
    }
    // All stops are completed, return the last index
    return stops.length > 0 ? stops.length - 1 : 0;
  }

  void _drawColorProgressiveRoute(List<gmaps.LatLng> polylinePoints) {
    final stops = widget.rideDetail.stops;
    final currentStopIndex = widget.currentStopIndex;

    if (stops.isEmpty) return;

    // Find the next uncompleted stop index for accurate navigation
    int nextUncompletedStopIndex = _findNextUncompletedStopIndex(stops);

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

    _drawDynamicRouteSegments(polylinePoints, stops, currentLocation, nextUncompletedStopIndex);
  }

  /// Draw route segments dynamically based on current location and stop completion status
  void _drawDynamicRouteSegments(List<gmaps.LatLng> polylinePoints, List<Stop> stops, gmaps.LatLng currentLocation, int nextUncompletedStopIndex) {
    if (polylinePoints.isEmpty || stops.isEmpty) return;

    // Find current position on the route
    final currentLocationOnRoute = _findClosestPolylinePoint(polylinePoints, currentLocation, 0);
    
    // Create segments based on stop completion and current location
    final routeSegments = _createLocationBasedSegments(polylinePoints, stops, currentLocation, currentLocationOnRoute, nextUncompletedStopIndex);
    
    // Draw each segment with appropriate color
    logD('🎨 FINAL RENDERING: Drawing ${routeSegments.length} route segments');
    for (int i = 0; i < routeSegments.length; i++) {
      final segmentData = routeSegments[i];
      if (segmentData.points.isEmpty) {
        logD('   Segment $i (${segmentData.type}): SKIPPED - empty points');
        continue;
      }

      logD('   Segment $i (${segmentData.type}): ${segmentData.color} - ${segmentData.points.length} points');
      logD('🔍 DEBUG: Segment $i first/last points: ${segmentData.points.first} -> ${segmentData.points.last}');
      
      _polylines.add(
        gmaps.Polyline(
          polylineId: gmaps.PolylineId('route_segment_${segmentData.type}_$i'),
          points: segmentData.points,
          color: segmentData.color.withOpacity(segmentData.opacity),
          width: segmentData.width,
          patterns: segmentData.patterns,
          startCap: gmaps.Cap.roundCap,
          endCap: gmaps.Cap.roundCap,
          jointType: gmaps.JointType.round,
          geodesic: true,
        ),
      );
      logD('🔍 DEBUG: Added polyline with id: route_segment_${segmentData.type}_$i');
    }
    logD('🎨 FINAL RENDERING: Total polylines added to map: ${_polylines.length}');
  }

  /// Create route segments based on current location and stop completion status
  /// Simplified Logic:
  /// 1. If any stops completed -> current location to next uncompleted stops only
  /// 2. If no stops completed -> current location to all stops in sequence  
  /// 3. Always consider current location (pause/resume scenarios)
  /// 4. Follow lane-by-lane route using original polyline
  List<RouteSegmentData> _createLocationBasedSegments(
    List<gmaps.LatLng> polylinePoints, 
    List<Stop> stops, 
    gmaps.LatLng currentLocation, 
    int currentLocationIndex,
    int nextUncompletedStopIndex
  ) {
    final segments = <RouteSegmentData>[];
    
    // Check if ANY stops are completed
    final hasCompletedStops = stops.any((stop) => stop.completed);
    
    // Debug logging
    final completedStopsCount = stops.where((stop) => stop.completed).length;
    logD('🔍 ROUTE LOGIC DEBUG:');
    logD('   Total stops: ${stops.length}');
    logD('   Completed stops: $completedStopsCount');
    logD('   Has completed stops: $hasCompletedStops');
    logD('   Next uncompleted index: $nextUncompletedStopIndex');
    logD('🔍 DEBUG: Stop completion status:');
    for (int i = 0; i < stops.length; i++) {
      logD('   Stop $i: "${stops[i].name}" completed=${stops[i].completed} id=${stops[i].id}');
    }
    
    if (hasCompletedStops) {
      // CASE 1: Some stops completed -> Show current location to next uncompleted stops only
      logD('🔀 Using COMPLETED STOPS route logic');
      return _createSegmentsWithCompletedStops(
        polylinePoints, stops, currentLocation, currentLocationIndex, nextUncompletedStopIndex
      );
    } else {
      // CASE 2: No stops completed -> Show current location to all stops in sequence
      logD('🔀 Using NO COMPLETED STOPS route logic');
      return _createSegmentsNoCompletedStops(
        polylinePoints, stops, currentLocation, currentLocationIndex
      );
    }
  }

  /// Case 1: Some stops are completed - show current location to remaining uncompleted stops
  List<RouteSegmentData> _createSegmentsWithCompletedStops(
    List<gmaps.LatLng> polylinePoints,
    List<Stop> stops,
    gmaps.LatLng currentLocation,
    int currentLocationIndex,
    int nextUncompletedStopIndex,
  ) {
    final segments = <RouteSegmentData>[];
    
    if (nextUncompletedStopIndex >= stops.length) {
      // All stops completed - show remaining route to end
      if (currentLocationIndex < polylinePoints.length - 1) {
        final remainingPoints = <gmaps.LatLng>[];
        remainingPoints.add(currentLocation);
        remainingPoints.addAll(polylinePoints.sublist(currentLocationIndex + 1));
        
        segments.add(RouteSegmentData(
          points: remainingPoints,
          color: Colors.green,
          opacity: 0.5,
          width: 6,
          patterns: [gmaps.PatternItem.dash(20), gmaps.PatternItem.gap(10)],
          type: 'all_completed'
        ));
      }
      return segments;
    }

    // 1. GREEN dotted lines: Only between consecutive completed stops (straight lines)
    logD('🟢 Creating GREEN dotted lines between completed stops...');
    for (int i = 0; i < stops.length - 1; i++) {
      final currentStop = stops[i];
      final nextStop = stops[i + 1];
      
      // Only draw green segment if BOTH stops are completed
      if (currentStop.completed && nextStop.completed) {
        final currentStopLocation = gmaps.LatLng(currentStop.latitude, currentStop.longitude);
        final nextStopLocation = gmaps.LatLng(nextStop.latitude, nextStop.longitude);
        
        segments.add(RouteSegmentData(
          points: [currentStopLocation, nextStopLocation],
          color: Colors.green,
          opacity: 0.5,
          width: 6,
          patterns: [gmaps.PatternItem.dash(20), gmaps.PatternItem.gap(10)],
          type: 'completed_stop_connection_${i}_${i+1}',
        ));
        
        logD('   ✅ GREEN dotted line: Stop ${i + 1} → Stop ${i + 2}');
      }
    }

    // 2. BLUE route: From current location to uncompleted stops via proper roads
    logD('🔵 Creating BLUE route from current location to uncompleted stops...');
    
    // Find the first uncompleted stop location
    final firstUncompletedStop = stops[nextUncompletedStopIndex];
    final firstUncompletedLocation = gmaps.LatLng(
      firstUncompletedStop.latitude, 
      firstUncompletedStop.longitude
    );
    
    // Find polyline indices
    final currentLocationPolylineIndex = _findClosestPolylinePoint(polylinePoints, currentLocation, 0);
    final firstUncompletedStopPolylineIndex = _findClosestPolylinePoint(
      polylinePoints, 
      firstUncompletedLocation, 
      currentLocationPolylineIndex
    );
    
    // Create blue route from current location to first uncompleted stop
    if (currentLocationPolylineIndex < firstUncompletedStopPolylineIndex) {
      final currentToFirstUncompletedRoute = [currentLocation] + 
          polylinePoints.sublist(currentLocationPolylineIndex, firstUncompletedStopPolylineIndex + 1);
      
      segments.add(RouteSegmentData(
        points: currentToFirstUncompletedRoute,
        color: Colors.blue,
        opacity: 1.0,
        width: 8,
        patterns: [],
        type: 'active_route_to_first_uncompleted',
      ));
      
      logD('   ✅ BLUE route connection: Current location → Stop ${nextUncompletedStopIndex + 1} (${currentToFirstUncompletedRoute.length} points)');
    }
    
    // Create blue route from first uncompleted stop to end
    if (firstUncompletedStopPolylineIndex < polylinePoints.length - 1) {
      final remainingRoutePoints = polylinePoints.sublist(firstUncompletedStopPolylineIndex);
      
      segments.add(RouteSegmentData(
        points: remainingRoutePoints,
        color: Colors.blue,
        opacity: 0.3,  // Slightly transparent for future stops
        width: 8,
        patterns: [],
        type: 'future_route',
      ));
      
      logD('   ✅ FUTURE route remaining: Stop ${nextUncompletedStopIndex + 1} → End (${remainingRoutePoints.length} points)');
    }

    logD('🔚 SEGMENT CREATION COMPLETE: Created ${segments.length} total segments');
    for (int i = 0; i < segments.length; i++) {
      logD('   Final Segment $i: ${segments[i].type} - ${segments[i].color} - ${segments[i].points.length} points');
    }
    return segments;
  }

  /// Case 2: No stops completed - show current location to all stops in sequence
  List<RouteSegmentData> _createSegmentsNoCompletedStops(
    List<gmaps.LatLng> polylinePoints,
    List<Stop> stops,
    gmaps.LatLng currentLocation,
    int currentLocationIndex,
  ) {
    final segments = <RouteSegmentData>[];

    if (stops.isEmpty) {
      return segments;
    }

    // Find first stop location
    final firstStop = stops.first;
    final firstStopLocation = gmaps.LatLng(firstStop.latitude, firstStop.longitude);
    final firstStopPolylineIndex = _findClosestPolylinePoint(polylinePoints, firstStopLocation, currentLocationIndex);
    
    // SEGMENT 1: Active route (Current location → First stop) - Blue with full opacity
    if (currentLocationIndex < firstStopPolylineIndex) {
      final activeRoute = <gmaps.LatLng>[];
      activeRoute.add(currentLocation);
      activeRoute.addAll(polylinePoints.sublist(currentLocationIndex + 1, firstStopPolylineIndex + 1));
      
      segments.add(RouteSegmentData(
        points: activeRoute,
        color: Colors.blue,
        opacity: 1.0,
        width: 8,
        patterns: [],
        type: 'active_route'
      ));
      
      logD('   ✅ ACTIVE route: Current → ${firstStop.name} (${activeRoute.length} points)');
    }
    
    // SEGMENT 2: Future route (First stop → End) - Blue with very low opacity
    if (firstStopPolylineIndex < polylinePoints.length - 1) {
      final futureRoute = polylinePoints.sublist(firstStopPolylineIndex);
      
      segments.add(RouteSegmentData(
        points: futureRoute,
        color: Colors.blue,
        opacity: 0.3,  // Slightly transparent for future stops
        width: 8,
        patterns: [],
        type: 'future_route'
      ));
      
      logD('   ✅ FUTURE route: ${firstStop.name} → End (${futureRoute.length} points)');
    }

    return segments;
  }

  /// Create blue route segment with dynamic starting point
  /// - Navigation restart: Start from current location
  /// - Normal progression: Start from last completed stop
  List<gmaps.LatLng> _createBlueRouteSegment(
    List<gmaps.LatLng> polylinePoints,
    List<Stop> stops,
    List<gmaps.LatLng> originalSegment,
    gmaps.LatLng currentLocation,
    int nextUncompletedStopIndex,
    int currentLocationIndex,
  ) {
    // Determine if this is a navigation restart or normal progression
    final isNavigationRestart = _isNavigationRestart(
      polylinePoints, stops, currentLocation, nextUncompletedStopIndex, currentLocationIndex
    );
    
    if (isNavigationRestart) {
      // RESTART: Start blue route from current location
      final nextStopLocation = gmaps.LatLng(
        stops[nextUncompletedStopIndex].latitude, 
        stops[nextUncompletedStopIndex].longitude
      );
      
      final blueSegment = <gmaps.LatLng>[];
      blueSegment.add(currentLocation); // Start from current location
      
      // Find the best connection point to the route
      final nextStopIndex = _findClosestPolylinePoint(polylinePoints, nextStopLocation, currentLocationIndex);
      
      // Add route points from current location to next stop
      if (currentLocationIndex < nextStopIndex) {
        blueSegment.addAll(polylinePoints.sublist(currentLocationIndex + 1, nextStopIndex + 1));
      }
      blueSegment.add(nextStopLocation);
      
      return blueSegment;
    } else {
      // NORMAL PROGRESSION: Start blue route from last completed stop
      // Use the original segment but ensure it starts from the proper location
      if (nextUncompletedStopIndex > 0) {
        // Find the last completed stop
        final lastCompletedStopIndex = _findLastCompletedStopIndex(stops, nextUncompletedStopIndex);
        if (lastCompletedStopIndex >= 0) {
          final lastCompletedStopLocation = gmaps.LatLng(
            stops[lastCompletedStopIndex].latitude,
            stops[lastCompletedStopIndex].longitude
          );
          
          // Create route from last completed stop to next uncompleted stop
          final blueSegment = <gmaps.LatLng>[];
          blueSegment.add(lastCompletedStopLocation); // Start from last completed stop
          blueSegment.addAll(originalSegment.skip(1)); // Add rest of original segment
          
          return blueSegment;
        }
      }
      
      // Fallback: use original segment
      return originalSegment;
    }
  }

  /// Determine if this is a navigation restart vs normal progression
  bool _isNavigationRestart(
    List<gmaps.LatLng> polylinePoints,
    List<Stop> stops,
    gmaps.LatLng currentLocation,
    int nextUncompletedStopIndex,
    int currentLocationIndex,
  ) {
    // If there are no completed stops before the next uncompleted stop, it's likely a restart
    if (nextUncompletedStopIndex == 0) return true;
    
    // Check distance from current location to the route
    // If driver is far from the expected route progression, it's likely a restart
    final expectedProgressionIndex = _getExpectedProgressionIndex(stops, nextUncompletedStopIndex, polylinePoints);
    if (expectedProgressionIndex >= 0 && expectedProgressionIndex < polylinePoints.length) {
      final expectedLocation = polylinePoints[expectedProgressionIndex];
      final distanceFromExpected = _calculateDistanceBetweenPoints(currentLocation, expectedLocation);
      
      // If driver is more than 100m from expected progression, consider it a restart
      return distanceFromExpected > 100.0;
    }
    
    return false;
  }

  /// Find the last completed stop before the next uncompleted stop
  int _findLastCompletedStopIndex(List<Stop> stops, int nextUncompletedStopIndex) {
    for (int i = nextUncompletedStopIndex - 1; i >= 0; i--) {
      if (stops[i].completed) {
        return i;
      }
    }
    return -1; // No completed stops found
  }

  /// Get expected progression index on polyline based on completed stops
  int _getExpectedProgressionIndex(List<Stop> stops, int nextUncompletedStopIndex, List<gmaps.LatLng> polylinePoints) {
    final lastCompletedIndex = _findLastCompletedStopIndex(stops, nextUncompletedStopIndex);
    if (lastCompletedIndex >= 0 && polylinePoints.isNotEmpty) {
      // Return the polyline index of the last completed stop
      final lastCompletedStopLocation = gmaps.LatLng(
        stops[lastCompletedIndex].latitude,
        stops[lastCompletedIndex].longitude
      );
      return _findClosestPolylinePoint(polylinePoints, lastCompletedStopLocation, 0);
    }
    return -1;
  }

  /// Create a direct route between two points without going through intermediate stops
  List<gmaps.LatLng> _createDirectRoute(gmaps.LatLng start, gmaps.LatLng end) {
    final directPoints = <gmaps.LatLng>[];
    
    // Calculate distance between start and end
    final distance = _calculateDistanceBetweenPoints(start, end);
    
    // For short distances (< 500m), use straight line
    if (distance < 500.0) {
      return directPoints; // Just start and end points
    }
    
    // For longer distances, add a few intermediate points to create a smooth curve
    // This avoids sharp angles and makes the route look more natural
    final intermediateCount = (distance / 200.0).clamp(1, 5).round(); // 1-5 points based on distance
    
    for (int i = 1; i <= intermediateCount; i++) {
      final fraction = i / (intermediateCount + 1);
      final lat = start.latitude + (end.latitude - start.latitude) * fraction;
      final lng = start.longitude + (end.longitude - start.longitude) * fraction;
      
      directPoints.add(gmaps.LatLng(lat, lng));
    }
    
    return directPoints;
  }

  List<List<gmaps.LatLng>> _splitPolylineByStops( List<gmaps.LatLng> polylinePoints, List<Stop> stops, int currentStopIndex, ) {
    if (polylinePoints.isEmpty || stops.isEmpty) {
      logD('🛣️ Empty polyline or stops, returning original polyline');
      return [polylinePoints];
    }

    // Splitting polyline into stop segments
    logD('🛣️ Current stop index: $currentStopIndex');

    final segments = <List<gmaps.LatLng>>[];
    var currentSegment = <gmaps.LatLng>[];
    var currentPolylineIndex = 0;
    
    // Track used polyline indices to prevent reuse
    final usedIndices = <int>{};

    for (int stopIndex = 0; stopIndex < stops.length; stopIndex++) {
      final stop = stops[stopIndex];
      final stopLocation = gmaps.LatLng(stop.latitude, stop.longitude);

      // Processing stop $stopIndex
      
      // Find closest point with improved algorithm
      final closestResult = _findClosestPolylinePointImproved(
        polylinePoints,
        stopLocation,
        currentPolylineIndex,
        usedIndices,
      );
      
      final closestPointIndex = closestResult.index;
      final closestDistance = closestResult.distance;
      
      logD('🎯 Closest polyline point for stop $stopIndex: index $closestPointIndex, distance ${closestDistance.toStringAsFixed(1)}m');
      
      // Add polyline points from current position to closest point
      final segmentStart = currentPolylineIndex;
      final segmentEnd = closestPointIndex;
      
      // Adding polyline segment
      
      // Ensure we don't skip polyline points
      for (int i = segmentStart; i <= segmentEnd && i < polylinePoints.length; i++) {
        if (!usedIndices.contains(i)) {
          currentSegment.add(polylinePoints[i]);
          usedIndices.add(i);
        }
      }
      
      // If the closest point is far from the stop, add intermediate points
      if (closestDistance > 100.0 && currentSegment.isNotEmpty) {
        logD('⚠️ Stop $stopIndex is ${closestDistance.toStringAsFixed(1)}m from closest polyline point, adding intermediate points');
        final intermediatePoints = _generateIntermediatePoints(
          currentSegment.last,
          stopLocation,
          3, // Add 3 intermediate points
        );
        currentSegment.addAll(intermediatePoints);
      }

      // Always add the exact stop location
      if (currentSegment.isEmpty || currentSegment.last != stopLocation) {
        currentSegment.add(stopLocation);
      }

      // Complete this segment
      if (currentSegment.isNotEmpty) {
        segments.add(List.from(currentSegment));
        // Completed segment $stopIndex
        
        // Start next segment from this stop
        currentSegment = [stopLocation];
      }

      // Update current polyline index with safety checks
      final nextIndex = math.min(closestPointIndex + 1, polylinePoints.length - 1);
      if (nextIndex > currentPolylineIndex) {
        currentPolylineIndex = nextIndex;
      } else {
        // If we can't advance, increment by small amount to prevent infinite loops
        currentPolylineIndex = math.min(currentPolylineIndex + 1, polylinePoints.length - 1);
      }
      
      logD('📍 Advanced to polyline index $currentPolylineIndex');
    }

    // Add remaining polyline points to final segment
    final remainingPoints = polylinePoints.length - currentPolylineIndex - 1;
    if (remainingPoints > 0) {
      logD('📝 Adding $remainingPoints remaining polyline points to final segment');
      for (int i = currentPolylineIndex + 1; i < polylinePoints.length; i++) {
        if (!usedIndices.contains(i)) {
          currentSegment.add(polylinePoints[i]);
        }
      }
    }

    if (currentSegment.length > 1) {
      segments.add(currentSegment);
      logD('✅ Added final segment with ${currentSegment.length} points');
    }

    logD('🏁 Polyline splitting complete: ${segments.length} segments created');
    
    // Log segment details for debugging
    for (int i = 0; i < segments.length; i++) {
      logD('   Segment $i: ${segments[i].length} points');
    }

    return segments;
  }

  int _findClosestPolylinePoint( List<gmaps.LatLng> polylinePoints, gmaps.LatLng targetLocation, int startIndex, ) {
    final result = _findClosestPolylinePointImproved(
      polylinePoints, 
      targetLocation, 
      startIndex, 
      <int>{}
    );
    return result.index;
  }
  
  /// Improved method to find closest polyline point with better algorithm
  ClosestPointResult _findClosestPolylinePointImproved(
    List<gmaps.LatLng> polylinePoints,
    gmaps.LatLng targetLocation,
    int startIndex,
    Set<int> usedIndices,
  ) {
    if (polylinePoints.isEmpty) {
      return ClosestPointResult(index: 0, distance: 0.0);
    }

    double minDistance = double.infinity;
    int closestIndex = startIndex;
    
    // Search strategy: look ahead more intelligently
    final searchRange = math.min(polylinePoints.length, startIndex + 50); // Look ahead up to 50 points
    
    // First pass: search from startIndex to reasonable range
    for (int i = startIndex; i < searchRange; i++) {
      if (usedIndices.contains(i)) continue;
      
      final point = polylinePoints[i];
      final distance = _calculateDistanceBetweenPoints(point, targetLocation);

      if (distance < minDistance) {
        minDistance = distance;
        closestIndex = i;
      }
    }
    
    // If we didn't find a good match in the near range, search the entire remaining polyline
    if (minDistance > 200.0 && searchRange < polylinePoints.length) {
      logD('🔍 Initial search found point ${minDistance.toStringAsFixed(1)}m away, expanding search');
      
      for (int i = searchRange; i < polylinePoints.length; i++) {
        if (usedIndices.contains(i)) continue;
        
        final point = polylinePoints[i];
        final distance = _calculateDistanceBetweenPoints(point, targetLocation);

        if (distance < minDistance) {
          minDistance = distance;
          closestIndex = i;
        }
        
        // If we found a very close point, we can stop searching
        if (distance < 50.0) {
          break;
        }
      }
    }
    
    // Final validation: ensure we're not going backwards unless necessary
    if (closestIndex < startIndex && minDistance > 100.0) {
      logD('⚠️ Closest point is behind start index, but distance is ${minDistance.toStringAsFixed(1)}m');
      // Allow backwards movement only if the distance is significantly better
      bool allowBackwards = false;
      
      // Check if moving forward gives us a much worse result
      if (startIndex < polylinePoints.length) {
        final forwardDistance = _calculateDistanceBetweenPoints(
          polylinePoints[startIndex], 
          targetLocation
        );
        if (minDistance < forwardDistance * 0.5) { // 50% better
          allowBackwards = true;
        }
      }
      
      if (!allowBackwards) {
        closestIndex = startIndex;
        minDistance = _calculateDistanceBetweenPoints(
          polylinePoints[startIndex], 
          targetLocation
        );
      }
    }

    return ClosestPointResult(index: closestIndex, distance: minDistance);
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

    // Processing current location

    // Find the closest point on the route
    int closestIndex = _findClosestPolylinePoint(
      widget.polylinePoints,
      currentPoint,
      0,
    );


    // Look ahead to find the next point for direction calculation
    gmaps.LatLng? nextPoint;
    
    // Look ahead to get direction - reduced for more responsive steering
    const double lookAheadDistance = 30.0; // meters
    
    for (int i = closestIndex + 1; i < widget.polylinePoints.length; i++) {
      final distance = _calculateDistanceBetweenPoints(currentPoint, widget.polylinePoints[i]);
      if (distance >= lookAheadDistance) {
        nextPoint = widget.polylinePoints[i];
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


    // Calculate bearing from current position to next point
    final bearing = _calculateBearing(currentPoint, nextPoint);
    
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

    // GPS heading: $gpsHeading°, Route heading: $routeHeading°

    // Rotate map to match route direction (only if user isn't controlling)
    if (!_isUserControllingCamera) {
      _updateMapBearing(currentLocation, routeHeading);
    } else {
    }

    // Vehicle marker now always points up (no rotation needed)
    final markerKey = _createMarkerCacheKey(0.0, isMoving, speed);
    gmaps.BitmapDescriptor? markerIcon = _markerIconCache[markerKey];

    if (markerIcon == null) {
      markerIcon = await _createVehicleMarkerBitmap(
        heading: 0.0, // Always point up
        isMoving: isMoving,
        speed: speed,
      );
      if (markerIcon != null) {
        _markerIconCache[markerKey] = markerIcon;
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

    // Re-add vehicle marker after zoom change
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
    
    // Camera move detected (logging reduced for performance)
    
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
        // User is now controlling camera
      } else {
        // Update last user interaction time to keep user control active
        _lastUserInteraction = now;
        // User continues controlling camera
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
    
    // Location change detected
    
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

  /// Validate and fix route segments to prevent straight lines
  List<List<gmaps.LatLng>> _validateAndFixSegments(List<List<gmaps.LatLng>> segments, List<Stop> stops,) {
    final fixedSegments = <List<gmaps.LatLng>>[];
    
    logD('🔧 Validating ${segments.length} route segments');
    
    for (int i = 0; i < segments.length; i++) {
      final segment = segments[i];
      
      if (segment.isEmpty) {
        logD('⚠️ Segment $i is empty, skipping');
        continue;
      }
      
      if (segment.length == 1) {
        logD('⚠️ Segment $i has only 1 point, keeping as-is');
        fixedSegments.add(segment);
        continue;
      }
      
      // Check if segment is a straight line (potential issue)
      final isStraightLine = _isSegmentStraightLine(segment);
      
      if (isStraightLine && segment.length == 2) {
        logD('🚨 Segment $i appears to be a straight line, adding intermediate points');
        
        // Generate a more realistic route between the two points
        final enhancedSegment = _enhanceSegmentWithIntermediatePoints(
          segment.first,
          segment.last,
          5, // Add 5 intermediate points
        );
        
        fixedSegments.add(enhancedSegment);
        logD('✨ Enhanced segment $i from ${segment.length} to ${enhancedSegment.length} points');
      } else {
        // Segment looks good, use as-is
        fixedSegments.add(segment);
        logD('✅ Segment $i validated with ${segment.length} points');
      }
    }
    
    // Final validation: check for gaps between segments
    final connectedSegments = _ensureSegmentContinuity(fixedSegments, stops);
    
    return connectedSegments;
  }
  
  /// Check if a segment is likely a straight line
  bool _isSegmentStraightLine(List<gmaps.LatLng> segment) {
    if (segment.length < 3) {
      // If only 2 points, it's definitely a straight line
      return segment.length == 2;
    }
    
    // Check if all points are roughly in a straight line
    final start = segment.first;
    final end = segment.last;
    
    // Calculate expected bearing for straight line
    final expectedBearing = _calculateBearing(start, end);
    
    // Check intermediate points
    int straightPoints = 0;
    for (int i = 1; i < segment.length - 1; i++) {
      final point = segment[i];
      final bearingToPoint = _calculateBearing(start, point);
      final bearingDiff = (expectedBearing - bearingToPoint).abs();
      
      // If bearing difference is small, it's likely a straight line
      if (bearingDiff < 5.0 || bearingDiff > 355.0) { // 5 degree tolerance
        straightPoints++;
      }
    }
    
    // If most points are in a straight line, consider it problematic
    final straightRatio = straightPoints / (segment.length - 2);
    return straightRatio > 0.8; // 80% of points are straight
  }
  
  /// Ensure segments are properly connected
  List<List<gmaps.LatLng>> _ensureSegmentContinuity(List<List<gmaps.LatLng>> segments, List<Stop> stops,) {
    if (segments.length <= 1) return segments;
    
    final connectedSegments = <List<gmaps.LatLng>>[];
    
    for (int i = 0; i < segments.length; i++) {
      final segment = List<gmaps.LatLng>.from(segments[i]);
      
      // Check connection to previous segment
      if (i > 0 && connectedSegments.isNotEmpty) {
        final prevSegment = connectedSegments.last;
        if (prevSegment.isNotEmpty && segment.isNotEmpty) {
          final gap = _calculateDistanceBetweenPoints(prevSegment.last, segment.first);
          
          if (gap > 50.0) { // 50m gap threshold
            logD('🔗 Gap detected between segments ${i-1} and $i: ${gap.toStringAsFixed(1)}m');
            
            // Add connecting points
            final connectionPoints = _generateIntermediatePoints(
              prevSegment.last,
              segment.first,
              2, // Add 2 connecting points
            );
            
            // Add connection points to current segment
            segment.insertAll(0, connectionPoints);
            logD('✨ Added ${connectionPoints.length} connection points');
          }
        }
      }
      
      connectedSegments.add(segment);
    }
    
    return connectedSegments;
  }
  
  /// Enhanced method to generate intermediate points with realistic routing
  List<gmaps.LatLng> _enhanceSegmentWithIntermediatePoints(gmaps.LatLng start, gmaps.LatLng end, int count,
  ) {
    final points = <gmaps.LatLng>[start];
    
    if (count <= 0) {
      points.add(end);
      return points;
    }
    
    final distance = _calculateDistanceBetweenPoints(start, end);
    
    // For very short distances, just add a simple intermediate point
    if (distance < 100.0) {
      final midLat = (start.latitude + end.latitude) / 2;
      final midLng = (start.longitude + end.longitude) / 2;
      points.add(gmaps.LatLng(midLat, midLng));
      points.add(end);
      return points;
    }
    
    // Generate more realistic curved path for longer distances
    for (int i = 1; i <= count; i++) {
      final t = i / (count + 1);
      
      // Basic linear interpolation
      final lat = start.latitude + (end.latitude - start.latitude) * t;
      final lng = start.longitude + (end.longitude - start.longitude) * t;
      
      // Add curve variation to simulate real roads
      final curveOffset = math.sin(t * math.pi) * 0.001; // Curve amplitude
      final bearing = _calculateBearing(start, end);
      
      // Apply perpendicular offset for curve
      final perpBearing = (bearing + 90) * (math.pi / 180);
      final latOffset = curveOffset * math.cos(perpBearing);
      final lngOffset = curveOffset * math.sin(perpBearing);
      
      points.add(gmaps.LatLng(
        lat + latOffset,
        lng + lngOffset,
      ));
    }
    
    points.add(end);
    return points;
  }
  
  /// Generate intermediate points between two locations to smooth routes
  List<gmaps.LatLng> _generateIntermediatePoints(
    gmaps.LatLng start,
    gmaps.LatLng end,
    int count,
  ) {
    final points = <gmaps.LatLng>[];
    
    if (count <= 0) return points;
    
    for (int i = 1; i <= count; i++) {
      final fraction = i / (count + 1);
      final lat = start.latitude + (end.latitude - start.latitude) * fraction;
      final lng = start.longitude + (end.longitude - start.longitude) * fraction;
      
      // Add slight randomness to make it look more natural (very small offset)
      final offset = (math.sin(fraction * math.pi) * 0.0001) * (i % 2 == 0 ? 1 : -1);
      
      points.add(gmaps.LatLng(lat + offset, lng + offset));
    }
    
    return points;
  }

  /// Debug utility to analyze polyline segmentation issues
  void _debugPolylineSegmentation(List<gmaps.LatLng> polylinePoints, List<Stop> stops) {
    return; // Disabled for performance
    
    logD('🔍=== POLYLINE SEGMENTATION DEBUG ===');
    logD('Polyline points: ${polylinePoints.length}');
    logD('Stops: ${stops.length}');
    
    if (polylinePoints.isEmpty || stops.isEmpty) {
      logD('⚠️ Cannot debug: empty polyline or stops');
      return;
    }
    
    // Analyze distances between consecutive polyline points
    final distances = <double>[];
    for (int i = 0; i < polylinePoints.length - 1; i++) {
      final distance = _calculateDistanceBetweenPoints(
        polylinePoints[i], 
        polylinePoints[i + 1]
      );
      distances.add(distance);
    }
    
    if (distances.isNotEmpty) {
      final avgDistance = distances.reduce((a, b) => a + b) / distances.length;
      final maxDistance = distances.reduce(math.max);
      final minDistance = distances.reduce(math.min);
      
      logD('Polyline point spacing:');
      logD('  Average: ${avgDistance.toStringAsFixed(1)}m');
      logD('  Max: ${maxDistance.toStringAsFixed(1)}m');
      logD('  Min: ${minDistance.toStringAsFixed(1)}m');
      
      // Flag potential issues
      if (maxDistance > 1000) {
        logD('⚠️ WARNING: Large gap detected (${maxDistance.toStringAsFixed(1)}m) - may cause straight lines');
      }
      
      if (avgDistance > 200) {
        logD('⚠️ WARNING: Polyline points are sparse (avg ${avgDistance.toStringAsFixed(1)}m) - may need densification');
      }
    }
    
    // Analyze stop-to-polyline relationships
    for (int i = 0; i < stops.length; i++) {
      final stop = stops[i];
      final stopLocation = gmaps.LatLng(stop.latitude, stop.longitude);
      
      // Find closest polyline point
      double minDist = double.infinity;
      int closestIndex = 0;
      
      for (int j = 0; j < polylinePoints.length; j++) {
        final dist = _calculateDistanceBetweenPoints(polylinePoints[j], stopLocation);
        if (dist < minDist) {
          minDist = dist;
          closestIndex = j;
        }
      }
      
      logD('Stop $i (${stop.name}):');
      logD('  Position: ${stop.latitude.toStringAsFixed(4)}, ${stop.longitude.toStringAsFixed(4)}');
      logD('  Closest polyline point: index $closestIndex, distance ${minDist.toStringAsFixed(1)}m');
      
      if (minDist > 200) {
        logD('⚠️ WARNING: Stop $i is far from polyline (${minDist.toStringAsFixed(1)}m)');
      }
    }
    
    logD('=== END POLYLINE SEGMENTATION DEBUG ===\n');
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

/// Result class for closest point search
class ClosestPointResult {
  final int index;
  final double distance;
  
  const ClosestPointResult({
    required this.index,
    required this.distance,
  });
}

/// Data class for route segment information
class RouteSegmentData {
  final List<gmaps.LatLng> points;
  final Color color;
  final double opacity;
  final int width;
  final List<gmaps.PatternItem> patterns;
  final String type;
  
  const RouteSegmentData({
    required this.points,
    required this.color,
    required this.opacity,
    required this.width,
    required this.patterns,
    required this.type,
  });
}