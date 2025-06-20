import 'package:data/data.dart';
import 'package:domain/domain.dart';

abstract class TripsRepository {
  Future<PagedList<Trip>> fetchRides(int? schoolId, Status? status, int? routeId, int? vehicleId, int page, int perPage);

  Future<void> addRide(int? schoolId, Trip student);

  Future<RideDetail> getRide(int rideId);

  Future<void> deleteRide(int rideId);

  Future<RideRoutes> fetchStops(int rideId);

  Future<void> startTrip(int tripId, Location startLocation);

  Future<void> endTrip(int tripId, Location endLocation);

  Future<void> markAbsentStudentsForDay(List<int> studentIds);

}