import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

import 'chat_bloc.dart';

@RoutePage()
class ChatPage extends StatelessWidget
    with LogMixin
    implements AutoRouteWrapper {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.colorScheme.surfaceDim,
      body: Text(
        "Chat Page",
        style: TextStyle().styleProximaNova(context,
            color: context.theme.colorScheme.onSurface),
      ),
    );
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance.get<ChatBloc>()..add(const ChatEvent.started()),
      child: this, // this as the child Important!
    );
  }
}
//
// import 'package:flutter/material.dart';
// import 'package:google_maps_flutter/google_maps_flutter.dart';
// import 'package:flutter_3d_controller/flutter_3d_controller.dart';
// import 'dart:async';
// import 'dart:typed_data';
// import 'dart:ui' as ui;
// import 'package:flutter/rendering.dart';
// import 'package:flutter/services.dart';
//
// class ChatPage extends StatefulWidget {
//   const ChatPage({super.key});
//
//   @override
//   _ChatPageState createState() => _ChatPageState();
// }
//
// class _ChatPageState extends State<ChatPage> {
//   GoogleMapController? _mapController;
//   Set<Marker> _markers = {};
//   Map<String, BitmapDescriptor> _3dMarkerIcons = {};
//   bool _markersLoaded = false;
//
//   // Sample locations for 3D model markers
//   final List<Model3DLocation> _locations = [
//     Model3DLocation(
//       id: '1',
//       position: LatLng(37.7749, -122.4194), // San Francisco
//       title: 'San Francisco Tower',
//       gltfAsset: 'assets/models/tower.gltf',
//       modelUrl: 'https://modelviewer.dev/shared-assets/models/Astronaut.glb',
//       markerSize: 80.0,
//     ),
//     Model3DLocation(
//       id: '2',
//       position: LatLng(40.7128, -74.0060), // New York
//       title: 'NYC Building',
//       gltfAsset: 'assets/models/building.gltf',
//       modelUrl: 'https://modelviewer.dev/shared-assets/models/RobotExpressive.glb',
//       markerSize: 100.0,
//     ),
//     Model3DLocation(
//       id: '3',
//       position: LatLng(34.0522, -118.2437), // Los Angeles
//       title: 'LA Drone',
//       gltfAsset: 'assets/models/drone.gltf',
//       modelUrl: 'https://modelviewer.dev/shared-assets/models/Horse.glb',
//       markerSize: 90.0,
//     ),
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _initialize3DMarkers();
//   }
//
//   Future<void> _initialize3DMarkers() async {
//     // Generate 3D marker icons for each location
//     for (Model3DLocation location in _locations) {
//       BitmapDescriptor icon = await _create3DMarkerIcon(location);
//       _3dMarkerIcons[location.id] = icon;
//     }
//
//     // Create markers with 3D icons
//     _createMarkersWithIcons();
//   }
//
//   Future<BitmapDescriptor> _create3DMarkerIcon(Model3DLocation location) async {
//     try {
//       // Create a 3D model widget
//       Widget modelWidget = _build3DMarkerWidget(location);
//
//       // Convert widget to image
//       return await _widgetToBitmapDescriptor(
//           modelWidget,
//           Size(location.markerSize, location.markerSize)
//       );
//     } catch (e) {
//       print('Error creating 3D marker for ${location.title}: $e');
//       // Fallback to custom drawn marker
//       return await _createFallbackMarkerIcon(location);
//     }
//   }
//
//   Widget _build3DMarkerWidget(Model3DLocation location) {
//     return Container(
//       width: location.markerSize,
//       height: location.markerSize,
//       decoration: BoxDecoration(
//         color: Colors.transparent,
//         borderRadius: BorderRadius.circular(location.markerSize / 2),
//       ),
//       child: Stack(
//         children: [
//           // Background circle
//           Container(
//             width: location.markerSize,
//             height: location.markerSize,
//             decoration: BoxDecoration(
//               color: Colors.white,
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black26,
//                   blurRadius: 4,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//           ),
//
//           // 3D Model viewer (miniature)
//           Positioned.fill(
//             child: Padding(
//               padding: EdgeInsets.all(4),
//               child: ClipOval(
//                 child: Flutter3DViewer(
//                   src: location.modelUrl,
//                   alt: location.title,
//                   autoRotate: true,
//                   cameraControls: false,
//                   progressBarColor: Colors.transparent,
//                   backgroundColor: Colors.white,
//                 ),
//               ),
//             ),
//           ),
//
//           // Border
//           Container(
//             width: location.markerSize,
//             height: location.markerSize,
//             decoration: BoxDecoration(
//               border: Border.all(color: Colors.blue, width: 2),
//               shape: BoxShape.circle,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Future<BitmapDescriptor> _widgetToBitmapDescriptor(Widget widget, Size size) async {
//     final RenderRepaintBoundary repaintBoundary = RenderRepaintBoundary();
//
//     final RenderView renderView = RenderView(
//       child: RenderPositionedBox(
//         alignment: Alignment.center,
//         child: repaintBoundary,
//       ),
//       configuration: ViewConfiguration(
//         size: size,
//         devicePixelRatio: 1.0,
//       ),
//       window: WidgetsBinding.instance.window,
//       view: null,
//     );
//
//     final PipelineOwner pipelineOwner = PipelineOwner();
//     final BuildOwner buildOwner = BuildOwner(focusManager: FocusManager());
//
//     pipelineOwner.rootNode = renderView;
//     renderView.prepareInitialFrame();
//
//     final RenderObjectToWidgetElement<RenderBox> rootElement =
//     RenderObjectToWidgetAdapter<RenderBox>(
//       container: repaintBoundary,
//       child: widget,
//     ).attachToRenderTree(buildOwner);
//
//     buildOwner.buildScope(rootElement);
//     buildOwner.finalizeTree();
//     pipelineOwner.flushLayout();
//     pipelineOwner.flushCompositingBits();
//     pipelineOwner.flushPaint();
//
//     final ui.Image image = await repaintBoundary.toImage(pixelRatio: 2.0);
//     final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
//     final Uint8List uint8List = byteData!.buffer.asUint8List();
//
//     return BitmapDescriptor.fromBytes(uint8List);
//   }
//
//   Future<BitmapDescriptor> _createFallbackMarkerIcon(Model3DLocation location) async {
//     final ui.PictureRecorder pictureRecorder = ui.PictureRecorder();
//     final Canvas canvas = Canvas(pictureRecorder);
//     final double size = location.markerSize;
//
//     // Draw background circle
//     final Paint backgroundPaint = Paint()
//       ..color = Colors.white
//       ..style = PaintingStyle.fill;
//     canvas.drawCircle(Offset(size/2, size/2), size/2, backgroundPaint);
//
//     // Draw border
//     final Paint borderPaint = Paint()
//       ..color = Colors.blue
//       ..style = PaintingStyle.stroke
//       ..strokeWidth = 3;
//     canvas.drawCircle(Offset(size/2, size/2), size/2 - 1.5, borderPaint);
//
//     // Draw 3D-like cube icon
//     final Paint cubePaint = Paint()..color = Colors.blueAccent;
//     final double cubeSize = size * 0.4;
//     final double centerX = size / 2;
//     final double centerY = size / 2;
//
//     // Front face
//     canvas.drawRect(
//         Rect.fromLTWH(
//             centerX - cubeSize/2,
//             centerY - cubeSize/2,
//             cubeSize,
//             cubeSize
//         ),
//         cubePaint
//     );
//
//     // Top face (3D effect)
//     final Paint topPaint = Paint()..color = Colors.lightBlueAccent;
//     final Path topPath = Path();
//     topPath.moveTo(centerX - cubeSize/2, centerY - cubeSize/2);
//     topPath.lineTo(centerX, centerY - cubeSize/2 - cubeSize/4);
//     topPath.lineTo(centerX + cubeSize/2, centerY - cubeSize/2 - cubeSize/4);
//     topPath.lineTo(centerX + cubeSize/2, centerY - cubeSize/2);
//     topPath.close();
//     canvas.drawPath(topPath, topPaint);
//
//     // Right face (3D effect)
//     final Paint rightPaint = Paint()..color = Colors.blue[700]!;
//     final Path rightPath = Path();
//     rightPath.moveTo(centerX + cubeSize/2, centerY - cubeSize/2);
//     rightPath.lineTo(centerX + cubeSize/2 + cubeSize/4, centerY - cubeSize/4);
//     rightPath.lineTo(centerX + cubeSize/2 + cubeSize/4, centerY + cubeSize/4);
//     rightPath.lineTo(centerX + cubeSize/2, centerY + cubeSize/2);
//     rightPath.close();
//     canvas.drawPath(rightPath, rightPaint);
//
//     final ui.Picture picture = pictureRecorder.endRecording();
//     final ui.Image image = await picture.toImage(size.toInt(), size.toInt());
//     final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
//     final Uint8List uint8List = byteData!.buffer.asUint8List();
//
//     return BitmapDescriptor.fromBytes(uint8List);
//   }
//
//   void _createMarkersWithIcons() {
//     Set<Marker> markers = {};
//
//     for (Model3DLocation location in _locations) {
//       BitmapDescriptor? icon = _3dMarkerIcons[location.id];
//
//       if (icon != null) {
//         markers.add(
//           Marker(
//             markerId: MarkerId(location.id),
//             position: location.position,
//             icon: icon,
//             infoWindow: InfoWindow(
//               title: location.title,
//               snippet: '3D Model Marker - Tap for details',
//             ),
//             onTap: () => _onMarkerTapped(location),
//           ),
//         );
//       }
//     }
//
//     setState(() {
//       _markers = markers;
//       _markersLoaded = true;
//     });
//   }
//
//   void _onMarkerTapped(Model3DLocation location) {
//     // Show detailed 3D model viewer
//     showDialog(
//       context: context,
//       builder: (context) => _build3DModelDialog(location),
//     );
//   }
//
//   Widget _build3DModelDialog(Model3DLocation location) {
//     return Dialog(
//       backgroundColor: Colors.transparent,
//       child: Container(
//         width: MediaQuery.of(context).size.width * 0.9,
//         height: MediaQuery.of(context).size.height * 0.7,
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//         ),
//         child: Column(
//           children: [
//             // Header
//             Container(
//               padding: EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.blue,
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(16),
//                   topRight: Radius.circular(16),
//                 ),
//               ),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Expanded(
//                     child: Text(
//                       location.title,
//                       style: TextStyle(
//                         color: Colors.white,
//                         fontSize: 18,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                   IconButton(
//                     icon: Icon(Icons.close, color: Colors.white),
//                     onPressed: () => Navigator.pop(context),
//                   ),
//                 ],
//               ),
//             ),
//
//             // 3D Model Viewer
//             Expanded(
//               child: Container(
//                 margin: EdgeInsets.all(8),
//                 child: ClipRRect(
//                   borderRadius: BorderRadius.circular(8),
//                   child: Flutter3DViewer(
//                     src: location.modelUrl,
//                     alt: location.title,
//                     autoRotate: true,
//                     cameraControls: true,
//                     progressBarColor: Colors.blue,
//                     backgroundColor: Colors.grey[100]!,
//                   ),
//                 ),
//               ),
//             ),
//
//             // Info and controls
//             Container(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 children: [
//                   Text(
//                     'Interactive 3D Model',
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                   SizedBox(height: 8),
//                   Text(
//                     'Drag to rotate • Pinch to zoom • Double-tap to reset',
//                     style: TextStyle(
//                       fontSize: 12,
//                       color: Colors.grey[600],
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('3D Model Markers'),
//         backgroundColor: Colors.blue,
//         actions: [
//           IconButton(
//             icon: Icon(Icons.refresh),
//             onPressed: () {
//               setState(() {
//                 _markersLoaded = false;
//                 _markers.clear();
//                 _3dMarkerIcons.clear();
//               });
//               _initialize3DMarkers();
//             },
//           ),
//         ],
//       ),
//       body: Stack(
//         children: [
//           // Google Map
//           GoogleMap(
//             onMapCreated: (GoogleMapController controller) {
//               _mapController = controller;
//             },
//             initialCameraPosition: CameraPosition(
//               target: LatLng(37.7749, -122.4194), // San Francisco
//               zoom: 10.0,
//             ),
//             markers: _markers,
//             mapType: MapType.normal,
//             myLocationEnabled: true,
//             myLocationButtonEnabled: true,
//             zoomControlsEnabled: true,
//           ),
//
//           // Loading indicator
//           if (!_markersLoaded)
//             Container(
//               color: Colors.black26,
//               child: Center(
//                 child: Container(
//                   padding: EdgeInsets.all(20),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       CircularProgressIndicator(),
//                       SizedBox(height: 16),
//                       Text(
//                         'Loading 3D Markers...',
//                         style: TextStyle(fontSize: 16),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//
//           // Info Panel
//           Positioned(
//             top: 16,
//             left: 16,
//             child: Container(
//               padding: EdgeInsets.all(12),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(8),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black26,
//                     blurRadius: 4,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   Row(
//                     children: [
//                       Icon(Icons.view_in_ar, color: Colors.blue, size: 20),
//                       SizedBox(width: 8),
//                       Text(
//                         '3D Model Markers',
//                         style: TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 14,
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 4),
//                   Text(
//                     '${_locations.length} locations',
//                     style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                   ),
//                   Text(
//                     'Tap markers for full view',
//                     style: TextStyle(fontSize: 12, color: Colors.grey[600]),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//           // Zoom level indicator
//           Positioned(
//             bottom: 100,
//             right: 16,
//             child: Container(
//               padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//               decoration: BoxDecoration(
//                 color: Colors.black87,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: Text(
//                 'Zoom: 10x',
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontSize: 12,
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//
//       // Floating action buttons for map controls
//       floatingActionButton: Column(
//         mainAxisAlignment: MainAxisAlignment.end,
//         children: [
//           FloatingActionButton(
//             mini: true,
//             heroTag: "center_map",
//             onPressed: _centerMapOnMarkers,
//             child: Icon(Icons.center_focus_strong),
//             backgroundColor: Colors.blue,
//           ),
//           SizedBox(height: 8),
//           FloatingActionButton(
//             mini: true,
//             heroTag: "map_type",
//             onPressed: _toggleMapType,
//             child: Icon(Icons.layers),
//             backgroundColor: Colors.green,
//           ),
//         ],
//       ),
//     );
//   }
//
//   void _centerMapOnMarkers() async {
//     if (_mapController != null && _locations.isNotEmpty) {
//       // Calculate bounds for all markers
//       double minLat = _locations.map((l) => l.position.latitude).reduce((a, b) => a < b ? a : b);
//       double maxLat = _locations.map((l) => l.position.latitude).reduce((a, b) => a > b ? a : b);
//       double minLng = _locations.map((l) => l.position.longitude).reduce((a, b) => a < b ? a : b);
//       double maxLng = _locations.map((l) => l.position.longitude).reduce((a, b) => a > b ? a : b);
//
//       LatLngBounds bounds = LatLngBounds(
//         southwest: LatLng(minLat, minLng),
//         northeast: LatLng(maxLat, maxLng),
//       );
//
//       await _mapController!.animateCamera(
//         CameraUpdate.newLatLngBounds(bounds, 100),
//       );
//     }
//   }
//
//   MapType _currentMapType = MapType.normal;
//
//   void _toggleMapType() {
//     setState(() {
//       _currentMapType = _currentMapType == MapType.normal
//           ? MapType.satellite
//           : MapType.normal;
//     });
//   }
// }
//
// class Model3DLocation {
//   final String id;
//   final LatLng position;
//   final String title;
//   final String gltfAsset;
//   final String modelUrl;
//   final double markerSize;
//
//   Model3DLocation({
//     required this.id,
//     required this.position,
//     required this.title,
//     required this.gltfAsset,
//     required this.modelUrl,
//     this.markerSize = 80.0,
//   });
// }
//
// // Helper class for managing 3D marker rendering
// class MarkerRenderer {
//   static Future<List<BitmapDescriptor>> generateBatch3DMarkers(
//       List<Model3DLocation> locations
//       ) async {
//     List<BitmapDescriptor> icons = [];
//
//     for (Model3DLocation location in locations) {
//       try {
//         BitmapDescriptor icon = await _renderSingle3DMarker(location);
//         icons.add(icon);
//       } catch (e) {
//         // Add fallback icon
//         icons.add(BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue));
//       }
//     }
//
//     return icons;
//   }
//
//   static Future<BitmapDescriptor> _renderSingle3DMarker(Model3DLocation location) async {
//     // This would contain the actual 3D rendering logic
//     // For now, return a custom drawn marker
//     return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
//   }
// }
