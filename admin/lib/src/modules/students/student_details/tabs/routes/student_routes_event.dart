part of 'student_routes_bloc.dart';

@freezed
sealed class StudentRoutesEvent with _$StudentRoutesEvent {
  const factory StudentRoutesEvent.fetchStudentRoutes(int routeId) = _fetchStudentRoutes;
}
