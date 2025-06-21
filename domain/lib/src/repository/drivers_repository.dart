import 'package:data/data.dart';
import 'package:domain/domain.dart';

abstract class DriversRepository {
  Future<PagedList<Driver>> fetchDrivers(
      int? schoolId, String? searchText, int page, int perPage);


  Future<void> addDriver(int? schoolId, Driver driver);

  Future<Driver> getDriver(int driverId);

  Future<void> updateDriver(int? schoolId, Driver driver);

  Future<void> deleteDriver(int driverId);

  Future<PagedList<Trip>> fetchCurrentDriverTrips(
      List<Status> filterStatus, int page, int perPage);

  Future<PagedList<RideDetail>> fetchAllTripForDriver(
      int? driverId, List<Status>? filterStatus, int page, int perPage);

}
