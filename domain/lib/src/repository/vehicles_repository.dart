

import 'package:data/data.dart';
import 'package:domain/domain.dart';

abstract class VehiclesRepository {


  Future<PagedList<Vehicle>> fetchVehicles(int? schoolId, String? searchText, bool withoutRoute, bool withDriverAttendee, int page, int perPage);

  Future<void> addVehicle(int? schoolId, Vehicle vehicle);

  Future<Vehicle> getVehicle(int vehicleId);

  Future<void> updateVehicle(Vehicle vehicle);

  Future<void> deleteVehicle(int vehicleId);
}