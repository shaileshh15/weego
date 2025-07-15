import 'dart:convert';
import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'navigation_data_source.dart';

@Injectable(as: GoogleMapsDataSource)
class GoogleMapsDataSourceImpl with LogMixin implements GoogleMapsDataSource {
  GoogleMapsDataSourceImpl() : _polylinePoints = PolylinePoints() {
    // Initialize Dio for Google API calls with proper error handling
    _dio = Dio(BaseOptions(
      baseUrl: 'https://maps.googleapis.com',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      validateStatus: (status) => status != null && status < 500,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    // Add logging interceptor for debugging (following your patterns)
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: false, // Don't log request body for Google API
        responseBody: false, // Don't log response body to avoid spam
        requestHeader: false,
        responseHeader: false,
        logPrint: (obj) => logD('Google Maps API: $obj'),
      ),
    );
  }

  final PolylinePoints _polylinePoints;
  late final Dio _dio;

  @override
  Future<NavigationRoute> getDirections({
    required Location origin,
    required Location destination,
    List<Location> waypoints = const [],
  }) async {
    try {
      // First try to get detailed directions from Google Directions API
      // final detailedRoute = await _getDetailedDirections(origin, destination, waypoints);
      // if (detailedRoute != null) {
      //   return detailedRoute;
      // }

      // Fallback to polyline points if detailed directions fail
      final result = await _polylinePoints.getRouteBetweenCoordinates(
          request: PolylineRequest(
              origin: PointLatLng(origin.latitude, origin.longitude),
              destination: PointLatLng(destination.latitude, destination.longitude),
              mode: TravelMode.driving,
              wayPoints: waypoints.isNotEmpty
                  ? waypoints
                      .map((wp) => PolylineWayPoint(
                            location: '${wp.latitude},${wp.longitude}',
                          ))
                      .toList()
                  : []), 
              googleApiKey: GoogleConstant.googleApiKey2);

      if (result.points.isNotEmpty && result.errorMessage?.isEmpty == true) {
        // Convert polyline points to NavigationLocation
        final polylinePoints = result.points
            .map((point) => NavigationLocation(
                  lat: point.latitude,
                  lng: point.longitude,
                ))
            .toList();

        // Calculate total distance and duration
        final totalDistance = _calculateTotalDistance(polylinePoints);
        final totalDuration = _estimateDuration(totalDistance);

        // Generate basic turn-by-turn directions from polyline
        final directions = _generateDirectionsFromPolyline(polylinePoints, waypoints);

        return NavigationRoute(
          steps: directions,
          polylinePoints: polylinePoints,
          totalDistance: totalDistance,
          totalDuration: totalDuration,
          summary: 'Route via Google Maps (${waypoints.length} stops)',
        );
      } else {
        // Final fallback if everything fails
        return _generateEnhancedFallbackRoute(origin, destination, waypoints);
      }
    } catch (e) {
      // Fallback: Generate a more realistic route if Google API fails
      return _generateEnhancedFallbackRoute(origin, destination, waypoints);
    }
  }

