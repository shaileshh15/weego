import 'dart:math' as math;
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Injectable()
class NavigationInstructionService with LogMixin {
  static const double _turnThreshold = 30.0; // degrees
  static const double _uturnThreshold = 135.0; // degrees
  static const double _instructionDistance = 500.0; // meters
  static const double _approachingDistance = 100.0; // meters

  /// Generate navigation instruction based on current location and route
  NavigationInstruction? generateInstruction({
    required Location currentLocation,
    required List<Stop> stops,
    required List<LatLng> routePoints,
    double? currentBearing,
  }) {
    if (stops.isEmpty || routePoints.isEmpty) return null;

    final currentLatLng = LatLng(
      currentLocation.latitude,
      currentLocation.longitude,
    );

    // Find the next stop
    final nextStop = _findNextStop(currentLatLng, stops);
    if (nextStop == null) return null;

    // Find current position on route
    final currentRouteIndex = _findNearestRoutePointIndex(currentLatLng, routePoints);
    if (currentRouteIndex == -1) return null;

    // Look ahead for the next significant turn
    final nextTurn = _findNextTurn(
      currentLatLng,
      routePoints,
      currentRouteIndex,
      currentBearing,
    );

    if (nextTurn != null) {
      return _createTurnInstruction(nextTurn, nextStop);
    }

    // Check if approaching the stop
    final distanceToStop = _calculateDistance(
      currentLatLng,
      LatLng(nextStop.latitude, nextStop.longitude),
    );

    if (distanceToStop <= _approachingDistance) {
      return NavigationInstruction(
        type: NavigationInstructionType.approaching,
        instruction: "Approaching ${nextStop.name}",
        distance: distanceToStop,
        icon: Icons.location_on,
        nextStop: nextStop,
      );
    }

    // Default: Continue straight
    return NavigationInstruction(
      type: NavigationInstructionType.straight,
      instruction: "Continue to ${nextStop.name}",
      distance: distanceToStop,
      icon: Icons.straight,
      nextStop: nextStop,
    );
  }

  Stop? _findNextStop(LatLng currentLocation, List<Stop> stops) {
    // Sort stops by their route position
    final sortedStops = [...stops];
    sortedStops.sort((a, b) => (a.position ?? 0).compareTo(b.position ?? 0));

    // Find the next unvisited stop
    for (final stop in sortedStops) {
      // For simplicity, return the first stop in the route
      // In a real app, you'd track which stops have been completed
      return stop;
    }

    return null;
  }

  int _findNearestRoutePointIndex(LatLng currentLocation, List<LatLng> routePoints) {
    double minDistance = double.infinity;
    int nearestIndex = -1;

    for (int i = 0; i < routePoints.length; i++) {
      final distance = _calculateDistance(currentLocation, routePoints[i]);
      if (distance < minDistance) {
        minDistance = distance;
        nearestIndex = i;
      }
    }

    return nearestIndex;
  }

  NavigationTurn? _findNextTurn(
    LatLng currentLocation,
    List<LatLng> routePoints,
    int currentIndex,
    double? currentBearing,
  ) {
    const lookAheadDistance = 50; // Look ahead 50 route points

    for (int i = currentIndex; i < math.min(currentIndex + lookAheadDistance, routePoints.length - 2); i++) {
      final point1 = routePoints[i];
      final point2 = routePoints[i + 1];
      final point3 = routePoints[math.min(i + 2, routePoints.length - 1)];

      final bearing1 = _calculateBearing(point1, point2);
      final bearing2 = _calculateBearing(point2, point3);
      final angleDiff = _calculateAngleDifference(bearing1, bearing2);

      if (angleDiff.abs() > _turnThreshold) {
        final distanceToTurn = _calculateDistance(currentLocation, point2);

        if (distanceToTurn <= _instructionDistance) {
          return NavigationTurn(
            location: point2,
            angle: angleDiff,
            distance: distanceToTurn,
            type: _classifyTurn(angleDiff),
          );
        }
      }
    }

    return null;
  }

