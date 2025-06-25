

import 'package:domain/domain.dart';
import 'package:domain/src/entity/routes/routes.dart';

abstract class RoutesRepository {
  Future<PagedList<Routes>> fetchRoutes(
      int? schoolId, String? searchText, int page, int perPage);

  Future<String> autoGenerate(int? schoolId);

  Future<String> autoAssignStudents(int? schoolId);

  Future<Routes> getRoute(int routeId);

  Future<void> updateRoute(int routeId);

  Future<void> deleteRoute(int routeId);
}