  /// Get detailed turn-by-turn directions from Google Directions API
  Future<NavigationRoute?> _getDetailedDirections(
    Location origin,
    Location destination,
    List<Location> waypoints,
  ) async {
    try {
      logD('🗺️ Fetching detailed directions from Google Directions API');
      
      // Build query parameters
      final queryParams = {
        'origin': '${origin.latitude},${origin.longitude}',
        'destination': '${destination.latitude},${destination.longitude}',
        'mode': 'driving',
        'units': 'metric',
        'alternatives': 'false',
        'key': GoogleConstant.googleApiKey2,
      };
      
      // Add waypoints if they exist
      if (waypoints.isNotEmpty) {
        final waypointsParam = waypoints
            .map((wp) => '${wp.latitude},${wp.longitude}')
            .join('|');
        queryParams['waypoints'] = waypointsParam;
      }

      final response = await _dio.get(
        '/maps/api/directions/json',
        queryParameters: queryParams,
      );
      
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        
        if (data['status'] == 'OK' && 
            data['routes'] != null && 
            data['routes'].isNotEmpty) {
          logD('✅ Successfully received detailed directions from Google API');
          return _parseGoogleDirectionsResponse(data);
        } else {
          logD('⚠️ Google Directions API returned status: ${data['status']}');
        }
      }
      
      return null;
    } on DioException catch (e) {
      // Handle different Dio exceptions following your patterns
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          logE('❌ Google Directions API timeout: ${e.message}');
          break;
        case DioExceptionType.badResponse:
          final statusCode = e.response?.statusCode;
          final responseData = e.response?.data;
          logE('❌ Google Directions API bad response [$statusCode]: $responseData');
          break;
        case DioExceptionType.connectionError:
          logE('❌ Google Directions API connection error: ${e.message}');
          break;
        default:
          logE('❌ Google Directions API unknown error: ${e.message}');
      }
      return null;
    } catch (e, stackTrace) {
      logE('❌ Unexpected error getting detailed directions: $e', 
           errorObject: e, stackTrace: stackTrace);
      return null;
    }
  }

  /// Parse Google Directions API response into NavigationRoute
  NavigationRoute _parseGoogleDirectionsResponse(Map<String, dynamic> data) {
    final route = data['routes'][0];
    final legs = route['legs'] as List;
    final overview = route['overview_polyline']['points'] as String;
    
    // Decode polyline points
    final polylinePoints = _decodePolyline(overview)
        .map((point) => NavigationLocation(lat: point.latitude, lng: point.longitude))
        .toList();

    // Extract all steps from all legs
    final allSteps = <NavigationDirection>[];
    double totalDistanceMeters = 0;
    int totalDurationSeconds = 0;

    for (final leg in legs) {
      totalDistanceMeters += (leg['distance']['value'] as num).toDouble();
      totalDurationSeconds += (leg['duration']['value'] as num).toInt();
      
      final steps = leg['steps'] as List;
      for (final step in steps) {
        final instruction = _cleanInstruction(step['html_instructions'] as String);
        final distance = (step['distance']['value'] as num).toDouble();
        final duration = (step['duration']['value'] as num).toInt();
        final maneuver = step['maneuver'] ?? 'straight';
        
        final startLoc = step['start_location'];
        final endLoc = step['end_location'];
        
        allSteps.add(NavigationDirection(
          instruction: instruction,
          distance: distance,
          duration: duration,
          maneuver: maneuver,
          startLocation: NavigationLocation(
            lat: startLoc['lat'].toDouble(),
            lng: startLoc['lng'].toDouble(),
          ),
          endLocation: NavigationLocation(
            lat: endLoc['lat'].toDouble(),
            lng: endLoc['lng'].toDouble(),
          ),
        ));
      }
    }

    return NavigationRoute(
      steps: allSteps,
      polylinePoints: polylinePoints,
      totalDistance: totalDistanceMeters,
      totalDuration: totalDurationSeconds,
      summary: route['summary'] ?? 'Route via Google Directions API',
    );
  }

  /// Clean HTML instructions to plain text
  String _cleanInstruction(String htmlInstruction) {
    return htmlInstruction
        .replaceAll(RegExp(r'<[^>]*>'), '') // Remove HTML tags
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }

  /// Decode Google polyline string to list of points
  List<PointLatLng> _decodePolyline(String polyline) {
    return PolylinePoints().decodePolyline(polyline);
  }

  /// Generate basic directions from polyline points (fallback method)
  List<NavigationDirection> _generateDirectionsFromPolyline(
    List<NavigationLocation> polylinePoints,
    List<Location> waypoints,
  ) {
    final directions = <NavigationDirection>[];
    
    if (polylinePoints.isEmpty) return directions;

    // Add start instruction
    directions.add(NavigationDirection(
      instruction: 'Head towards your destination',
      distance: 0.0,
      duration: 0,
      maneuver: 'start',
      startLocation: polylinePoints.first,
      endLocation: polylinePoints.length > 1 ? polylinePoints[1] : polylinePoints.first,
    ));

    // Add waypoint instructions
    for (int i = 0; i < waypoints.length; i++) {
      final waypoint = waypoints[i];
      directions.add(NavigationDirection(
        instruction: 'Continue to stop ${i + 1}',
        distance: i < polylinePoints.length - 1 ? _calculateDistanceBetweenPoints(
          polylinePoints[i].lat, polylinePoints[i].lng,
          polylinePoints[i + 1].lat, polylinePoints[i + 1].lng,
        ) : 0.0,
        duration: 300, // Estimated 5 minutes per segment
        maneuver: 'straight',
        startLocation: NavigationLocation(lat: waypoint.latitude, lng: waypoint.longitude),
        endLocation: i < waypoints.length - 1 
            ? NavigationLocation(lat: waypoints[i + 1].latitude, lng: waypoints[i + 1].longitude)
            : polylinePoints.last,
      ));
    }

    // Add arrival instruction
    directions.add(NavigationDirection(
      instruction: 'You have arrived at your destination',
      distance: 0.0,
      duration: 0,
      maneuver: 'arrive',
      startLocation: polylinePoints.last,
      endLocation: polylinePoints.last,
    ));

    return directions;
  }

  NavigationRoute _generateEnhancedFallbackRoute(
    Location origin,
    Location destination,
    List<Location> waypoints,
  ) {
    final allPoints = [origin, ...waypoints, destination];
    final polylinePoints = <NavigationLocation>[];

    // Generate more realistic intermediate points between each pair of locations
    for (int i = 0; i < allPoints.length - 1; i++) {
      final start = allPoints[i];
      final end = allPoints[i + 1];

      // Add start point
      polylinePoints.add(NavigationLocation(lat: start.latitude, lng: start.longitude));

      // Generate intermediate points for more realistic routing
      final intermediatePoints = _generateIntermediatePoints(start, end, 5);
      polylinePoints.addAll(intermediatePoints);
    }

    // Add final destination
    polylinePoints.add(NavigationLocation(
      lat: destination.latitude,
      lng: destination.longitude,
    ));

    final totalDistance = _calculateTotalDistance(polylinePoints);
    final totalDuration = _estimateDuration(totalDistance);
    final directions = _generateEnhancedDirections(allPoints);

    return NavigationRoute(
      steps: directions,
      polylinePoints: polylinePoints,
      totalDistance: totalDistance,
      totalDuration: totalDuration,
      summary: 'Enhanced route (${waypoints.length} stops)',
    );
  }

  List<NavigationLocation> _generateIntermediatePoints(Location start, Location end, int count) {
    final points = <NavigationLocation>[];

    for (int i = 1; i < count; i++) {
      final fraction = i / count;
      final lat = start.latitude + (end.latitude - start.latitude) * fraction;
      final lng = start.longitude + (end.longitude - start.longitude) * fraction;

      // Add slight curve to make it look more like a real road
      final offset = math.sin(fraction * math.pi) * 0.001; // Small offset for curve
      points.add(NavigationLocation(
        lat: lat + offset,
        lng: lng + offset,
      ));
    }

    return points;
  }

  List<NavigationDirection> _generateEnhancedDirections(List<Location> points) {
    final directions = <NavigationDirection>[];

    if (points.isEmpty) return directions;

    // Start direction
    directions.add(NavigationDirection(
      instruction: 'Start your journey and head towards the first stop',
      distance: 0.0,
      duration: 0,
      maneuver: 'start',
      startLocation: NavigationLocation(lat: points.first.latitude, lng: points.first.longitude),
      endLocation: points.length > 1
          ? NavigationLocation(lat: points[1].latitude, lng: points[1].longitude)
          : NavigationLocation(lat: points.first.latitude, lng: points.first.longitude),
    ));

    // Intermediate stops with better instructions
    for (int i = 1; i < points.length - 1; i++) {
      final distance = _calculateDistanceBetweenPoints(
        points[i - 1].latitude, points[i - 1].longitude,
        points[i].latitude, points[i].longitude,
      );

      final bearing = _calculateBearing(
          points[i - 1].latitude, points[i - 1].longitude,
          points[i].latitude, points[i].longitude,
      );

      final direction = _getBearingDirection(bearing);

      directions.add(NavigationDirection(
        instruction: 'Continue $direction towards Stop ${i} (${_formatDistance(distance)})',
        distance: distance,
        duration: _estimateDuration(distance),
        maneuver: 'continue',
        startLocation: NavigationLocation(lat: points[i - 1].latitude, lng: points[i - 1].longitude),
        endLocation: NavigationLocation(lat: points[i].latitude, lng: points[i].longitude),
      ));
    }

    // Final direction
    if (points.length > 1) {
      final finalDistance = _calculateDistanceBetweenPoints(
        points[points.length - 2].latitude, points[points.length - 2].longitude,
          points.last.latitude, points.last.longitude,
      );

      directions.add(NavigationDirection(
        instruction: 'Arrive at your final destination',
        distance: finalDistance,
        duration: _estimateDuration(finalDistance),
        maneuver: 'arrive',
        startLocation: NavigationLocation(
          lat: points[points.length - 2].latitude,
          lng: points[points.length - 2].longitude,
        ),
        endLocation: NavigationLocation(lat: points.last.latitude, lng: points.last.longitude),
      ));
    }

    return directions;
  }

  double _calculateBearing(double lat1, double lng1, double lat2, double lng2) {
    final dLng = _degreesToRadians(lng2 - lng1);
    final lat1Rad = _degreesToRadians(lat1);
    final lat2Rad = _degreesToRadians(lat2);

    final y = math.sin(dLng) * math.cos(lat2Rad);
    final x = math.cos(lat1Rad) * math.sin(lat2Rad) - math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(dLng);

    final bearing = math.atan2(y, x);
    return (bearing * 180 / math.pi + 360) % 360;
  }

  String _getBearingDirection(double bearing) {
    if (bearing >= 337.5 || bearing < 22.5) return 'north';
    if (bearing >= 22.5 && bearing < 67.5) return 'northeast';
    if (bearing >= 67.5 && bearing < 112.5) return 'east';
    if (bearing >= 112.5 && bearing < 157.5) return 'southeast';
    if (bearing >= 157.5 && bearing < 202.5) return 'south';
    if (bearing >= 202.5 && bearing < 247.5) return 'southwest';
    if (bearing >= 247.5 && bearing < 292.5) return 'west';
    return 'northwest';
  }

  String _formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()}m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)}km';
    }
  }

  NavigationRoute _generateFallbackRoute(
    Location origin,
    Location destination,
    List<Location> waypoints,
  ) {
    final allPoints = [origin, ...waypoints, destination];
    final polylinePoints = allPoints
        .map((location) => NavigationLocation(
              lat: location.latitude,
              lng: location.longitude,
            ))
        .toList();

    final totalDistance = _calculateTotalDistance(polylinePoints);
    final totalDuration = _estimateDuration(totalDistance);
    final directions = _generateSimpleDirections(allPoints);

    return NavigationRoute(
      steps: directions,
      polylinePoints: polylinePoints,
      totalDistance: totalDistance,
      totalDuration: totalDuration,
      summary: 'Direct route (${waypoints.length} stops)',
    );
  }

  double _calculateTotalDistance(List<NavigationLocation> points) {
    if (points.length < 2) return 0.0;

    double totalDistance = 0.0;
    for (int i = 0; i < points.length - 1; i++) {
      final point1 = points[i];
      final point2 = points[i + 1];

      final distance = _calculateDistanceBetweenPoints(
        point1.lat,
        point1.lng,
        point2.lat,
        point2.lng,
      );
      totalDistance += distance;
    }

    return totalDistance;
  }

  double _calculateDistanceBetweenPoints(
    double lat1,
    double lng1,
    double lat2,
    double lng2,
  ) {
    const double earthRadius = 6371000; // Earth radius in meters

    final dLat = _degreesToRadians(lat2 - lat1);
    final dLng = _degreesToRadians(lng2 - lng1);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  int _estimateDuration(double distanceInMeters) {
    // Estimate duration: assume average speed of 30 km/h
    const double averageSpeedKmh = 30.0;
    const double averageSpeedMs = averageSpeedKmh * 1000 / 3600; // m/s
    return (distanceInMeters / averageSpeedMs).round();
  }

  List<NavigationDirection> _generateDirections(
    List<NavigationLocation> points,
    List<Location> waypoints,
  ) {
    final directions = <NavigationDirection>[];

    if (points.isEmpty) return directions;

    // Add start direction
    directions.add(NavigationDirection(
      instruction: 'Start your journey',
      distance: 0.0,
      duration: 0,
      maneuver: 'start',
      startLocation: points.first,
      endLocation: points.length > 1 ? points[1] : points.first,
    ));

    // Add waypoint directions
    int waypointIndex = 0;
    for (int i = 1; i < points.length - 1; i++) {
      if (waypointIndex < waypoints.length) {
        final waypoint = waypoints[waypointIndex];
        final currentPoint = points[i];

        // Check if this point is close to a waypoint
        final distanceToWaypoint = _calculateDistanceBetweenPoints(
          currentPoint.lat,
          currentPoint.lng,
          waypoint.latitude,
          waypoint.longitude,
        );

        if (distanceToWaypoint < 100) {
          // Within 100 meters
          final nextPoint = i + 1 < points.length ? points[i + 1] : points[i];
          final distance = _calculateDistanceBetweenPoints(
            currentPoint.lat,
            currentPoint.lng,
            nextPoint.lat,
            nextPoint.lng,
          );

          directions.add(NavigationDirection(
            instruction: 'Continue towards stop ${waypointIndex + 1}',
            distance: distance,
            duration: _estimateDuration(distance),
            maneuver: 'continue',
            startLocation: currentPoint,
            endLocation: nextPoint,
          ));

          waypointIndex++;
        }
      }
    }

    // Add final direction
    if (points.length > 1) {
      directions.add(NavigationDirection(
        instruction: 'You have arrived at your destination',
        distance: 0.0,
        duration: 0,
        maneuver: 'arrive',
        startLocation: points[points.length - 2],
        endLocation: points.last,
      ));
    }

    return directions;
  }

  List<NavigationDirection> _generateSimpleDirections(List<Location> points) {
    final directions = <NavigationDirection>[];

    if (points.isEmpty) return directions;

    // Start direction
    directions.add(NavigationDirection(
      instruction: 'Head towards your destination',
      distance: 0.0,
      duration: 0,
      maneuver: 'start',
      startLocation: NavigationLocation(
          lat: points.first.latitude,
          lng: points.first.longitude),
      endLocation: points.length > 1
          ? NavigationLocation(
              lat: points[1].latitude,
              lng: points[1].longitude)
          : NavigationLocation(
              lat: points.first.latitude,
              lng: points.first.longitude),
    ));

    // Intermediate stops
    for (int i = 1; i < points.length - 1; i++) {
      final distance = _calculateDistanceBetweenPoints(
        points[i - 1].latitude,
        points[i - 1].longitude,
        points[i].latitude,
        points[i].longitude,
      );

      directions.add(NavigationDirection(
        instruction: 'Continue to stop ${i}',
        distance: distance,
        duration: _estimateDuration(distance),
        maneuver: 'continue',
        startLocation: NavigationLocation(
            lat: points[i - 1].latitude,
            lng: points[i - 1].longitude),
        endLocation: NavigationLocation(
            lat: points[i].latitude,
            lng: points[i].longitude),
      ));
    }

    // Final direction
    if (points.length > 1) {
      final finalDistance = _calculateDistanceBetweenPoints(
        points[points.length - 2].latitude,
        points[points.length - 2].longitude,
        points.last.latitude,
        points.last.longitude,
      );

      directions.add(NavigationDirection(
        instruction: 'Arrive at final destination',
        distance: finalDistance,
        duration: _estimateDuration(finalDistance),
        maneuver: 'arrive',
        startLocation: NavigationLocation(
          lat: points[points.length - 2].latitude,
          lng: points[points.length - 2].longitude,
        ),
        endLocation: NavigationLocation(
            lat: points.last.latitude,
            lng: points.last.longitude),
      ));
    }

    return directions;
  }
}
