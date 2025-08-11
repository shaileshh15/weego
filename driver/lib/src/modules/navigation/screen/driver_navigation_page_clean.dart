import 'dart:async';
import 'dart:ui' as ui;
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart' hide NavigationMode;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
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
class DriverNavigationPage extends StatelessWidget {
  const DriverNavigationPage({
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

  final Set<gmaps.Marker> _markers = {};
  bool _isStudentBottomSheetShowing = false;
  bool _isArrivalDialogShowing = false;
  int? _lastArrivalStopIndex;

  final Map<String, gmaps.BitmapDescriptor> _markerIconCache = {};
  bool _markersNeedUpdate = false;
  DateTime _lastMarkerUpdate = DateTime.now();
  static const Duration _markerUpdateThreshold = Duration(milliseconds: 500);
  final Map<String, String> _markerStates = {};

  double _currentZoomLevel = 15.0;
  double _lastZoomLevel = 15.0;
  bool _showRecenterButton = false;
  VoidCallback? _recenterCallback;

  // Animation controller for UI animations
  late AnimationController _vehicleAnimationController;

  @override
  void initState() {
    super.initState();
    
    // Initialize animation controller for UI animations  
    _vehicleAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }


  void _recenterOnVehicle() {
    try {
      if (_recenterCallback != null) {
        _recenterCallback!();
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
        break;
      case Loading():
        break;
      case Loaded():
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
          context.router.maybePop();
          _isStudentBottomSheetShowing = false;
        }

        if (state.hasArrivedAtCurrentStop &&
            state.isNavigationActive &&
            !_isArrivalDialogShowing &&
            _lastArrivalStopIndex != state.currentStopIndex) {
          _showArrivalDialog(state.rideDetail.stops[state.currentStopIndex]);
        }

        if (!state.hasArrivedAtCurrentStop && _isArrivalDialogShowing) {
          _isArrivalDialogShowing = false;
          _lastArrivalStopIndex = null;
        }

        if (state.isNavigationActive && state.currentLocation != null) {
          _focusOnCurrentLocation(state.currentLocation!);
        }
        break;
      case Error():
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
            },
            onRecenterMethodAvailable: (recenterMethod) {
              _recenterCallback = recenterMethod;
            },
          ),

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

          if (isPaused || isRerouting)
            Positioned(
              top: MediaQuery.of(context).padding.top + 120,
              left: 16,
              right: 16,
              child: NavigationStatusOverlay(
                isPaused: isPaused,
                isOffRoute: false,
                isRerouting: isRerouting,
              ),
            ),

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
                        _recenterOnVehicle();
                      },
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      child: const Icon(Icons.my_location),
                      tooltip: 'Re-center on vehicle',
                      heroTag: "recenter",
                    ),
                  if (_showRecenterButton) const SizedBox(height: 8),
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

