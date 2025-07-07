import 'package:data/data.dart';
import 'package:data/src/repositories/model/base_data/data_response.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Injectable(as: StudentsRepository)
class StudentsRepositoryImpl with LogMixin implements StudentsRepository {
  StudentsRepositoryImpl(
    this._appApiService,
  );

  final AppApiService _appApiService;

  @override
  Future<PagedList<StudentInfo>> fetchStudents(
      int? schoolId, String? searchText, int page, int perPage) async {
    final output = await _appApiService.fetchAllStudents(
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
  Future<void> addStudent(int? schoolId, StudentInfo student) async {
    await _appApiService.addStudent(schoolId, student);
  }

  @override
  Future<StudentInfo> getStudent(int? schoolId, int studentId) async {
    final response = await _appApiService.fetchStudent(studentId);
    return response.data ?? StudentInfo.empty;
  }

  @override
  Future<void> updateStudent(int? schoolId, StudentInfo student) async {
    await _appApiService.updateStudent(schoolId, student);
  }

  @override
  Future<void> deleteStudent(int? schoolId, int studentId) async {
    await _appApiService.deleteStudent(studentId);
  }

  // @override
  // Future<DataListResponse<Grade>> fetchGrades(int? schoolId) async {
  //   return await _appApiService.fetchAllGrades(schoolId);
  // }

  Future<PagedList<Grade>> fetchGrades(
      int? schoolId, String? scheduleId, int page, int perPage) async {
    final output = await _appApiService.fetchAllGrades(
        schoolId, scheduleId, page, perPage);
    return PagedList(
        data: output.data ?? [],
        nextPage: output.meta?.nextPage,
        previousPage: output.meta?.prevPage,
        currentPage: output.meta?.currentPage,
        totalPages: output.meta?.totalPages,
        totalCount: output.meta?.totalCount);
  }

  @override
  Future<List<Child>> fetchParentChild(List<Status> status, int page, int perPage) async {
    final output = await _appApiService.fetchParentChild(status, page, perPage);
    return output.data ?? [];
  }

  @override
  Future<List<Child>> fetchStudentTrips(List<Status> status, int page, int perPage) async {
    final output = await _appApiService.fetchParentChild(status, page, perPage);
    return output.data ?? [];
  }


  @override
  Future<bool> submitAbsenceNotification(Absence notification) async {
    try {
      final response = await _appApiService.submitAbsence(notification.studentId);
      return response.success ?? false;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<DateTime>> getMarkedDates(int studentId, DateTime month) async {
    // try {
    //   final response = await _appApiService.get(
    //     '/students/$studentId/absence/dates',
    //     queryParameters: {
    //       'month': month.month,
    //       'year': month.year,
    //     },
    //   );
    //
    //   final List<dynamic> dates = response['dates'] ?? [];
    //   return dates.map((date) => DateTime.parse(date)).toList();
    // } catch (e) {
    //   rethrow;
    // }
    return Future.value([]);
  }

}
