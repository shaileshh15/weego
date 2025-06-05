import 'package:data/data.dart';
import 'package:domain/domain.dart';

abstract class RidesRepository {
  Future<PagedList<Ride>> fetchRides(int? schoolId, Status? status, int? routeId, int? vehicleId, int page, int perPage);

  Future<void> addRide(int? schoolId, Ride student);

  Future<RideDetail> getRide(int rideId);

  Future<void> deleteRide(int rideId);

  Future<RideRoutes> fetchStops(int rideId);

  Future<void> markAbsentStudentsForDay(List<int> studentIds);

}