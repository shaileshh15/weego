import 'package:injectable/injectable.dart';
import 'package:domain/domain.dart';
import 'package:data/data.dart';

/// Service demonstrating centralized route calculation using GoogleMapsDataSource
/// This service can be used across different modules (driver, parent, admin)
/// for consistent route calculation and navigation functionality
@Injectable()
class RouteCalculationService {
  final GoogleMapsDataSource _googleMapsDataSource;

  RouteCalculationService(this._googleMapsDataSource);

  /// Calculate optimal route through multiple stops
  /// This method can be used by:
  /// - Driver module: For navigation between stops
  /// - Parent module: For viewing estimated pickup/dropoff routes
  /// - Admin module: For route planning and optimization
  Future<NavigationRoute> calculateMultiStopRoute({
    required Location origin,
    required Location destination,
    required List<Location> waypoints,
  }) async {
    try {
      return await _googleMapsDataSource.getDirections(
        origin: origin,
        destination: destination,
        waypoints: waypoints,
      );
    } catch (e) {
      throw Exception('Failed to calculate route: $e');
    }
  }

  /// Calculate simple point-to-point route
  /// Useful for parent tracking and basic navigation
  Future<NavigationRoute> calculateDirectRoute({
    required Location origin,
    required Location destination,
  }) async {
    return calculateMultiStopRoute(
      origin: origin,
      destination: destination,
      waypoints: [],
    );
  }

  /// Calculate estimated travel time between two points
  /// Useful for displaying pickup estimates to parents
  Future<Duration> calculateTravelTime({
    required Location origin,
    required Location destination,
  }) async {
    final route = await calculateDirectRoute(
      origin: origin,
      destination: destination,
    );
    return Duration(seconds: route.totalDuration);
  }

  /// Calculate total trip distance
  /// Useful for billing and analytics
  Future<double> calculateTripDistance({
    required Location origin,
    required Location destination,
    required List<Location> waypoints,
  }) async {
    final route = await calculateMultiStopRoute(
      origin: origin,
      destination: destination,
      waypoints: waypoints,
    );
    return route.totalDistance;
  }

  /// Get route with turn-by-turn directions
  /// Useful for providing detailed navigation instructions
  Future<List<NavigationDirection>> getDetailedDirections({
    required Location origin,
    required Location destination,
    required List<Location> waypoints,
  }) async {
    final route = await calculateMultiStopRoute(
      origin: origin,
      destination: destination,
      waypoints: waypoints,
    );
    return route.steps;
  }

  /// Format route summary for display
  /// Useful for showing route information to users
  String formatRouteSummary(NavigationRoute route) {
    final distanceKm = (route.totalDistance / 1000).toStringAsFixed(1);
    final durationMinutes = (route.totalDuration / 60).round();
    
    return 'Distance: ${distanceKm}km • Duration: ${durationMinutes}min';
  }

  /// Calculate ETA based on current location and destination
  /// Useful for real-time updates to parents
  Future<DateTime> calculateETA({
    required Location currentLocation,
    required Location destination,
    List<Location> remainingStops = const [],
  }) async {
    final route = await calculateMultiStopRoute(
      origin: currentLocation,
      destination: destination,
      waypoints: remainingStops,
    );
    
    return DateTime.now().add(Duration(seconds: route.totalDuration));
  }
}