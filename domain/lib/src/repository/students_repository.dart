import 'package:data/data.dart';
import 'package:domain/domain.dart';

abstract class StudentsRepository {
  Future<PagedList<StudentInfo>> fetchStudents(
      int? schoolId, String? searchText, int page, int perPage);

  Future<void> addStudent(int? schoolId, StudentInfo student);

  Future<StudentInfo> getStudent(int? schoolId, int studentId);

  Future<void> updateStudent(int? schoolId, StudentInfo student);

  Future<void> deleteStudent(int? schoolId, int studentId);

  Future<PagedList<Grade>> fetchGrades(
      int? schoolId, String? scheduleId, int page, int perPage);

  Future<List<Child>> fetchParentChild(List<Status> status, int page, int perPage);

  Future<bool> submitAbsenceNotification(Absence notification);

  Future<List<DateTime>> getMarkedDates(int studentId, DateTime month);

}
