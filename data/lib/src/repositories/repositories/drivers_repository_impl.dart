import 'package:data/data.dart';
import 'package:data/src/repositories/model/base_data/data_response.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Injectable(as: DriversRepository)
class DriversRepositoryImpl with LogMixin implements DriversRepository {
  DriversRepositoryImpl(
    this._appApiService,
  );

  final AppApiService _appApiService;

  @override
  Future<PagedList<Driver>> fetchDrivers(
      int? schoolId, String? searchText, int page, int perPage) async {
    final output = await _appApiService.fetchAllDrivers(
        schoolId, searchText, page, perPage);
    return PagedList(
        data: output.data ?? [],
        nextPage: output.meta?.nextPage,
        previousPage: output.meta?.prevPage,
        currentPage: output.meta?.currentPage,
        totalPages: output.meta?.totalPages,
        totalCount: output.meta?.totalCount);
  }

  @override
  Future<void> addDriver(int? schoolId, Driver driver) async {
    await _appApiService.addDriver(schoolId, driver);
  }

  @override
  Future<void> deleteDriver(int driverId) async {
    await _appApiService.deleteDriver(driverId);
  }

  @override
  Future<Driver> getDriver(int driverId) async {
    final response = await _appApiService.fetchDriver(driverId);
    return response.data ?? Driver();
  }

  @override
  Future<void> updateDriver(int driverId) async {
    await _appApiService.updateDriver(driverId);
  }

  @override
  Future<PagedList<RideDetail>> fetchAllTripForDriver(
      int? driverId, String? filterStatus, int page, int perPage) async {
    final output = await _appApiService.fetchAllTripForDriver(
        driverId, filterStatus, page, perPage);
    return PagedList(
        data: output.data ?? [],
        nextPage: output.meta?.nextPage,
        previousPage: output.meta?.prevPage,
        currentPage: output.meta?.currentPage,
        totalPages: output.meta?.totalPages,
        totalCount: output.meta?.totalCount);
  }

  @override
  Future<PagedList<Driver>> fetchCurrentDriverTrips(
      int? schoolId, String? filterStatus, int page, int perPage) async {
    final output = await _appApiService.fetchCurrentDriverTrips(
        schoolId, filterStatus, page, perPage);
    return PagedList(
        data: output.data ?? [],
        nextPage: output.meta?.nextPage,
        previousPage: output.meta?.prevPage,
        currentPage: output.meta?.currentPage,
        totalPages: output.meta?.totalPages,
        totalCount: output.meta?.totalCount);
  }
}
