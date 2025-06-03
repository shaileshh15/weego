part of 'students_bloc.dart';

@freezed
sealed class StudentsEvent with _$StudentsEvent {
  const factory StudentsEvent.started() = _Started;

  const factory StudentsEvent.getStudents(
      int pageSize,
      String? pageToken,
      String? searchQuery,
      String? sortBy,
      bool sortDescending) = _GetStudents;

  const factory StudentsEvent.deleteStudent(
     int studentId) = _DeleteStudents;

  const factory StudentsEvent.assignAutoRoute() = _AssignAutoRoute;
}
