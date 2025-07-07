import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class NavigationMarkers {
  static BitmapDescriptor? _currentStopMarker;
  static BitmapDescriptor? _completedStopMarker;
  static BitmapDescriptor? _pendingStopMarker;
  static BitmapDescriptor? _driverMarker;

  /// Get the appropriate marker icon for a stop based on its state
  static BitmapDescriptor getStopMarker({
    required bool isCurrentStop,
    required bool isCompleted,
    required int studentCount,
  }) {
    if (isCompleted) {
      return _completedStopMarker ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
    } else if (isCurrentStop) {
      return _currentStopMarker ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue);
    } else {
      return _pendingStopMarker ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
    }
  }

  /// Get the driver location marker
  static BitmapDescriptor getDriverMarker() {
    return _driverMarker ?? BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
  }

  /// Initialize custom marker icons
  static Future<void> initializeMarkers() async {
    try {
      // You can customize these with your own marker images
      _currentStopMarker = await _createCustomMarker(
        color: Colors.blue,
        icon: Icons.location_on,
        size: 100,
      );

      _completedStopMarker = await _createCustomMarker(
        color: Colors.green,
        icon: Icons.check_circle,
        size: 100,
      );

      _pendingStopMarker = await _createCustomMarker(
        color: Colors.orange,
        icon: Icons.radio_button_unchecked,
        size: 100,
      );

      _driverMarker = await _createCustomMarker(
        color: Colors.red,
        icon: Icons.directions_bus,
        size: 120,
      );
    } catch (e) {
      // Fallback to default markers if custom marker creation fails
      print('Failed to create custom markers: $e');
    }
  }

  /// Create a custom marker with icon and color
  static Future<BitmapDescriptor> _createCustomMarker({
    required Color color,
    required IconData icon,
    required double size,
  }) async {
    // This is a simplified implementation
    // In a real app, you would create a custom marker image
    // For now, we'll use default markers with different colors

    double hue;
    if (color == Colors.blue) {
      hue = BitmapDescriptor.hueBlue;
    } else if (color == Colors.green) {
      hue = BitmapDescriptor.hueGreen;
    } else if (color == Colors.orange) {
      hue = BitmapDescriptor.hueOrange;
    } else if (color == Colors.red) {
      hue = BitmapDescriptor.hueRed;
    } else {
      hue = BitmapDescriptor.hueRed;
    }

    return BitmapDescriptor.defaultMarkerWithHue(hue);
  }

  /// Create a marker with student count badge
  static Future<BitmapDescriptor> createMarkerWithBadge({
    required Color color,
    required int studentCount,
  }) async {
    // This would create a custom marker with a student count badge
    // For now, returning a default marker
    return getStopMarker(
      isCurrentStop: false,
      isCompleted: false,
      studentCount: studentCount,
    );
  }

  /// Get pickup marker
  static BitmapDescriptor getPickupMarker() {
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen);
  }

  /// Get dropoff marker
  static BitmapDescriptor getDropoffMarker() {
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
  }

  /// Get mixed pickup/dropoff marker
  static BitmapDescriptor getMixedStopMarker() {
    return BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueOrange);
  }
}
