part of 'students_bloc.dart';

@freezed
sealed class StudentsState with _$StudentsState {
 const factory StudentsState({
     @Default(BlocStatus.initial) BlocStatus status,
      PaginatedList<StudentInfo>? students,
     int? schoolId,
     String? errorMessage,
   }) = _StudentsState;
 }

 enum BlocStatus {
   initial,
   loading,
   loaded,
   empty,
   error,
 }
