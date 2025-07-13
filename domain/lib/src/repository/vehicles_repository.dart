

import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:file_selector/file_selector.dart';

abstract class VehiclesRepository {


  Future<PagedList<Vehicle>> fetchVehicles(int? schoolId, String? searchText, bool withoutRoute, bool withDriverAttendee, int page, int perPage);

  Future<Vehicle> addVehicle({
    required int? schoolId,
    required Vehicle vehicle,
    List<XFile>? documents,
    Function(int, int)? onProgress,
  });

  Future<Vehicle> getVehicle(int vehicleId);

  Future<void> updateVehicle(Vehicle vehicle);

  Future<void> deleteVehicle(int vehicleId);
}