          if (showEndTripConfirmation)
            const Positioned.fill(
              child: EndTripConfirmationDialog(),
            ),
        ],
      ),
    );
  }

  Widget _buildErrorStateView(String message) {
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
                  if (isLocationError) ...{
                    OutlinedButton.icon(
                      onPressed: () => _openAppSettings(),
                      icon: const Icon(Icons.settings),
                      label: const Text('Open Settings'),
                    ),
                    const SizedBox(width: 16),
                  },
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

    ScaffoldMessenger.of(context).hideCurrentMaterialBanner();

    final currentBloc = context.read<DriverNavigationBloc>();
    final tripId = widget.tripId;

    currentBloc.add(DriverNavigationEvent.initializeNavigation(tripId));
  }

  void _updateMapData({
    required RideDetail rideDetail,
    required Location? currentLocation,
    required List<gmaps.LatLng> polylinePoints,
    required int currentStopIndex,
    bool isNavigationActive = false
  }) {

    final now = DateTime.now();
    final shouldUpdateMarkers =
        now.difference(_lastMarkerUpdate) > _markerUpdateThreshold;

    if (shouldUpdateMarkers || _markersNeedUpdate) {
      _updateMarkersOptimized(rideDetail, currentStopIndex, currentLocation);
      _lastMarkerUpdate = now;
      _markersNeedUpdate = false;
    }


    if (currentLocation != null && !isNavigationActive) {
      _updateCameraPosition(currentLocation);
    }
  }

  void _updateMarkersOptimized(RideDetail rideDetail, int currentStopIndex, Location? currentLocation) async {
    final newStopMarkers = <gmaps.Marker>{};

    for (int i = 0; i < rideDetail.stops.length; i++) {
      final stop = rideDetail.stops[i];
      final nextUncompletedIndex = _findNextUncompletedStopIndex(rideDetail.stops);
      final isCurrentStop = i == nextUncompletedIndex;
      final isCompleted = stop.completed; // Use the completed flag from the Stop model

      final stopMarkerId = 'stop_$i';
      final existingMarker =
          _markers.where((m) => m.markerId.value == stopMarkerId).firstOrNull;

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
            position: gmaps.LatLng(
              stop.latitude,
              stop.longitude,
            ),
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

    // Vehicle marker is handled by NavigationMapWidget
  }

  Future<gmaps.BitmapDescriptor> createStopMarkerBitmap(
    String text, 
    Color color, 
    {int size = 80}
  ) async {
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

  bool _needsStopMarkerUpdate(
    gmaps.Marker existingMarker, 
    bool isCurrentStop, 
    bool isCompleted
  ) {
    final markerId = existingMarker.markerId.value;
    final currentState = '${isCurrentStop ? 'current' : ''}${isCompleted ? 'completed' : 'pending'}';
    final previousState = _markerStates[markerId];
    
    final needsUpdate = previousState != currentState;
    
    if (needsUpdate) {
      _markerStates[markerId] = currentState;
    }
    
    return needsUpdate;
  }



  void _updateMarkersForZoomChange() {
    _markerIconCache.clear();
    _markersNeedUpdate = true;

    // Vehicle marker updates are handled by NavigationMapWidget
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
  void _updateCameraPosition(Location location) {
    final speed = double.tryParse(location.speed) ?? 0;
    final isMoving = speed > 1;

    _mapController?.animateCamera(
      gmaps.CameraUpdate.newCameraPosition(
        gmaps.CameraPosition(
          target: gmaps.LatLng(location.latitude, location.longitude),
          zoom: cameraZoomLevel,
          bearing: double.tryParse(location.heading) ?? (isMoving ? (speed * 10).clamp(0, 360) : 0),
          tilt: tilt,
        ),
      ),
    );
  }

  void _showStudentBottomSheet(List<RideStudent> students) {
    if (!mounted || _isStudentBottomSheetShowing) return;

    final navigationBloc = context.read<DriverNavigationBloc>();
    final currentState = navigationBloc.state;

    if (currentState is! Loaded) return;

    final currentStop = currentState.rideDetail.stops[currentState.currentStopIndex];

    final pickupStudents = students.where((s) => s.pickupStop?.id == currentStop.id).length;
    final dropoffStudents = students.where((s) => s.dropOffStop?.id == currentStop.id).length;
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

  void _triggerManualReroute() {
    if (!mounted) return;

    final currentState = context.read<DriverNavigationBloc>().state;
    if (currentState is Loaded && currentState.currentLocation != null) {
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

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Calculating new route...'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _enableMyLocation() async {
    // Location permissions handled by NavigationMapWidget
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


  @override
  void dispose() {
    // Dispose animation controller
    _vehicleAnimationController.dispose();
    
    _markerIconCache.clear();
    _markers.clear();
    _markerStates.clear();

    _isArrivalDialogShowing = false;
    _isStudentBottomSheetShowing = false;
    _lastArrivalStopIndex = null;

    super.dispose();
  }
}

