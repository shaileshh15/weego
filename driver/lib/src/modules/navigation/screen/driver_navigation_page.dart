import 'dart:async';
import 'dart:math';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart' hide NavigationMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'package:shimmer/shimmer.dart';
import 'package:geolocator/geolocator.dart';
import '../bloc/driver_navigation_bloc.dart';
import '../model/navigation_instruction.dart';
import '../widgets/student_list_bottom_sheet.dart';
import '../widgets/navigation_instruction_card.dart';
import '../widgets/compact_navigation_panel.dart';
import '../widgets/navigation_status_overlay.dart';
import '../widgets/navigation_map_widget.dart';
import '../widgets/navigation_dialogs.dart';

@RoutePage()
class DriverNavigation1Page extends StatelessWidget {
  const DriverNavigation1Page({
    super.key,
    required this.tripId,
  });

  final int tripId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => GetIt.instance<DriverNavigationBloc>()
        ..add(DriverNavigationEvent.initializeNavigation(tripId)),
      child: _DriverNavigationView(tripId: tripId),
    );
  }
}

class _DriverNavigationView extends StatefulWidget {
  const _DriverNavigationView({super.key, required this.tripId});

  final int tripId;

  @override
  State<_DriverNavigationView> createState() => _DriverNavigationViewState();
}

