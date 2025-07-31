import 'dart:math' as math;
import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:domain/domain.dart';
import 'package:shared/shared.dart';
import 'navigation_data_source.dart';

@Injectable(as: GoogleMapsDataSource)
class GoogleMapsDataSourceImpl with LogMixin implements GoogleMapsDataSource {
  GoogleMapsDataSourceImpl() {
    // Initialize Dio for Google Routes API calls
    _dio = Dio(BaseOptions(
      baseUrl: 'https://maps.googleapis.com',
      connectTimeout: const Duration(seconds: 60),
      receiveTimeout: const Duration(seconds: 60),
      sendTimeout: const Duration(seconds: 60),
      validateStatus: (status) => status != null && status < 500,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    // Add logging interceptor for debugging
    _dio.interceptors.add(
      LogInterceptor(
        requestBody: false, // Don't log request body for Google API
        responseBody: false, // Don't log response body to avoid spam
        requestHeader: false,
        responseHeader: false,
        logPrint: (obj) => logD('Google Routes API: $obj'),
      ),
    );
  }

  late final Dio _dio;

  @override
  Future<NavigationRoute> getDirections({
    required Location origin,
    required Location destination,
    List<Location> waypoints = const [],
  }) async {
    try {
      // Use Google Routes API exclusively
      return await _getRoutesApiDirections(origin, destination, waypoints);
    } catch (e) {
      logE('❌ Google Routes API failed: $e');
      // If Routes API fails, generate enhanced fallback route
      return _generateEnhancedFallbackRoute(origin, destination, waypoints);
    }
  }

  /// Get directions from Google Routes API
  Future<NavigationRoute> _getRoutesApiDirections(
    Location origin,
    Location destination,
    List<Location> waypoints,
  ) async {
    try {
      logD('🗺️ Fetching detailed directions from Google Routes API');
      
      // Build request body for Routes API according to official documentation
      final requestBody = {
        'origin': {
          'location': {
            'latLng': {
              'latitude': origin.latitude,
              'longitude': origin.longitude,
            }
          }
        },
        'destination': {
          'location': {
            'latLng': {
              'latitude': destination.latitude,
              'longitude': destination.longitude,
            }
          }
        },
        'travelMode': 'DRIVE',
        'routingPreference': 'TRAFFIC_AWARE',
        'computeAlternativeRoutes': false,
        'routeModifiers': {
          'avoidTolls': false,
          'avoidHighways': false,
          'avoidFerries': false,
        },
        'languageCode': 'en-US',
        'units': 'METRIC',
      };
      
      // Add intermediates (waypoints) if they exist
      if (waypoints.isNotEmpty) {
        final intermediates = waypoints.map((wp) => {
          'location': {
            'latLng': {
              'latitude': wp.latitude,
              'longitude': wp.longitude,
            }
          }
        }).toList();
        requestBody['intermediates'] = intermediates;
      }

      // Temporarily change base URL for Routes API
      _dio.options.baseUrl = 'https://routes.googleapis.com';
      // Use a server-side API key for Routes API (no Android restrictions)
      _dio.options.headers['X-Goog-Api-Key'] = GoogleConstant.googleRoutesApiKey;
      _dio.options.headers['X-Goog-FieldMask'] = 'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline,routes.legs.steps.polyline.encodedPolyline,routes.legs.steps.startLocation,routes.legs.steps.endLocation,routes.legs.steps.navigationInstruction.instructions,routes.legs.steps.navigationInstruction.maneuver,routes.legs.steps.distanceMeters,routes.legs.steps.staticDuration,routes.legs.localizedValues,routes.optimizedIntermediateWaypointIndex';

      logD('🚀 Calling Google Routes API: POST https://routes.googleapis.com/directions/v2:computeRoutes');
      logD('📋 Request body: origin=${origin.latitude},${origin.longitude} destination=${destination.latitude},${destination.longitude}');
      
      final response = await _dio.post(
        '/directions/v2:computeRoutes?key=${GoogleConstant.googleRoutesApiKey}',
        data: requestBody,
      );
      
      logD('📊 Routes API Response Status: ${response.statusCode}');
      
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data;
        
        if (data['routes'] != null && data['routes'].isNotEmpty) {
          final routeCount = (data['routes'] as List).length;
          logD('✅ Successfully received $routeCount route(s) from Google Routes API');
          return _parseGoogleRoutesResponse(data);
        } else {
          logD('⚠️ Google Routes API returned no routes in response');
        }
      } else if (response.statusCode == 403) {
        final errorMessage = response.data?['error']?['message'] ?? 'Access denied';
        logE('🔒 Google Routes API 403 Forbidden: $errorMessage');
        logE('💡 To fix this issue:');
        logE('   1. Enable Routes API in Google Cloud Console');
        logE('   2. Ensure your API key has Routes API permissions');
        logE('   3. Verify billing is enabled (Routes API requires billing)');
        logE('   4. Check API key restrictions and IP allowlisting');
        throw Exception('Routes API access denied (403): $errorMessage. Please enable Routes API in Google Cloud Console and ensure billing is set up.');
      } else {
        logD('❌ Google Routes API returned unexpected status: ${response.statusCode}');
        if (response.data != null) {
          logD('Response data: ${response.data}');
          if (response.data is Map && response.data['error'] != null) {
            final error = response.data['error'];
            logE('API Error: ${error['message'] ?? 'Unknown error'}');
            if (error['details'] != null) {
              logE('Error details: ${error['details']}');
            }
          }
        }
      }
      throw Exception('Routes API returned non-200 status: ${response.statusCode}');
    } finally {
      // Reset back to original base URL for other calls
      _dio.options.baseUrl = 'https://maps.googleapis.com';
      _dio.options.headers.remove('X-Goog-Api-Key');
      _dio.options.headers.remove('X-Goog-FieldMask');
    }
  }

  /// Parse Google Routes API response into NavigationRoute
  NavigationRoute _parseGoogleRoutesResponse(Map<String, dynamic> data) {
    final route = data['routes'][0];
    final legs = route['legs'] as List? ?? [];
    
    // Try to get polyline from different possible locations
    List<NavigationLocation> polylinePoints = [];
    
    // First try to get overall route polyline
    if (route['polyline']?['encodedPolyline'] != null) {
      try {
        final polylineEncoded = route['polyline']['encodedPolyline'] as String;
        polylinePoints = _decodePolyline(polylineEncoded)
            .map((point) => NavigationLocation(lat: point.latitude, lng: point.longitude))
            .toList();
        logD('✅ Successfully decoded overall route polyline with ${polylinePoints.length} points');
      } catch (e) {
        logE('❌ Failed to decode overall route polyline: $e');
      }
    }
    
    // If overall polyline failed or is empty, try to collect from individual steps
    if (polylinePoints.isEmpty) {
      logD('🔄 Overall polyline empty, collecting from individual steps...');
      for (final leg in legs) {
        final steps = leg['steps'] as List? ?? [];
        for (final step in steps) {
          if (step['polyline']?['encodedPolyline'] != null) {
            try {
              final stepPolyline = step['polyline']['encodedPolyline'] as String;
              final stepPoints = _decodePolyline(stepPolyline)
                  .map((point) => NavigationLocation(lat: point.latitude, lng: point.longitude))
                  .toList();
              polylinePoints.addAll(stepPoints);
            } catch (e) {
              logE('❌ Failed to decode step polyline: $e');
            }
          }
        }
      }
      logD('✅ Collected ${polylinePoints.length} points from individual steps');
    }

    // Extract all steps from all legs with cumulative distance tracking
    final allSteps = <NavigationDirection>[];
    double totalDistanceMeters = 0;
    int totalDurationSeconds = 0;
    double cumulativeDistance = 0.0; // Track cumulative distance for route-based positioning

    // Get total distance and duration from route level
    if (route['distanceMeters'] != null) {
      totalDistanceMeters = (route['distanceMeters'] as num).toDouble();
    }
    
    if (route['duration'] != null) {
      final durationString = route['duration'] as String;
      // Parse duration string like "123s" to seconds
      final durationMatch = RegExp(r'(\d+)s').firstMatch(durationString);
      if (durationMatch != null) {
        totalDurationSeconds = int.parse(durationMatch.group(1)!);
      }
    }

    for (final leg in legs) {
      final steps = leg['steps'] as List? ?? [];
      for (final step in steps) {
        final navigationInstruction = step['navigationInstruction'];
        final instruction = navigationInstruction?['instructions'] ?? 'Continue';
        final maneuver = navigationInstruction?['maneuver'] ?? 'STRAIGHT';
        
        // Parse distance and duration from step
        double stepDistance = 0.0;
        int stepDuration = 0;
        
        if (step['distanceMeters'] != null) {
          stepDistance = (step['distanceMeters'] as num).toDouble();
        }
        
        if (step['staticDuration'] != null) {
          final durationString = step['staticDuration'] as String;
          final durationMatch = RegExp(r'(\d+)s').firstMatch(durationString);
          if (durationMatch != null) {
            stepDuration = int.parse(durationMatch.group(1)!);
          }
        }
        
        // Extract start and end locations
        final startLocation = step['startLocation']?['latLng'];
        final endLocation = step['endLocation']?['latLng'];
        
        // Create enhanced NavigationDirection with cumulative distance for route-based positioning
        allSteps.add(NavigationDirection(
          instruction: instruction,
          distance: cumulativeDistance, // Use cumulative distance instead of step distance
          duration: stepDuration,
          maneuver: _convertManeuverFromRoutes(maneuver),
          startLocation: startLocation != null 
              ? NavigationLocation(
                  lat: (startLocation['latitude'] as num).toDouble(),
                  lng: (startLocation['longitude'] as num).toDouble(),
                )
              : polylinePoints.isNotEmpty ? polylinePoints.first : NavigationLocation(lat: 0, lng: 0),
          endLocation: endLocation != null 
              ? NavigationLocation(
                  lat: (endLocation['latitude'] as num).toDouble(),
                  lng: (endLocation['longitude'] as num).toDouble(),
                )
              : polylinePoints.isNotEmpty ? polylinePoints.last : NavigationLocation(lat: 0, lng: 0),
        ));
        
        // Update cumulative distance for next instruction
        cumulativeDistance += stepDistance;
      }
    }

    // If no steps were found, generate basic directions
    if (allSteps.isEmpty && polylinePoints.isNotEmpty) {
      allSteps.add(NavigationDirection(
        instruction: 'Head towards your destination',
        distance: totalDistanceMeters,
        duration: totalDurationSeconds,
        maneuver: 'start',
        startLocation: polylinePoints.first,
        endLocation: polylinePoints.last,
      ));
    }

    logD('🗺️ Routes API parsed: ${polylinePoints.length} polyline points, ${allSteps.length} steps');

    return NavigationRoute(
      steps: allSteps,
      polylinePoints: polylinePoints,
      totalDistance: totalDistanceMeters,
      totalDuration: totalDurationSeconds,
      summary: 'Route via Google Routes API',
    );
  }

  /// Convert Routes API maneuver to our internal format
  String _convertManeuverFromRoutes(String routesManeuver) {
    switch (routesManeuver.toUpperCase()) {
      case 'TURN_LEFT':
        return 'turn-left';
      case 'TURN_RIGHT':
        return 'turn-right';
      case 'TURN_SLIGHT_LEFT':
        return 'turn-slight-left';
      case 'TURN_SLIGHT_RIGHT':
        return 'turn-slight-right';
      case 'TURN_SHARP_LEFT':
        return 'turn-sharp-left';
      case 'TURN_SHARP_RIGHT':
        return 'turn-sharp-right';
      case 'UTURN_LEFT':
      case 'UTURN_RIGHT':
        return 'uturn';
      case 'CONTINUE':
      case 'STRAIGHT':
        return 'straight';
      case 'RAMP_LEFT':
        return 'ramp-left';
      case 'RAMP_RIGHT':
        return 'ramp-right';
      case 'MERGE':
        return 'merge';
      case 'FORK_LEFT':
        return 'fork-left';
      case 'FORK_RIGHT':
        return 'fork-right';
      case 'ROUNDABOUT_LEFT':
      case 'ROUNDABOUT_RIGHT':
        return 'roundabout';
      default:
        return 'straight';
    }
  }

  /// Decode Google polyline string to list of points
  List<PointLatLng> _decodePolyline(String polyline) {
    return PolylinePoints().decodePolyline(polyline);
  }

  NavigationRoute _generateEnhancedFallbackRoute(
    Location origin,
    Location destination,
    List<Location> waypoints,
  ) {
    logD('🔄 Generating enhanced fallback route with ${waypoints.length} waypoints');
    
    final allPoints = [origin, ...waypoints, destination];
    final polylinePoints = <NavigationLocation>[];

    // Generate more realistic intermediate points between each pair of locations
    for (int i = 0; i < allPoints.length - 1; i++) {
      final start = allPoints[i];
      final end = allPoints[i + 1];
      
      final segmentDistance = _calculateDistanceBetweenPoints(
        start.latitude, start.longitude,
        end.latitude, end.longitude,
      );
      
      logD('📏 Segment $i: ${segmentDistance.toStringAsFixed(1)}m from ${start.latitude.toStringAsFixed(4)},${start.longitude.toStringAsFixed(4)} to ${end.latitude.toStringAsFixed(4)},${end.longitude.toStringAsFixed(4)}');

      // Add start point
      polylinePoints.add(NavigationLocation(lat: start.latitude, lng: start.longitude));

      // Generate more intermediate points for longer segments to prevent straight lines
      final intermediateCount = _calculateOptimalIntermediatePointCount(segmentDistance);
      final intermediatePoints = _generateIntermediatePoints(start, end, intermediateCount);
      polylinePoints.addAll(intermediatePoints);
      
      logD('   Added ${intermediatePoints.length} intermediate points for segment $i');
    }

    // Add final destination
    polylinePoints.add(NavigationLocation(
      lat: destination.latitude,
      lng: destination.longitude,
    ));

    final totalDistance = _calculateTotalDistance(polylinePoints);
    final totalDuration = _estimateDuration(totalDistance);
    final directions = _generateEnhancedDirections(allPoints);

    logD('✅ Enhanced fallback route generated: ${polylinePoints.length} points, ${totalDistance.toStringAsFixed(1)}m, ${totalDuration}s');

    return NavigationRoute(
      steps: directions,
      polylinePoints: polylinePoints,
      totalDistance: totalDistance,
      totalDuration: totalDuration,
      summary: 'Enhanced fallback route (${waypoints.length} stops, ${polylinePoints.length} points)',
    );
  }
  
  /// Calculate optimal number of intermediate points based on distance
  int _calculateOptimalIntermediatePointCount(double distanceMeters) {
    if (distanceMeters < 200) return 2;
    if (distanceMeters < 500) return 3;
    if (distanceMeters < 1000) return 5;
    if (distanceMeters < 2000) return 8;
    if (distanceMeters < 5000) return 12;
    return 15; // For very long segments
  }

  List<NavigationLocation> _generateIntermediatePoints(Location start, Location end, int count) {
    final points = <NavigationLocation>[];
    
    if (count <= 0) return points;
    
    final distance = _calculateDistanceBetweenPoints(
      start.latitude, start.longitude,
      end.latitude, end.longitude,
    );
    
    final bearing = _calculateBearing(
      start.latitude, start.longitude,
      end.latitude, end.longitude,
    );

    for (int i = 1; i <= count; i++) {
      final fraction = i / (count + 1);
      
      // Basic linear interpolation
      final lat = start.latitude + (end.latitude - start.latitude) * fraction;
      final lng = start.longitude + (end.longitude - start.longitude) * fraction;

      // Add realistic curve variation based on distance and segment
      double curveOffset = 0.0;
      
      // For longer distances, add more curve variation
      if (distance > 500) {
        // Create a sine wave curve with multiple peaks
        curveOffset = math.sin(fraction * math.pi * 2) * 0.002; // 2 curves per segment
        
        // Add smaller random variations for realism
        final randomOffset = (math.sin(fraction * 13.7) * 0.0005); // High frequency variation
        curveOffset += randomOffset;
      } else {
        // For shorter distances, use gentler curves
        curveOffset = math.sin(fraction * math.pi) * 0.001;
      }
      
      // Apply curve perpendicular to the main bearing
      final perpBearing = (bearing + 90) * (math.pi / 180);
      final latOffset = curveOffset * math.cos(perpBearing);
      final lngOffset = curveOffset * math.sin(perpBearing);
      
      points.add(NavigationLocation(
        lat: lat + latOffset,
        lng: lng + lngOffset,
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
        instruction: 'Continue $direction towards Stop $i (${_formatDistance(distance)})',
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
}