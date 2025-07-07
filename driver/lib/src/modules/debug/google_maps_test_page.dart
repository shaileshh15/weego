import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gmaps;
import 'package:auto_route/auto_route.dart';

@RoutePage()
class GoogleMapsTestPage extends StatefulWidget {
  const GoogleMapsTestPage({super.key});

  @override
  State<GoogleMapsTestPage> createState() => _GoogleMapsTestPageState();
}

class _GoogleMapsTestPageState extends State<GoogleMapsTestPage> {
  gmaps.GoogleMapController? _controller;
  String _debugInfo = "Map not loaded yet...";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Google Maps Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          // Debug Info Panel
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.grey[100],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Debug Info:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(_debugInfo),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _testMapFeatures,
                  child: const Text('Test Map Features'),
                ),
              ],
            ),
          ),
          
          // Google Map
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: Colors.red, width: 2),
              ),
              child: gmaps.GoogleMap(
                onMapCreated: (gmaps.GoogleMapController controller) {
                  _controller = controller;
                  setState(() {
                    _debugInfo = "✅ Map created successfully!";
                  });
                  print("🗺️ GoogleMap onMapCreated called");
                },
                initialCameraPosition: const gmaps.CameraPosition(
                  target: gmaps.LatLng(37.7749, -122.4194), // San Francisco
                  zoom: 12,
                ),
                onCameraMove: (gmaps.CameraPosition position) {
                  print("📷 Camera moved to: ${position.target}");
                },
                onTap: (gmaps.LatLng position) {
                  setState(() {
                    _debugInfo = "🖱️ Tapped at: ${position.latitude}, ${position.longitude}";
                  });
                  print("👆 Map tapped at: $position");
                },
                myLocationEnabled: false, // Disable for now to avoid permission issues
                myLocationButtonEnabled: false,
                zoomControlsEnabled: true,
                mapToolbarEnabled: true,
                compassEnabled: true,
                trafficEnabled: false,
                buildingsEnabled: true,
                mapType: gmaps.MapType.normal,
                markers: {
                  const gmaps.Marker(
                    markerId: gmaps.MarkerId('test_marker'),
                    position: gmaps.LatLng(37.7749, -122.4194),
                    infoWindow: gmaps.InfoWindow(
                      title: 'Test Marker',
                      snippet: 'This marker should be visible if Google Maps is working',
                    ),
                  ),
                },
              ),
            ),
          ),
          
          // Control Panel
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _moveCameraToNewYork,
                  child: const Text('Move to NYC'),
                ),
                ElevatedButton(
                  onPressed: _moveCameraToLondon,
                  child: const Text('Move to London'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _testMapFeatures() {
    if (_controller != null) {
      setState(() {
        _debugInfo = "🧪 Testing map features...";
      });
      
      // Test camera movement
      _controller!.animateCamera(
        gmaps.CameraUpdate.newCameraPosition(
          const gmaps.CameraPosition(
            target: gmaps.LatLng(40.7128, -74.0060), // New York
            zoom: 14,
          ),
        ),
      );
      
      Future.delayed(const Duration(seconds: 1), () {
        setState(() {
          _debugInfo = "✅ Camera animation test completed!";
        });
      });
    } else {
      setState(() {
        _debugInfo = "❌ Map controller is null - map not ready";
      });
    }
  }

  void _moveCameraToNewYork() {
    _controller?.animateCamera(
      gmaps.CameraUpdate.newCameraPosition(
        const gmaps.CameraPosition(
          target: gmaps.LatLng(40.7128, -74.0060), // New York
          zoom: 12,
        ),
      ),
    );
    setState(() {
      _debugInfo = "📍 Moved to New York City";
    });
  }

  void _moveCameraToLondon() {
    _controller?.animateCamera(
      gmaps.CameraUpdate.newCameraPosition(
        const gmaps.CameraPosition(
          target: gmaps.LatLng(51.5074, -0.1278), // London
          zoom: 12,
        ),
      ),
    );
    setState(() {
      _debugInfo = "📍 Moved to London";
    });
  }
}