  NavigationInstruction _createTurnInstruction(NavigationTurn turn, Stop nextStop) {
    String instruction;
    IconData icon;
    NavigationInstructionType type;

    switch (turn.type) {
      case TurnType.left:
        instruction = "Turn left";
        icon = Icons.turn_left;
        type = NavigationInstructionType.turnLeft;
        break;
      case TurnType.right:
        instruction = "Turn right";
        icon = Icons.turn_right;
        type = NavigationInstructionType.turnRight;
        break;
      case TurnType.slightLeft:
        instruction = "Turn slight left";
        icon = Icons.turn_slight_left;
        type = NavigationInstructionType.turnSlightLeft;
        break;
      case TurnType.slightRight:
        instruction = "Turn slight right";
        icon = Icons.turn_slight_right;
        type = NavigationInstructionType.turnSlightRight;
        break;
      case TurnType.sharpLeft:
        instruction = "Turn sharp left";
        icon = Icons.turn_sharp_left;
        type = NavigationInstructionType.turnSharpLeft;
        break;
      case TurnType.sharpRight:
        instruction = "Turn sharp right";
        icon = Icons.turn_sharp_right;
        type = NavigationInstructionType.turnSharpRight;
        break;
      case TurnType.uturn:
        instruction = "Make a U-turn";
        icon = Icons.u_turn_left;
        type = NavigationInstructionType.uturn;
        break;
      case TurnType.straight:
        instruction = "Continue straight";
        icon = Icons.straight;
        type = NavigationInstructionType.straight;
        break;
    }

    final distanceText = turn.distance < 1000
        ? "${turn.distance.round()} m"
        : "${(turn.distance / 1000).toStringAsFixed(1)} km";

    return NavigationInstruction(
      type: type,
      instruction: "$instruction in $distanceText",
      distance: turn.distance,
      icon: icon,
      nextStop: nextStop,
    );
  }

  TurnType _classifyTurn(double angle) {
    final absAngle = angle.abs();

    if (absAngle >= _uturnThreshold) {
      return TurnType.uturn;
    } else if (absAngle >= 75) {
      return angle > 0 ? TurnType.sharpRight : TurnType.sharpLeft;
    } else if (absAngle >= 45) {
      return angle > 0 ? TurnType.right : TurnType.left;
    } else if (absAngle >= _turnThreshold) {
      return angle > 0 ? TurnType.slightRight : TurnType.slightLeft;
    } else {
      return TurnType.straight;
    }
  }

  double _calculateDistance(LatLng point1, LatLng point2) {
    const earthRadius = 6371000; // Earth's radius in meters
    final lat1Rad = point1.latitude * math.pi / 180;
    final lat2Rad = point2.latitude * math.pi / 180;
    final deltaLatRad = (point2.latitude - point1.latitude) * math.pi / 180;
    final deltaLngRad = (point2.longitude - point1.longitude) * math.pi / 180;

    final a = math.sin(deltaLatRad / 2) * math.sin(deltaLatRad / 2) +
        math.cos(lat1Rad) * math.cos(lat2Rad) *
        math.sin(deltaLngRad / 2) * math.sin(deltaLngRad / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _calculateBearing(LatLng point1, LatLng point2) {
    final lat1Rad = point1.latitude * math.pi / 180;
    final lat2Rad = point2.latitude * math.pi / 180;
    final deltaLngRad = (point2.longitude - point1.longitude) * math.pi / 180;

    final y = math.sin(deltaLngRad) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
        math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(deltaLngRad);

    final bearing = math.atan2(y, x) * 180 / math.pi;
    return (bearing + 360) % 360;
  }

  double _calculateAngleDifference(double bearing1, double bearing2) {
    double diff = bearing2 - bearing1;
    if (diff > 180) diff -= 360;
    if (diff < -180) diff += 360;
    return diff;
  }
}

// Data classes
class NavigationInstruction {
  final NavigationInstructionType type;
  final String instruction;
  final double distance;
  final IconData icon;
  final Stop nextStop;

  NavigationInstruction({
    required this.type,
    required this.instruction,
    required this.distance,
    required this.icon,
    required this.nextStop,
  });
}

class NavigationTurn {
  final LatLng location;
  final double angle;
  final double distance;
  final TurnType type;

  NavigationTurn({
    required this.location,
    required this.angle,
    required this.distance,
    required this.type,
  });
}

enum NavigationInstructionType {
  straight,
  turnLeft,
  turnRight,
  turnSlightLeft,
  turnSlightRight,
  turnSharpLeft,
  turnSharpRight,
  uturn,
  approaching,
}

enum TurnType {
  straight,
  left,
  right,
  slightLeft,
  slightRight,
  sharpLeft,
  sharpRight,
  uturn,
}
