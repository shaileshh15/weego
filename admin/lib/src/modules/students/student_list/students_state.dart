part of 'students_bloc.dart';

@freezed
sealed class StudentsState with _$StudentsState {
 const factory StudentsState({
     @Default(StudentBlocStatus.initial) StudentBlocStatus status,
      PaginatedList<StudentInfo>? students,
     int? schoolId,
     String? errorMessage,
   }) = _StudentsState;
 }

 enum StudentBlocStatus {
   initial,
   loading,
   loaded,
   empty,
   error,
 }
