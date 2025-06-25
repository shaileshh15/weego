import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:domain/src/entity/routes/routes.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Injectable(as: RoutesRepository)
class RoutesRepositoryImpl with LogMixin implements RoutesRepository {
  final AppApiService _appApiService;

  RoutesRepositoryImpl(this._appApiService);

  @override
  Future<String> autoAssignStudents(int? schoolId) async {
    final response = await _appApiService.autAssignRoutesToStudents(schoolId);
    return response.message ?? "";
  }

  @override
  Future<String> autoGenerate(int? schoolId) async {
    final response = await _appApiService.autoGenerateRoutes(schoolId);
    return response.message ?? "";
  }

  @override
  Future<void> deleteRoute(int routeId) async {
    await _appApiService.deleteRoute(routeId);
  }

  @override
  Future<PagedList<Routes>> fetchRoutes(
      int? schoolId, String? searchText, int page, int perPage) async {
    final output = await _appApiService.fetchAllRoutes(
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
  Future<Routes> getRoute(int routeId) async {
    final response = await _appApiService.fetchRoute(routeId);
    return response.data ?? Routes();
  }

  @override
  Future<void> updateRoute(int routeId) async {
    await _appApiService.updateRoute(routeId);
  }
}
