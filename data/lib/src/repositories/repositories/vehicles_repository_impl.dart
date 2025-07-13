import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';
import 'package:file_selector/file_selector.dart';

@Injectable(as: VehiclesRepository)
class VehiclesRepositoryImpl with LogMixin implements VehiclesRepository {
  VehiclesRepositoryImpl(
    this._appApiService,
  );

  final AppApiService _appApiService;

  @override
  Future<PagedList<Vehicle>> fetchVehicles(
      int? schoolId, String? searchText,  bool withoutRoute, bool withDriverAttendee, int page, int perPage) async {
    final output = await _appApiService.fetchAllVehicles(
        schoolId, searchText,withoutRoute, withDriverAttendee, page, perPage);
    return PagedList(
        data: output.data ?? [],
        nextPage: output.meta?.nextPage,
        previousPage: output.meta?.prevPage,
        currentPage: output.meta?.currentPage,
        totalPages: output.meta?.totalPages,
        totalCount: output.meta?.totalCount);
  }

  @override
  Future<Vehicle> addVehicle({
    required int? schoolId,
    required Vehicle vehicle,
    List<XFile>? documents,
    Function(int, int)? onProgress,
  }) async {
    final response = await _appApiService.addVehicle(
      schoolId: schoolId,
      vehicle: vehicle,
      documents: documents,
      onProgress: onProgress,
    );
    return response.data ?? Vehicle();
  }

  @override
  Future<Vehicle> getVehicle(int vehicleId) async {
    final response = await _appApiService.fetchVehicle(vehicleId);
    return response.data ?? Vehicle();
  }

  @override
  Future<void> updateVehicle(Vehicle vehicle) async {
    await _appApiService.updateVehicle(vehicle);
  }

  @override
  Future<void> deleteVehicle(int vehicleId) async {
    await _appApiService.deleteVehicle(vehicleId);
  }
}