class _DriverNavigationViewState extends State<_DriverNavigationView>
    with LogMixin, TickerProviderStateMixin {
  gmaps.GoogleMapController? _mapController;
  final double cameraZoomLevel = 18;
  final double tilt = 20;

  // Note: GoogleNavigationViewController removed as it wasn't used
  final Set<gmaps.Marker> _markers = {};
  final Set<gmaps.Polyline> _polylines = {};
  bool _isStudentBottomSheetShowing = false;

  // Animation controllers for smooth vehicle movement
  late AnimationController _vehicleAnimationController;
  late AnimationController _headingAnimationController;
  Animation<double>? _positionAnimation;
  Animation<double>? _headingAnimation;
  gmaps.LatLng? _previousVehiclePosition;
  double _previousVehicleHeading = 0.0;
  Timer? _vehicleUpdateTimer;

  // Track arrival dialog state
  bool _isArrivalDialogShowing = false;
  int? _lastArrivalStopIndex;

  // Performance optimization: Cache markers to avoid recreating
  final Map<String, gmaps.BitmapDescriptor> _markerIconCache = {};
  Location? _lastLocation; // Store last location to calculate bearing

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

  // Re-center functionality
  bool _showRecenterButton = false;
  VoidCallback? _recenterCallback;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controllers for smooth vehicle movement
    _vehicleAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800), // Smooth 0.8s transition
    );
    
    _headingAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600), // Smooth 0.6s heading transition
    );
    
    _initializeVehicleMarker();
  }

  void _initializeVehicleMarker() async {
    // Cache the default navigation marker with zoom-based sizing
    final defaultKey = _createMarkerCacheKey(0.0, false, 0.0);
    _markerIconCache[defaultKey] = await _createVehicleMarkerBitmap(
      heading: 0.0,
      isMoving: false,
      speed: 0.0,
    );
  }

  void _recenterOnVehicle() {
    try {
      if (_recenterCallback != null) {
        _recenterCallback!();
        logD('🎯 Re-center triggered successfully from navigation page');
      } else {
        logE('🎯 Could not re-center - callback not available');
      }
    } catch (e) {
      logE('🎯 Error triggering re-center: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _onWillPop(),
      child: Scaffold(
        body: BlocConsumer<DriverNavigationBloc, DriverNavigationState>(
          listener: _handleStateChange,
          builder: _buildContent,
        ),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    return await NavigationDialogs.showExitConfirmationDialog(context) ?? false;
  }

  void _handleStateChange(BuildContext context, DriverNavigationState state) {
    switch (state) {
      case Initial():
        // Handle initial state
        break;
      case Loading():
        // Handle loading state
        break;
      case Loaded():
        if (state.currentLocation != null) {
          logD(
              '🗺️ UI received location update: ${state.currentLocation!.latitude}, ${state.currentLocation!.longitude}');
        }
        _updateMapData(
          rideDetail: state.rideDetail,
          currentLocation: state.currentLocation,
          polylinePoints: state.polylinePoints,
          currentStopIndex: state.currentStopIndex,
          isNavigationActive: state.isNavigationActive,
        );

        if (state.showStudentDetails && !_isStudentBottomSheetShowing) {
          _showStudentBottomSheet(state.studentsAtCurrentStop);
        } else if (!state.showStudentDetails && _isStudentBottomSheetShowing) {
          // Close bottom sheet if state changed to not show student details
          context.router.maybePop();
          _isStudentBottomSheetShowing = false;
        }

        // Show arrival dialog only once per stop
        if (state.hasArrivedAtCurrentStop &&
            state.isNavigationActive &&
            !_isArrivalDialogShowing &&
            _lastArrivalStopIndex != state.currentStopIndex) {
          _showArrivalDialog(state.rideDetail.stops[state.currentStopIndex]);
        }

        // Reset arrival dialog flag when moving to next stop
        if (!state.hasArrivedAtCurrentStop && _isArrivalDialogShowing) {
          _isArrivalDialogShowing = false;
          _lastArrivalStopIndex = null;
        }

        // Focus camera when navigation starts
        if (state.isNavigationActive && state.currentLocation != null) {
          _focusOnCurrentLocation(state.currentLocation!);
        }
        break;
      case Error():
        // _showErrorBanner(state.message);
        errorToast(context,
            errorTitle: "Error", errorDescription: state.message);
        break;
    }
  }

  Widget _buildContent(BuildContext context, DriverNavigationState state) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      switchInCurve: Curves.easeInOut,
      switchOutCurve: Curves.easeInOut,
      child: _getStateContent(state),
    );
  }

  Widget _getStateContent(DriverNavigationState state) {
    switch (state) {
      case Initial():
        return Container(
          key: const ValueKey('initial'),
          child: _buildInitialView(),
        );
      case Loading():
        return Container(
          key: const ValueKey('loading'),
          child: _buildLoadingView(),
        );
      case Loaded():
        return Container(
          key: ValueKey('loaded_${state.isNavigationActive}'),
          child: _buildNavigationView(
            rideDetail: state.rideDetail,
            currentLocation: state.currentLocation,
            currentStopIndex: state.currentStopIndex,
            studentsAtCurrentStop: state.studentsAtCurrentStop,
            polylinePoints: state.polylinePoints,
            navigationInstructions: state.navigationInstructions,
            timeToNextStop: state.timeToNextStop,
            distanceToNextStop: state.distanceToNextStop,
            isNavigationActive: state.isNavigationActive,
            isStartingTrip: state.isStartingTrip,
            hasArrivedAtCurrentStop: state.hasArrivedAtCurrentStop,
            currentInstruction: state.currentInstruction,
            isPaused: state.isPaused,
            isOffRoute: state.isOffRoute,
            isRerouting: state.isRerouting,
            showEndTripConfirmation: state.showEndTripConfirmation,
            navigationMode: state.navigationMode,
            speedKmh: state.speedKmh,
            estimatedArrivalTime: state.estimatedArrivalTime,
          ),
        );
      case Error():
        return Container(
          key: const ValueKey('error'),
          child: _buildErrorStateView(state.message),
        );
    }
  }

  Widget _buildInitialView() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: Colors.grey[100],
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
              ),
              SizedBox(height: 24),
              Text(
                'Preparing Navigation',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Loading trip details and map data...',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Scaffold(
      body: Stack(
        children: [
          // Use the same NavigationMapWidget but in loading mode
          NavigationMapWidget(
            currentLocation: null,
            rideDetail: RideDetail(
              id: 0,
              route: Routes(),
              driver: Driver(),
              vehicle: Vehicle(),
              stops: [],
              students: [],
              status: '',
            ),
            polylinePoints: const [],
            currentStopIndex: 0,
            isNavigationActive: false,
            isLoading: true,
          ),
          
          // Loading overlay
          Container(
            width: double.infinity,
            height: double.infinity,
            color: Colors.black.withOpacity(0.3),
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.navigation,
                      color: Colors.blue,
                      size: 48,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Preparing your route...',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Setting up navigation',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                    SizedBox(height: 16),
                    SizedBox(
                      width: 200,
                      child: LinearProgressIndicator(
                        backgroundColor: Colors.grey,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.blue),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationView({
    required RideDetail rideDetail,
    required Location? currentLocation,
    required int currentStopIndex,
    required List<RideStudent> studentsAtCurrentStop,
    required List<gmaps.LatLng> polylinePoints,
    required List<NavigationInstruction> navigationInstructions,
    required Duration? timeToNextStop,
    required double? distanceToNextStop,
    required bool isNavigationActive,
    required bool isStartingTrip,
    required bool hasArrivedAtCurrentStop,
    required NavigationInstruction? currentInstruction,
    required bool isPaused,
    required bool isOffRoute,
    required bool isRerouting,
    required bool showEndTripConfirmation,
    required NavigationMode navigationMode,
    required double? speedKmh,
    required String? estimatedArrivalTime,
  }) {
    return Scaffold(
      body: Stack(
        children: [
          // Google Navigation Map
          NavigationMapWidget(
            currentLocation: currentLocation,
            rideDetail: rideDetail,
            polylinePoints: polylinePoints,
            currentStopIndex: currentStopIndex,
            isNavigationActive: isNavigationActive,
            onMapCreated: (controller) {
              _mapController = controller;
              _enableMyLocation();
            },
            onCameraMove: (position) {
              _currentZoomLevel = position.zoom;
            },
            onCameraIdle: () {
              if ((_currentZoomLevel - _lastZoomLevel).abs() > 0.5) {
                _lastZoomLevel = _currentZoomLevel;
                _updateMarkersForZoomChange();
              }
            },
            onRecenterNeeded: (showButton) {
              setState(() {
                _showRecenterButton = showButton;
              });
              logD('🎯 Re-center button visibility changed: $showButton');
            },
            onRecenterMethodAvailable: (recenterMethod) {
              _recenterCallback = recenterMethod;
              logD('🎯 Re-center method received from NavigationMapWidget');
            },
          ),

          // Top navigation instruction card - clean and prominent
          Positioned(
            top: MediaQuery.of(context).padding.top + 8,
            left: 16,
            right: 16,
            child: NavigationInstructionCard(
              instruction: currentInstruction,
              isPaused: isPaused,
              isOffRoute: isOffRoute,
              isRerouting: isRerouting,
              speedKmh: speedKmh,
              timeToNextStop: timeToNextStop,
              distanceToNextStop: distanceToNextStop,
            ),
          ),

          // Trip status overlay (when paused or rerouting)
          if (isPaused || isRerouting)
            Positioned(
              top: MediaQuery.of(context).padding.top + 120,
              left: 16,
              right: 16,
              child: NavigationStatusOverlay(
                isPaused: isPaused,
                isOffRoute: false, // Don't show off-route overlay
                isRerouting: isRerouting,
              ),
            ),

          // Compact bottom control panel
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: CompactNavigationPanel(
              rideDetail: rideDetail,
              currentStopIndex: currentStopIndex,
              studentsAtCurrentStop: studentsAtCurrentStop,
              isNavigationActive: isNavigationActive,
              isStartingTrip: isStartingTrip,
              hasArrivedAtCurrentStop: hasArrivedAtCurrentStop,
              speedKmh: speedKmh,
              estimatedArrivalTime: estimatedArrivalTime,
            ),
          ),

          // Floating action buttons for navigation controls
          if (isNavigationActive)
            Positioned(
              bottom: 140,
              right: 16,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_showRecenterButton)
                    FloatingActionButton(
                      onPressed: () {
                        logD('🎯 Re-center FAB pressed from navigation page!');
                        _recenterOnVehicle();
                      },
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.my_location),
                      tooltip: 'Re-center on vehicle',
                      heroTag: "recenter",
                    ),
                  if (_showRecenterButton) const SizedBox(height: 8),
                  // Close/Exit button
                  FloatingActionButton(
                    onPressed: () => NavigationDialogs.showExitConfirmationDialog(context),
                    backgroundColor: Colors.grey[700],
                    heroTag: "exit",
                    child: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Re-route button (only show when off-route)
                  if (isOffRoute && !isRerouting)
                    FloatingActionButton(
                      onPressed: () => _triggerManualReroute(),
                      backgroundColor: Colors.red,
                      heroTag: "reroute",
                      child: const Icon(
                        Icons.alt_route,
                        color: Colors.white,
                      ),
                    ),
                  if (isOffRoute && !isRerouting) const SizedBox(height: 8),

                  // Pause/Resume button
                  FloatingActionButton(
                    onPressed: isPaused
                        ? () => context
                            .read<DriverNavigationBloc>()
                            .add(const DriverNavigationEvent.resumeTrip())
                        : () => context
                            .read<DriverNavigationBloc>()
                            .add(const DriverNavigationEvent.pauseTrip()),
                    backgroundColor: isPaused ? Colors.green : Colors.orange,
                    heroTag: "pauseResume",
                    child: Icon(
                      isPaused ? Icons.play_arrow : Icons.pause,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

          // End trip confirmation dialog
          if (showEndTripConfirmation)
            const Positioned.fill(
              child: EndTripConfirmationDialog(),
            ),
        ],
      ),
    );
  }


  Widget _buildErrorStateView(String message) {
    // Check if this is a location-related error
    final isLocationError = message.toLowerCase().contains('location') ||
        message.toLowerCase().contains('permission');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Navigation Error'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isLocationError ? Icons.location_disabled : Icons.error_outline,
                size: 80,
                color: Colors.red,
              ),
              const SizedBox(height: 24),
              Text(
                isLocationError
                    ? 'Location Access Required'
                    : 'Navigation Error',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLocationError) ...[
                    OutlinedButton.icon(
                      onPressed: () => _openAppSettings(),
                      icon: const Icon(Icons.settings),
                      label: const Text('Open Settings'),
                    ),
                    const SizedBox(width: 16),
                  ],
                  ElevatedButton.icon(
                    onPressed: () => _retryNavigation(),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openAppSettings() async {
    // Open app settings for location permissions
    try {
      await Geolocator.openAppSettings();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Please enable location permissions in your device settings'),
          ),
        );
      }
    }
  }


  void _retryNavigation() {
    if (!mounted) return;

    // Clear any error state and reinitialize
    ScaffoldMessenger.of(context).hideCurrentMaterialBanner();

    final currentBloc = context.read<DriverNavigationBloc>();
    // Get the trip ID from the current widget
    final tripId = widget.tripId;

    // Reinitialize navigation
    currentBloc.add(DriverNavigationEvent.initializeNavigation(tripId));
  }

  // Safe parsing helper method for the navigation screen
  // double _parseDouble(String value) {
  //   try {
  //     return double.parse(value);
  //   } catch (e) {
  //     logE('Error parsing double value: $value, error: $e');
  //     return 0.0; // Default to 0.0 on error
  //   }
  // }

  void _updateMapData({ required RideDetail rideDetail, required Location? currentLocation, required List<gmaps.LatLng> polylinePoints, required int currentStopIndex,  bool isNavigationActive = false }) {
    logD(
        '📍 Updating map data with location: ${currentLocation?.latitude}, ${currentLocation?.longitude}');

    // Performance optimization: Throttle marker updates
    final now = DateTime.now();
    final shouldUpdateMarkers =
        now.difference(_lastMarkerUpdate) > _markerUpdateThreshold;

    if (shouldUpdateMarkers || _markersNeedUpdate) {
      _updateMarkersOptimized(rideDetail, currentStopIndex, currentLocation);
      _lastMarkerUpdate = now;
      _markersNeedUpdate = false;
    }

    _updatePolylines(polylinePoints);

    // Only update camera if not in active navigation to avoid interrupting Google Navigation
    if (currentLocation != null && !isNavigationActive) {
      _updateCameraPosition(currentLocation);
    }
  }

  void _updateMarkersOptimized(RideDetail rideDetail, int currentStopIndex, Location? currentLocation) async {
    // Performance optimization: Only update markers if there are actual changes
    final newStopMarkers = <gmaps.Marker>{};

    // Add stop markers (these rarely change, so cache them)
    for (int i = 0; i < rideDetail.stops.length; i++) {
      final stop = rideDetail.stops[i];
      final isCurrentStop = i == currentStopIndex;
      final isCompleted = i < currentStopIndex;

      final stopMarkerId = 'stop_$i';
      final existingMarker =
          _markers.where((m) => m.markerId.value == stopMarkerId).firstOrNull;

      // Check if marker needs update and recreate if needed
      bool needsUpdate = existingMarker == null;
      if (existingMarker != null) {
        needsUpdate = _needsStopMarkerUpdate(existingMarker, isCurrentStop, isCompleted);
      }
      
      if (needsUpdate) {
        // Update marker state tracking
        final currentState = '${isCurrentStop ? 'current' : ''}${isCompleted ? 'completed' : 'pending'}';
        _markerStates[stopMarkerId] = currentState;
        
        logD('🏁 Creating updated marker for stop $i: current=$isCurrentStop, completed=$isCompleted');
        
        newStopMarkers.add(
          gmaps.Marker(
            markerId: gmaps.MarkerId(stopMarkerId),
            position: gmaps.LatLng(
              stop.latitude,
              stop.longitude,
            ),
            icon: isCurrentStop
                ? await createStopMarkerBitmap('${i + 1}', Colors.blue,
                    size: 40)
                : isCompleted
                    ? await createStopMarkerBitmap('${i + 1}', Colors.green,
                        size: 40)
                    : await createStopMarkerBitmap('${i + 1}', Colors.red,
                        size: 40),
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

    // Update markers collection
    _markers.removeWhere((marker) => marker.markerId.value.startsWith('stop_'));
    _markers.addAll(newStopMarkers);

    // Add vehicle marker if current location is available
    if (currentLocation != null) {
      logD(
          '🚗 Adding vehicle marker at: ${currentLocation.latitude}, ${currentLocation.longitude}');
      _addVehicleMarkerOptimized(currentLocation);
    }
  }

  Future<gmaps.BitmapDescriptor> createStopMarkerBitmap(  String text, Color color, {int size = 80}) async {
    final ui.PictureRecorder recorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(recorder);
    
    final double radius = size / 2;
    final double shadowOffset = 3.0; // Reduced for smaller markers
    final double borderWidth = 3.0; // Reduced for smaller markers

    // Draw shadow
    final Paint shadowPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawCircle(
      Offset(radius + shadowOffset, radius + shadowOffset), 
      radius, 
      shadowPaint
    );

    // Draw white border
    final Paint borderPaint = Paint()..color = Colors.white;
    canvas.drawCircle(Offset(radius, radius), radius, borderPaint);

    // Draw main circle (smaller to show border)
    final Paint circlePaint = Paint()..color = color;
    canvas.drawCircle(
      Offset(radius, radius), 
      radius - borderWidth, 
      circlePaint
    );

    // Draw number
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

  bool _needsStopMarkerUpdate(  gmaps.Marker existingMarker, bool isCurrentStop, bool isCompleted) {
    final markerId = existingMarker.markerId.value;
    final currentState = '${isCurrentStop ? 'current' : ''}${isCompleted ? 'completed' : 'pending'}';
    final previousState = _markerStates[markerId];
    
    // Update needed if state changed
    final needsUpdate = previousState != currentState;
    
    if (needsUpdate) {
      logD('🏁 Stop marker $markerId state changed: $previousState → $currentState');
      _markerStates[markerId] = currentState;
    }
    
    return needsUpdate;
  }

  void _addVehicleMarkerOptimized(Location currentLocation) {
    // Get current navigation instruction from BLoC state
    NavigationInstruction? currentInstruction;
    double? speedKmh;
    final currentState = context.read<DriverNavigationBloc>().state;
    if (currentState is Loaded) {
      currentInstruction = currentState.currentInstruction;
      speedKmh = currentState.speedKmh;
    }

    // Get instruction-based heading (includes GPS heading fallback)
    double heading =
        _getInstructionBasedHeading(currentLocation, currentInstruction);

    // Fix for opposite direction issue: GPS heading needs 180° adjustment
    final correctedHeading = (heading + 180) % 360;
    
    final newPosition = gmaps.LatLng(currentLocation.latitude, currentLocation.longitude);
    
    // Use smooth animation for vehicle movement
    _animateVehicleMovement(newPosition, correctedHeading, speedKmh ?? 0.0);

    // Store current location for next bearing calculation
    _lastLocation = currentLocation;

    logD(
        '✅ Vehicle marker updated with instruction-based heading: $heading°. Total markers: ${_markers.length}');
  }

  /// Animate vehicle movement with smooth position interpolation and heading transitions
  void _animateVehicleMovement(gmaps.LatLng newPosition, double newHeading, double speed) {
    // Skip animation for first position or if position hasn't changed significantly
    if (_previousVehiclePosition == null || 
        (_calculateDistance(_previousVehiclePosition!, newPosition) < 5.0)) {
      _previousVehiclePosition = newPosition;
      _previousVehicleHeading = newHeading;
      _createAndAddVehicleMarkerOptimized(
        Location(latitude: newPosition.latitude, longitude: newPosition.longitude),
        newHeading,
        speed: speed,
      );
      return;
    }

    // Stop any existing animations
    _vehicleAnimationController.stop();
    _headingAnimationController.stop();
    _vehicleUpdateTimer?.cancel();

    // Set up position interpolation
    _positionAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _vehicleAnimationController,
      curve: Curves.easeInOut,
    ));

    // Set up heading interpolation with shortest path
    double headingDiff = newHeading - _previousVehicleHeading;
    if (headingDiff > 180) headingDiff -= 360;
    if (headingDiff < -180) headingDiff += 360;
    
    _headingAnimation = Tween<double>(
      begin: _previousVehicleHeading,
      end: _previousVehicleHeading + headingDiff,
    ).animate(CurvedAnimation(
      parent: _headingAnimationController,
      curve: Curves.easeInOut,
    ));

    // Animation listener for smooth updates
    void animationListener() {
      if (_positionAnimation != null && _headingAnimation != null) {
        final t = _positionAnimation!.value;
        
        // Interpolate position
        final lat = _previousVehiclePosition!.latitude + 
            (newPosition.latitude - _previousVehiclePosition!.latitude) * t;
        final lng = _previousVehiclePosition!.longitude + 
            (newPosition.longitude - _previousVehiclePosition!.longitude) * t;
        
        // Get interpolated heading
        final heading = _headingAnimation!.value % 360;
        
        // Update marker with interpolated values
        _createAndAddVehicleMarkerOptimized(
          Location(latitude: lat, longitude: lng),
          heading,
          speed: speed,
        );
      }
    }

    // Start animations
    _vehicleAnimationController.addListener(animationListener);
    _headingAnimationController.addListener(animationListener);
    
    _vehicleAnimationController.forward(from: 0.0);
    _headingAnimationController.forward(from: 0.0);

    // Clean up when animation completes
    _vehicleAnimationController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        _vehicleAnimationController.removeListener(animationListener);
        _headingAnimationController.removeListener(animationListener);
        _previousVehiclePosition = newPosition;
        _previousVehicleHeading = newHeading;
      }
    });
  }

  /// Calculate distance between two LatLng points in meters
  double _calculateDistance(gmaps.LatLng point1, gmaps.LatLng point2) {
    const double earthRadius = 6371000; // Earth radius in meters
    final dLat = (point2.latitude - point1.latitude) * (pi / 180);
    final dLng = (point2.longitude - point1.longitude) * (pi / 180);
    
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(point1.latitude * (pi / 180)) * cos(point2.latitude * (pi / 180)) *
        sin(dLng / 2) * sin(dLng / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    
    return earthRadius * c;
  }

  /// Get dynamic marker color based on vehicle movement state and speed
  Color _getMarkerColor(bool isMoving, double speed) {
    if (!isMoving || speed < 1.0) {
      // Stationary - Blue
      return const Color(0xFF2196F3); // Material Blue
    } else if (speed < 10.0) {
      // Slow movement - Green  
      return const Color(0xFF4CAF50); // Material Green
    } else if (speed < 25.0) {
      // Moderate speed - Orange
      return const Color(0xFFFF9800); // Material Orange
    } else {
      // High speed - Red
      return const Color(0xFFF44336); // Material Red
    }
  }

  double? _calculateBearingFromMovement(Location currentLocation) {
    if (_lastLocation == null) {
      logD('🧭 No previous location for bearing calculation');
      return null;
    }

    // Calculate bearing between two points
    final lat1 =
        _lastLocation!.latitude * (3.14159 / 180); // Convert to radians
    final lat2 = currentLocation.latitude * (3.14159 / 180);
    final deltaLon = (currentLocation.longitude - _lastLocation!.longitude) *
        (3.14159 / 180);

    final y = math.sin(deltaLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(deltaLon);

    double bearing =
        math.atan2(y, x) * (180 / 3.14159); // Convert back to degrees

    // Normalize to 0-360 degrees
    bearing = (bearing + 360) % 360;

    logD('🧭 Calculated bearing from movement: $bearing degrees');
    return bearing;
  }

  void _createAndAddVehicleMarkerOptimized(Location currentLocation, double heading, {double speed = 0.0}) async {
    // Use provided speed parameter or parse from location
    final actualSpeed = speed > 0 ? speed : (double.tryParse(currentLocation.speed ?? '0') ?? 0.0);
    final isMoving = actualSpeed > 1.0; // 1 m/s = ~3.6 km/h threshold

    // Get current navigation instruction for info display
    NavigationInstruction? currentInstruction;
    final currentState = context.read<DriverNavigationBloc>().state;
    if (currentState is Loaded) {
      currentInstruction = currentState.currentInstruction;
    }

    logD(
        '🚗 Creating enhanced navigation marker - Speed: ${actualSpeed.toStringAsFixed(1)} m/s, Moving: $isMoving, Instruction: ${currentInstruction?.instruction ?? 'None'}');

    // Performance optimization: Create cache key and check if marker already exists
    final markerKey = _createMarkerCacheKey(heading, isMoving, actualSpeed);
    gmaps.BitmapDescriptor? markerIcon = _markerIconCache[markerKey];

    if (markerIcon == null) {
      // Create and cache new marker icon with zoom-based sizing
      markerIcon = await _createVehicleMarkerBitmap(
        heading: heading,
        isMoving: isMoving,
        speed: actualSpeed,
      );
      _markerIconCache[markerKey] = markerIcon;

      // Performance optimization: Limit cache size (reduced for simpler 2D markers)
      if (_markerIconCache.length > 12) {
        final oldestKey = _markerIconCache.keys.first;
        _markerIconCache.remove(oldestKey);
      }
    }

    // Remove old vehicle marker if exists
    _markers.removeWhere((marker) => marker.markerId.value == 'vehicle');

    // Add new vehicle marker with correct rotation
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
          snippet: currentInstruction != null
              ? 'Next: ${currentInstruction.instruction}\nHeading: ${heading.toStringAsFixed(0)}° • Speed: ${speed.toStringAsFixed(1)} m/s'
              : 'Heading: ${heading.toStringAsFixed(0)}° • Speed: ${speed.toStringAsFixed(1)} m/s • ${isMoving ? 'Moving' : 'Stationary'}',
        ),
        anchor: const Offset(0.5, 0.5), // Center the marker
      ),
    );

    // Performance optimization: Only call setState if mounted and needed
    if (mounted) {
      setState(() {});
    }
  }

  String _createMarkerCacheKey(double heading, bool isMoving, double speed) {
    // Round heading to reduce cache variations (30-degree increments for simpler 2D design)
    final roundedHeading = (heading / 30).round() * 30;
    final speedCategory = speed < 1
        ? 'stationary'
        : speed < 10
            ? 'slow'
            : 'fast';
    // Include zoom level in cache key and add version for new smaller sizes
    final zoomCategory = _getZoomCategory(_currentZoomLevel);
    return 'nav_v2_${roundedHeading}_${speedCategory}_$zoomCategory';
  }

  /// Calculate marker size based on zoom level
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

  /// Get zoom category for caching (reduces cache variations)
  String _getZoomCategory(double zoomLevel) {
    if (zoomLevel < 12) return 'far';
    if (zoomLevel < 16) return 'medium';
    if (zoomLevel < 19) return 'close';
    return 'very_close';
  }

  /// Update markers when zoom level changes significantly
  void _updateMarkersForZoomChange() {
    // Clear marker cache to force recreation with new size
    _markerIconCache.clear();
    _markersNeedUpdate = true;

    // Re-add vehicle marker with current location if available
    if (_lastLocation != null) {
      _addVehicleMarkerOptimized(_lastLocation!);
    }
  }

  /// Calculate bearing based on navigation instruction maneuver
  double? _calculateBearingFromInstruction( NavigationInstruction? instruction, double? gpsHeading) {
    if (instruction == null) return null;

    // Map navigation maneuvers to bearing adjustments
    final maneuver = instruction.maneuver;
    final direction = instruction.direction.toLowerCase();
    final instructionText = instruction.instruction.toLowerCase();

    logD(
        '🧭 Processing navigation instruction: ${instruction.instruction}, maneuver: $maneuver, direction: $direction');

    // Use GPS heading as base, then adjust for instruction
    double baseHeading = gpsHeading ?? 0.0;

    // Calculate instruction bearing based on maneuver type
    switch (maneuver) {
      case NavigationManeuver.turnLeft:
        // Turn left: subtract 90 degrees from current heading
        return (baseHeading - 90 + 360) % 360;

      case NavigationManeuver.turnRight:
        // Turn right: add 90 degrees to current heading
        return (baseHeading + 90) % 360;

      case NavigationManeuver.uTurn:
        // U-turn: reverse direction (add 180 degrees)
        return (baseHeading + 180) % 360;

      case NavigationManeuver.keepLeft:
        // Slight left: subtract 30 degrees
        return (baseHeading - 30 + 360) % 360;

      case NavigationManeuver.keepRight:
        // Slight right: add 30 degrees
        return (baseHeading + 30) % 360;

      case NavigationManeuver.roundabout:
        // Roundabout: parse instruction text for specific direction
        if (instructionText.contains('first') ||
            instructionText.contains('1st')) {
          return (baseHeading + 90) % 360; // Right turn
        } else if (instructionText.contains('second') ||
            instructionText.contains('2nd')) {
          return baseHeading; // Straight
        } else if (instructionText.contains('third') ||
            instructionText.contains('3rd')) {
          return (baseHeading - 90 + 360) % 360; // Left turn
        }
        return baseHeading; // Default: maintain course

      case NavigationManeuver.merge:
      case NavigationManeuver.fork:
        // Parse direction from instruction text for merge/fork
        if (direction.contains('left') || instructionText.contains('left')) {
          return (baseHeading - 45 + 360) % 360;
        } else if (direction.contains('right') ||
            instructionText.contains('right')) {
          return (baseHeading + 45) % 360;
        }
        return baseHeading;

      case NavigationManeuver.goStraight:
      case NavigationManeuver.continue_:
      case NavigationManeuver.arrive:
      default:
        // Continue straight: use GPS heading
        return baseHeading;
    }
  }

  /// Get bearing from navigation instruction with intelligent fallback
  double _getInstructionBasedHeading( Location currentLocation, NavigationInstruction? currentInstruction) {
    // Parse GPS heading
    double gpsHeading = 0.0;
    try {
      gpsHeading = double.tryParse(currentLocation.heading) ?? 0.0;
    } catch (e) {
      logE('Error parsing GPS heading: $e');
    }

    // Validate GPS heading
    if (gpsHeading < 0 ||
        gpsHeading >= 360 ||
        gpsHeading.isNaN ||
        gpsHeading.isInfinite) {
      // Calculate bearing from movement if GPS heading is invalid
      final calculatedBearing = _calculateBearingFromMovement(currentLocation);
      if (calculatedBearing != null) {
        gpsHeading = calculatedBearing;
        logD('🧭 Using calculated movement bearing: $gpsHeading degrees');
      } else {
        gpsHeading = 0.0;
        logD('🧭 Using default heading: 0 degrees (North)');
      }
    }

    // Get instruction-based bearing if available
    final instructionBearing =
        _calculateBearingFromInstruction(currentInstruction, gpsHeading);

    if (instructionBearing != null) {
      logD(
          '🧭 Using instruction-based bearing: $instructionBearing degrees (GPS: $gpsHeading degrees)');
      return instructionBearing;
    } else {
      logD(
          '🧭 Using GPS heading: $gpsHeading degrees (no instruction adjustment)');
      return gpsHeading;
    }
  }


  void _updatePolylines(List<gmaps.LatLng> polylinePoints) {
    _polylines.clear();

    if (polylinePoints.isNotEmpty) {
      final currentState = context.read<DriverNavigationBloc>().state;
      if (currentState is Loaded) {
        _drawProgressiveRoute(polylinePoints, currentState);
      } else {
        // Fallback to original implementation with advanced polyline features
        _polylines.add(
          gmaps.Polyline(
            polylineId: const gmaps.PolylineId('route'),
            points: polylinePoints,
            color: Theme.of(context).primaryColor,
            width: 8,
            patterns: [],
            startCap: gmaps.Cap.roundCap,
            endCap: gmaps.Cap.roundCap,
            jointType: gmaps.JointType.round,
            geodesic: true,
          ),
        );
      }
    }
  }

  void _drawProgressiveRoute( List<gmaps.LatLng> polylinePoints, Loaded currentState) {
    final stops = currentState.rideDetail.stops;
    final currentStopIndex = currentState.currentStopIndex;

    if (stops.isEmpty) return;

    // Get the current location or use first polyline point as fallback
    gmaps.LatLng? currentLocation;
    if (currentState.currentLocation != null) {
      currentLocation = gmaps.LatLng(
        currentState.currentLocation!.latitude,
        currentState.currentLocation!.longitude,
      );
    } else if (polylinePoints.isNotEmpty) {
      currentLocation = polylinePoints.first;
    }

    if (currentLocation == null) return;

    // Note: Next stop location will be used for future enhancements
    // final nextStopLocation = gmaps.LatLng(
    //   stops[currentStopIndex].latitude,
    //   stops[currentStopIndex].longitude,
    // );

    // Split polyline into segments based on stops
    final routeSegments =
        _splitPolylineByStops(polylinePoints, stops, currentStopIndex);

    // Draw completed segments with reduced opacity
    for (int i = 0; i < routeSegments.length; i++) {
      final segment = routeSegments[i];
      if (segment.isEmpty) continue;

      Color polylineColor;
      double opacity;
      int width;
      List<gmaps.PatternItem> patterns = [];

      if (i < currentStopIndex) {
        // Completed segments - low opacity, thinner, dashed
        polylineColor = Colors.grey;
        opacity = 0.4;
        width = 4;
        patterns = [
          gmaps.PatternItem.dash(10),
          gmaps.PatternItem.gap(5),
        ];
      } else if (i == currentStopIndex) {
        // Current segment - full opacity, thick, solid
        polylineColor = Theme.of(context).primaryColor;
        opacity = 1.0;
        width = 8;
        patterns = [];
      } else {
        // Future segments - medium opacity, medium thickness, dotted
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
          color: polylineColor.withValues(alpha: opacity),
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

  List<List<gmaps.LatLng>> _splitPolylineByStops( List<gmaps.LatLng> polylinePoints, List<Stop> stops, int currentStopIndex,  ) {
    if (polylinePoints.isEmpty || stops.isEmpty) {
      return [polylinePoints];
    }

    final segments = <List<gmaps.LatLng>>[];
    var currentSegment = <gmaps.LatLng>[];
    var currentPolylineIndex = 0;

    for (int stopIndex = 0; stopIndex < stops.length; stopIndex++) {
      final stop = stops[stopIndex];
      final stopLocation = gmaps.LatLng(stop.latitude, stop.longitude);

      // Find the closest polyline point to this stop
      int closestPointIndex = _findClosestPolylinePoint(
        polylinePoints,
        stopLocation,
        currentPolylineIndex,
      );

      // Add points from current position to this stop
      for (int i = currentPolylineIndex;
          i <= closestPointIndex && i < polylinePoints.length;
          i++) {
        currentSegment.add(polylinePoints[i]);
      }

      // Add the stop location to ensure accuracy
      if (currentSegment.isNotEmpty && currentSegment.last != stopLocation) {
        currentSegment.add(stopLocation);
      }

      // Complete this segment
      if (currentSegment.isNotEmpty) {
        segments.add(List.from(currentSegment));

        // Start next segment from current stop
        currentSegment = [stopLocation];
      }

      // Update the starting point for next segment
      currentPolylineIndex = closestPointIndex;
    }

    // Add any remaining polyline points to the last segment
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

      // If we're moving away from the target, we've likely found the closest point
      if (i > startIndex && distance > minDistance * 2) {
        break;
      }
    }

    return closestIndex;
  }

  double _calculateDistanceBetweenPoints(  gmaps.LatLng point1, gmaps.LatLng point2) {
    const double earthRadius = 6371000; // Earth radius in meters

    final lat1Rad = point1.latitude * (pi / 180);
    final lat2Rad = point2.latitude * (pi / 180);
    final deltaLatRad = (point2.latitude - point1.latitude) * (pi / 180);
    final deltaLngRad = (point2.longitude - point1.longitude) * (pi / 180);

    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) *
            math.cos(lat2Rad) *
            math.sin(deltaLngRad / 2) *
            math.sin(deltaLngRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  void _updateCameraPosition(Location location) {
    // Get speed to determine bearing and zoom
    final speed = double.tryParse(location.speed ?? '0') ?? 0;
    final isMoving = speed > 1; // 1 m/s = ~3.6 km/h

    _mapController?.animateCamera(
      gmaps.CameraUpdate.newCameraPosition(
        gmaps.CameraPosition(
          target: gmaps.LatLng(location.latitude, location.longitude),
          zoom: cameraZoomLevel,
          // Higher zoom when moving
          //bearing: isMoving ? (speed * 10).clamp(0, 360) : 0,
          bearing: double.tryParse(location.heading) ??
              (isMoving ? (speed * 10).clamp(0, 360) : 0),
          // Dynamic bearing based on movement
          tilt: tilt, // More tilt when moving for better navigation view
        ),
      ),
    );
  }


  void _showStudentBottomSheet(List<RideStudent> students) {
    if (!mounted || _isStudentBottomSheetShowing) return;

    final navigationBloc = context.read<DriverNavigationBloc>();
    final currentState = navigationBloc.state;

    if (currentState is! Loaded) return;

    final currentStop =
        currentState.rideDetail.stops[currentState.currentStopIndex];

    // Determine if this is primarily a pickup or dropoff stop
    final pickupStudents =
        students.where((s) => s.pickupStop?.id == currentStop.id).length;
    final dropoffStudents =
        students.where((s) => s.dropOffStop?.id == currentStop.id).length;
    final isPickupStop = pickupStudents >= dropoffStudents;

    _isStudentBottomSheetShowing = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (bottomSheetContext) => StudentListBottomSheet(
        students: students,
        currentStop: currentStop,
        isPickupStop: isPickupStop,
        onStudentChecked: (studentId, isPresent) {
          navigationBloc.add(
            DriverNavigationEvent.updateStudentStatus(
                studentId: studentId,
                status: isPresent ? 'picked_up' : 'absent',
                stopId: currentStop.id),
          );
        },
        onStopCompleted: () {
          navigationBloc.add(
            DriverNavigationEvent.markStopAsCompleted(currentStop.id),
          );
          navigationBloc.add(
            const DriverNavigationEvent.proceedToNextStop(),
          );
        },
        onClose: () {
          _isStudentBottomSheetShowing = false;
          context.router.maybePopTop();
          navigationBloc.add(
            const DriverNavigationEvent.updateNavigationState(
              showStudentDetails: false,
            ),
          );
        },
      ),
    ).then((_) {
      // Ensure flag is cleared even if bottom sheet is dismissed by other means
      _isStudentBottomSheetShowing = false;
    });
  }

  void _showArrivalDialog(Stop stop) {
    if (!mounted || _isArrivalDialogShowing) return;

    final navigationBloc = context.read<DriverNavigationBloc>();
    final currentState = navigationBloc.state;

    _isArrivalDialogShowing = true;
    if (currentState is Loaded) {
      _lastArrivalStopIndex = currentState.currentStopIndex;
    }

    NavigationDialogs.showArrivalDialog(context, stop).then((_) {
      _isArrivalDialogShowing = false;
    });
  }

  // Widget _buildStatusOverlay({
  //   required bool isPaused,
  //   required bool isOffRoute,
  //   required bool isRerouting,
  // }) {
  //   String message;
  //   Color backgroundColor;
  //   IconData icon;
  //
  //   if (isPaused) {
  //     message = 'Trip is paused';
  //     backgroundColor = Colors.orange;
  //     icon = Icons.pause_circle;
  //   } else if (isRerouting) {
  //     message = 'Calculating new route...';
  //     backgroundColor = Colors.blue;
  //     icon = Icons.route;
  //     // Remove off-route overlay since it's handled by floating button
  //   } else {
  //     return const SizedBox.shrink();
  //   }
  //
  //   return Card(
  //     color: backgroundColor,
  //     child: Padding(
  //       padding: const EdgeInsets.all(12),
  //       child: Row(
  //         children: [
  //           Icon(icon, color: Colors.white),
  //           const SizedBox(width: 8),
  //           Expanded(
  //             child: Text(
  //               message,
  //               style: const TextStyle(
  //                 color: Colors.white,
  //                 fontWeight: FontWeight.bold,
  //               ),
  //             ),
  //           ),
  //           if (isPaused)
  //             TextButton(
  //               onPressed: () => context
  //                   .read<DriverNavigationBloc>()
  //                   .add(const DriverNavigationEvent.resumeTrip()),
  //               child: const Text(
  //                 'Resume',
  //                 style: TextStyle(color: Colors.white),
  //               ),
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildEndTripConfirmationDialog() {
  //   return Container(
  //     color: Colors.black54,
  //     child: Center(
  //       child: Card(
  //         margin: const EdgeInsets.all(24),
  //         child: Padding(
  //           padding: const EdgeInsets.all(24),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             children: [
  //               const Icon(
  //                 Icons.warning_amber,
  //                 size: 48,
  //                 color: Colors.orange,
  //               ),
  //               const SizedBox(height: 16),
  //               const Text(
  //                 'End Trip?',
  //                 style: TextStyle(
  //                   fontSize: 24,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //               const SizedBox(height: 8),
  //               const Text(
  //                 'Are you sure you want to end this trip? This action cannot be undone.',
  //                 textAlign: TextAlign.center,
  //               ),
  //               const SizedBox(height: 24),
  //               Row(
  //                 children: [
  //                   Expanded(
  //                     child: TextButton(
  //                       onPressed: () => context
  //                           .read<DriverNavigationBloc>()
  //                           .add(DriverNavigationEvent.updateNavigationState(
  //                               showStudentDetails: false)),
  //                       child: const Text('Cancel'),
  //                     ),
  //                   ),
  //                   const SizedBox(width: 16),
  //                   Expanded(
  //                     child: ElevatedButton(
  //                       onPressed: () => context
  //                           .read<DriverNavigationBloc>()
  //                           .add(const DriverNavigationEvent.endTrip(true)),
  //                       style: ElevatedButton.styleFrom(
  //                         backgroundColor: Colors.red,
  //                       ),
  //                       child: const Text('End Trip'),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             ],
  //           ),
  //         ),
  //       ),
  //     ),
  //   );
  // }

  void _triggerManualReroute() {
    if (!mounted) return;

    final currentState = context.read<DriverNavigationBloc>().state;
    if (currentState is Loaded && currentState.currentLocation != null) {
      // Use the final destination (last stop) for rerouting through all remaining stops
      final finalStop = currentState.rideDetail.stops.last;
      final destination = Location(
        latitude: finalStop.latitude,
        longitude: finalStop.longitude,
      );

      context.read<DriverNavigationBloc>().add(
            DriverNavigationEvent.reroute(
              currentLocation: currentState.currentLocation!,
              destination: destination,
            ),
          );

      // Show brief confirmation
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Calculating new route...'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _enableMyLocation() async {
    try {
      // Request location permissions if needed
      // Map style can be set via GoogleMap.style property
    } catch (e) {
      logE('Error enabling location: $e');
    }
  }

  void _focusOnCurrentLocation(Location location) {
    Future.delayed(const Duration(milliseconds: 500), () {
      _mapController?.animateCamera(
        gmaps.CameraUpdate.newCameraPosition(
          gmaps.CameraPosition(
            target: gmaps.LatLng(location.latitude, location.longitude),
            zoom: cameraZoomLevel,
            bearing: double.tryParse(location.heading) ?? 0,
            tilt: tilt,
          ),
        ),
      );
    });
  }

  // Widget _buildNavigationInstructionCard({
  //   NavigationInstruction? instruction,
  //   required bool isPaused,
  //   required bool isOffRoute,
  //   required bool isRerouting,
  //   double? speedKmh,
  //   Duration? timeToNextStop,
  //   double? distanceToNextStop,
  // }) {
  //   if (instruction == null && !isPaused && !isOffRoute && !isRerouting) {
  //     return _buildDefaultInstructionCard(
  //         timeToNextStop, distanceToNextStop, speedKmh);
  //   }
  //
  //   String instructionText;
  //   IconData instructionIcon;
  //   Color cardColor;
  //
  //   if (isPaused) {
  //     instructionText = 'Navigation Paused';
  //     instructionIcon = Icons.pause_circle;
  //     cardColor = Colors.orange;
  //   } else if (isRerouting) {
  //     instructionText = 'Calculating new route...';
  //     instructionIcon = Icons.route;
  //     cardColor = Colors.blue;
  //   } else if (isOffRoute) {
  //     instructionText = 'Off route - Follow GPS to get back on track';
  //     instructionIcon = Icons.warning;
  //     cardColor = Colors.red;
  //   } else {
  //     instructionText = instruction?.instruction ?? 'Continue straight';
  //     // Convert string maneuver to enum if needed
  //     NavigationManeuver? maneuverEnum;
  //     if (instruction?.maneuver != null) {
  //       switch (instruction!.maneuver.toString().toLowerCase()) {
  //         case 'turn-left':
  //         case 'turnleft':
  //           maneuverEnum = NavigationManeuver.turnLeft;
  //           break;
  //         case 'turn-right':
  //         case 'turnright':
  //           maneuverEnum = NavigationManeuver.turnRight;
  //           break;
  //         case 'uturn':
  //         case 'u-turn':
  //           maneuverEnum = NavigationManeuver.uTurn;
  //           break;
  //         case 'merge':
  //           maneuverEnum = NavigationManeuver.merge;
  //           break;
  //         case 'exit':
  //           maneuverEnum = NavigationManeuver.exit;
  //           break;
  //         case 'continue':
  //         case 'continue_':
  //           maneuverEnum = NavigationManeuver.continue_;
  //           break;
  //         case 'arrive':
  //           maneuverEnum = NavigationManeuver.arrive;
  //           break;
  //         default:
  //           maneuverEnum = NavigationManeuver.goStraight;
  //       }
  //     }
  //     instructionIcon = _getInstructionIcon(maneuverEnum);
  //     cardColor = Colors.blue;
  //   }
  //
  //   return Card(
  //     margin: EdgeInsets.zero,
  //     elevation: 8,
  //     child: Container(
  //       padding: const EdgeInsets.all(16),
  //       decoration: BoxDecoration(
  //         color: cardColor,
  //         borderRadius: BorderRadius.circular(12),
  //       ),
  //       child: Row(
  //         children: [
  //           Container(
  //             padding: const EdgeInsets.all(12),
  //             decoration: BoxDecoration(
  //               color: Colors.white.withValues(alpha: 0.2),
  //               borderRadius: BorderRadius.circular(8),
  //             ),
  //             child: Icon(
  //               instructionIcon,
  //               color: Colors.white,
  //               size: 32,
  //             ),
  //           ),
  //           const SizedBox(width: 16),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   instructionText,
  //                   style: const TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 18,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //                 if (instruction?.distanceInMeters != null)
  //                   Text(
  //                     'in ${_formatDistance(instruction!.distanceInMeters)}',
  //                     style: const TextStyle(
  //                       color: Colors.white70,
  //                       fontSize: 14,
  //                     ),
  //                   ),
  //               ],
  //             ),
  //           ),
  //           if (speedKmh != null)
  //             Column(
  //               children: [
  //                 Text(
  //                   '${speedKmh.round()}',
  //                   style: const TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 24,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //                 const Text(
  //                   'km/h',
  //                   style: TextStyle(
  //                     color: Colors.white70,
  //                     fontSize: 12,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildDefaultInstructionCard(
  //     Duration? timeToNextStop, double? distanceToNextStop, double? speedKmh) {
  //   return Card(
  //     margin: EdgeInsets.zero,
  //     elevation: 8,
  //     child: Container(
  //       padding: const EdgeInsets.all(16),
  //       decoration: BoxDecoration(
  //         color: Colors.green,
  //         borderRadius: BorderRadius.circular(12),
  //       ),
  //       child: Row(
  //         children: [
  //           Container(
  //             padding: const EdgeInsets.all(12),
  //             decoration: BoxDecoration(
  //               color: Colors.white.withValues(alpha: 0.2),
  //               borderRadius: BorderRadius.circular(8),
  //             ),
  //             child: const Icon(
  //               Icons.navigation,
  //               color: Colors.white,
  //               size: 32,
  //             ),
  //           ),
  //           const SizedBox(width: 16),
  //           Expanded(
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 const Text(
  //                   'Continue to destination',
  //                   style: TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 18,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //                 if (distanceToNextStop != null && timeToNextStop != null)
  //                   Text(
  //                     '${_formatDistance(distanceToNextStop)} • ${_formatDuration(timeToNextStop)}',
  //                     style: const TextStyle(
  //                       color: Colors.white70,
  //                       fontSize: 14,
  //                     ),
  //                   ),
  //               ],
  //             ),
  //           ),
  //           if (speedKmh != null)
  //             Column(
  //               children: [
  //                 Text(
  //                   '${speedKmh.round()}',
  //                   style: const TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 24,
  //                     fontWeight: FontWeight.bold,
  //                   ),
  //                 ),
  //                 const Text(
  //                   'km/h',
  //                   style: TextStyle(
  //                     color: Colors.white70,
  //                     fontSize: 12,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  // Widget _buildCompactNavigationPanel({
  //   required RideDetail rideDetail,
  //   required int currentStopIndex,
  //   required List<RideStudent> studentsAtCurrentStop,
  //   required bool isNavigationActive,
  //   required bool hasArrivedAtCurrentStop,
  //   required bool isStartingTrip,
  //   double? speedKmh,
  //   String? estimatedArrivalTime,
  // }) {
  //   final currentStop = rideDetail.stops[currentStopIndex];
  //
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: const BorderRadius.only(
  //         topLeft: Radius.circular(20),
  //         topRight: Radius.circular(20),
  //       ),
  //       boxShadow: [
  //         BoxShadow(
  //           color: Colors.black.withValues(alpha: 0.1),
  //           blurRadius: 10,
  //           offset: const Offset(0, -2),
  //         ),
  //       ],
  //     ),
  //     child: Column(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         // Handle bar
  //         Container(
  //           width: 40,
  //           height: 4,
  //           margin: const EdgeInsets.only(top: 8),
  //           decoration: BoxDecoration(
  //             color: Colors.grey[300],
  //             borderRadius: BorderRadius.circular(2),
  //           ),
  //         ),
  //
  //         Padding(
  //           padding: const EdgeInsets.all(16),
  //           child: Column(
  //             children: [
  //               // Current stop info
  //               Row(
  //                 children: [
  //                   Container(
  //                     padding: const EdgeInsets.all(8),
  //                     decoration: BoxDecoration(
  //                       color: hasArrivedAtCurrentStop
  //                           ? Colors.green
  //                           : Colors.blue,
  //                       borderRadius: BorderRadius.circular(8),
  //                     ),
  //                     child: Icon(
  //                       hasArrivedAtCurrentStop
  //                           ? Icons.location_on
  //                           : Icons.directions,
  //                       color: Colors.white,
  //                       size: 20,
  //                     ),
  //                   ),
  //                   const SizedBox(width: 12),
  //                   Expanded(
  //                     child: Column(
  //                       crossAxisAlignment: CrossAxisAlignment.start,
  //                       children: [
  //                         Text(
  //                           hasArrivedAtCurrentStop
  //                               ? 'Arrived at Stop'
  //                               : 'Next Stop',
  //                           style: TextStyle(
  //                             fontSize: 12,
  //                             color: Colors.grey[600],
  //                             fontWeight: FontWeight.w500,
  //                           ),
  //                         ),
  //                         Text(
  //                           currentStop.name.isNotEmpty
  //                               ? currentStop.name
  //                               : 'Stop ${currentStopIndex + 1}',
  //                           style: const TextStyle(
  //                             fontWeight: FontWeight.bold,
  //                             fontSize: 16,
  //                           ),
  //                         ),
  //                         Text(
  //                           '${studentsAtCurrentStop.length} students',
  //                           style: TextStyle(
  //                             fontSize: 12,
  //                             color: Colors.grey[600],
  //                           ),
  //                         ),
  //                       ],
  //                     ),
  //                   ),
  //                   Text(
  //                     '${currentStopIndex + 1} of ${rideDetail.stops.length}',
  //                     style: TextStyle(
  //                       fontSize: 14,
  //                       fontWeight: FontWeight.w600,
  //                       color: Colors.grey[700],
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //
  //               const SizedBox(height: 16),
  //
  //               // Action buttons with animation
  //               AnimatedSwitcher(
  //                 duration: const Duration(milliseconds: 250),
  //                 switchInCurve: Curves.easeInOut,
  //                 child: _buildCompactActionButtons(
  //                   isNavigationActive: isNavigationActive,
  //                   isStartingTrip: isStartingTrip,
  //                   hasArrivedAtCurrentStop: hasArrivedAtCurrentStop,
  //                   isLastStop: currentStopIndex >= rideDetail.stops.length - 1,
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Widget _buildCompactActionButtons({
  //   required bool isNavigationActive,
  //   required bool isStartingTrip,
  //   required bool hasArrivedAtCurrentStop,
  //   required bool isLastStop,
  // }) {
  //   if (!isNavigationActive) {
  //     return SizedBox(
  //       key: ValueKey('start_navigation_$isStartingTrip'),
  //       width: double.infinity,
  //       child: ElevatedButton.icon(
  //         onPressed: isStartingTrip
  //             ? null
  //             : () => context
  //                 .read<DriverNavigationBloc>()
  //                 .add(const DriverNavigationEvent.startTrip()),
  //         icon: isStartingTrip
  //             ? const SizedBox(
  //                 width: 20,
  //                 height: 20,
  //                 child: CircularProgressIndicator(
  //                   strokeWidth: 2,
  //                   valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
  //                 ),
  //               )
  //             : const Icon(Icons.navigation),
  //         label: Text(
  //             isStartingTrip ? 'Starting Navigation...' : 'Start Navigation'),
  //         style: ElevatedButton.styleFrom(
  //           padding: const EdgeInsets.symmetric(vertical: 12),
  //           backgroundColor: Colors.green,
  //           foregroundColor: Colors.white,
  //         ),
  //       ),
  //     );
  //   }
  //
  //   if (hasArrivedAtCurrentStop) {
  //     return Row(
  //       key: const ValueKey('arrived_buttons'),
  //       children: [
  //         Expanded(
  //           child: OutlinedButton.icon(
  //             onPressed: () => context
  //                 .read<DriverNavigationBloc>()
  //                 .add(const DriverNavigationEvent.showStudentDetails()),
  //             icon: const Icon(Icons.people, size: 18),
  //             label: const Text('Students'),
  //           ),
  //         ),
  //         const SizedBox(width: 8),
  //         Expanded(
  //           child: ElevatedButton.icon(
  //             onPressed: () => context
  //                 .read<DriverNavigationBloc>()
  //                 .add(DriverNavigationEvent.markStopAsCompleted(
  //                   // Get current stop ID from context
  //                   1, // Placeholder - should get actual stop ID
  //                 )),
  //             icon: const Icon(Icons.check, size: 18),
  //             label: Text(isLastStop ? 'End Trip' : 'Complete'),
  //             style: ElevatedButton.styleFrom(
  //               backgroundColor: isLastStop ? Colors.red : Colors.green,
  //               foregroundColor: Colors.white,
  //             ),
  //           ),
  //         ),
  //       ],
  //     );
  //   }
  //
  //   return Row(
  //     key: const ValueKey('navigation_buttons'),
  //     children: [
  //       Expanded(
  //         child: OutlinedButton.icon(
  //           onPressed: () => context
  //               .read<DriverNavigationBloc>()
  //               .add(const DriverNavigationEvent.showStudentDetails()),
  //           icon: const Icon(Icons.people, size: 18),
  //           label: const Text('Students'),
  //         ),
  //       ),
  //       const SizedBox(width: 8),
  //       Expanded(
  //         child: ElevatedButton.icon(
  //           onPressed: () => context
  //               .read<DriverNavigationBloc>()
  //               .add(const DriverNavigationEvent.endTrip(true)),
  //           icon: const Icon(Icons.stop, size: 18),
  //           label: const Text('End Trip'),
  //           style: ElevatedButton.styleFrom(
  //             backgroundColor: Colors.red,
  //             foregroundColor: Colors.white,
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // IconData _getInstructionIcon(NavigationManeuver? maneuver) {
  //   switch (maneuver) {
  //     case NavigationManeuver.turnLeft:
  //       return Icons.turn_left;
  //     case NavigationManeuver.turnRight:
  //       return Icons.turn_right;
  //     case NavigationManeuver.uTurn:
  //       return Icons.u_turn_left;
  //     case NavigationManeuver.merge:
  //       return Icons.merge;
  //     case NavigationManeuver.exit:
  //       return Icons.exit_to_app;
  //     case NavigationManeuver.continue_:
  //       return Icons.straight;
  //     case NavigationManeuver.arrive:
  //       return Icons.location_on;
  //     case NavigationManeuver.goStraight:
  //     default:
  //       return Icons.straight;
  //   }
  // }
  //
  // String _formatDistance(double distanceInMeters) {
  //   if (distanceInMeters < 1000) {
  //     return '${distanceInMeters.round()} m';
  //   } else {
  //     return '${(distanceInMeters / 1000).toStringAsFixed(1)} km';
  //   }
  // }
  //
  // String _formatDuration(Duration duration) {
  //   if (duration.inHours > 0) {
  //     return '${duration.inHours}h ${duration.inMinutes.remainder(60)}m';
  //   } else {
  //     return '${duration.inMinutes}m';
  //   }
  // }

  Future<gmaps.BitmapDescriptor> _createVehicleMarkerBitmap({ double heading = 0.0, bool isMoving = false, double speed = 0.0, double? customSize}) async {
    // Calculate size based on zoom level if not provided
    final markerSize = customSize ?? _calculateMarkerSize(_currentZoomLevel);

    logD(
        '🎨 Creating enhanced navigation marker with heading: $heading degrees, isMoving: $isMoving, speed: ${speed.toStringAsFixed(1)}, size: ${markerSize.toStringAsFixed(1)}px');

    final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
    final Canvas canvas = Canvas(pictureRecorder);
    final Size size = Size(markerSize, markerSize);

    // Get dynamic color based on movement state and speed
    Color markerColor = _getMarkerColor(isMoving, speed);
    
    // Draw subtle shadow for depth
    final Paint shadowPaint = Paint()
      ..color = Colors.black26
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawCircle(
        Offset(size.width / 2 + 2, size.height / 2 + 2), size.width / 2, shadowPaint);

    // Draw colored circle background with speed-based glow effect
    final Paint circlePaint = Paint()..color = markerColor;
    if (speed > 5.0) {
      // Add glow effect for moving vehicles
      final Paint glowPaint = Paint()
        ..color = markerColor.withOpacity(0.3)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8.0);
      canvas.drawCircle(
          Offset(size.width / 2, size.height / 2), size.width / 2 + 4, glowPaint);
    }
    
    canvas.drawCircle(
        Offset(size.width / 2, size.height / 2), size.width / 2, circlePaint);

    // Draw white navigation arrow with enhanced design
    final Paint arrowPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final Path path = Path();
    // Enhanced arrow design with better proportions
    path.moveTo(size.width * 0.5, size.height * 0.15); // Top point (sharper)
    path.lineTo(size.width * 0.25, size.height * 0.75); // Bottom left
    path.lineTo(size.width * 0.5, size.height * 0.65); // Bottom middle indent
    path.lineTo(size.width * 0.75, size.height * 0.75); // Bottom right
    path.close();

    canvas.drawPath(path, arrowPaint);
    
    // Add subtle arrow outline for better visibility
    final Paint outlinePaint = Paint()
      ..color = Colors.black26
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(path, outlinePaint);

    // Convert to image
    final img = await pictureRecorder
        .endRecording()
        .toImage(size.width.toInt(), size.height.toInt());
    final data = await img.toByteData(format: ui.ImageByteFormat.png);

    return gmaps.BitmapDescriptor.bytes(data!.buffer.asUint8List());
  }

  // /// Get dynamic marker color based on vehicle movement state
  // Color _getMarkerColor(bool isMoving, double speed) {
  //   if (!isMoving || speed < 1.0) {
  //     // Stationary - Blue
  //     return const Color(0xFF2196F3); // Material Blue
  //   } else if (speed < 10.0) {
  //     // Slow movement - Green
  //     return const Color(0xFF4CAF50); // Material Green
  //   } else {
  //     // Fast movement - Orange
  //     return const Color(0xFFFF9800); // Material Orange
  //   }
  // }

  @override
  void dispose() {
    // Dispose animation controllers
    _vehicleAnimationController.dispose();
    _headingAnimationController.dispose();
    _vehicleUpdateTimer?.cancel();
    
    // Performance cleanup: Clear marker cache to free memory
    _markerIconCache.clear();
    _markers.clear();
    _polylines.clear();
    _markerStates.clear();

    // Reset dialog flags
    _isArrivalDialogShowing = false;
    _isStudentBottomSheetShowing = false;
    _lastArrivalStopIndex = null;

    // Google Navigation View handles its own disposal
    super.dispose();
  }
}
