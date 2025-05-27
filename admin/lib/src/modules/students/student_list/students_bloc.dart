import 'dart:collection';

import 'package:bloc/bloc.dart';
import 'package:darq/darq.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'students_event.dart';

part 'students_state.dart';

part 'students_bloc.freezed.dart';

@Injectable()
class StudentsBloc extends Bloc<StudentsEvent, StudentsState> with LogMixin {
  StudentsBloc(this._getStudentsUseCase, this._roleUseCase,
      this._deleteStudentUseCase, this._autoAssignStudentsUseCase)
      : super(const StudentsState()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<StudentsEvent>((event, emit) async {
      await event.map(
        started: (e) async => _initial(e, emit),
        getStudents: (e) async => _fetchAllStudents(e, emit),
        deleteStudent: (e) async => _deleteStudent(e, emit),
        assignAutoRoute: (e) async => _assignAutoRoute(e, emit),
      );
    });
  }

  final AutoAssignStudentsUseCase _autoAssignStudentsUseCase;
  final GetStudentsUseCase _getStudentsUseCase;
  final UserRoleUseCase _roleUseCase;
  final DeleteStudentUseCase _deleteStudentUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;
  Iterable<StudentInfo> query = [];

  _fetchAllStudents(_GetStudents e, Emitter<StudentsState> emit) async {
    // switch (e.sortBy) {
    //   case "createdAt":
    //     // query = sortDescending
    //     //     ? query.orderByDescending(
    //     //         (element) => element.createdAt.millisecondsSinceEpoch)
    //     //     : query.orderBy(
    //     //         (element) => element.createdAt.millisecondsSinceEpoch);
    //     break;
    //
    //   // case "number":
    //   //   query = sortDescending
    //   //       ? query.orderByDescending((element) => element.number)
    //   //       : query.orderBy((element) => element.number);
    //   //   break;
    //
    //   case "Student_Name":
    //     query = e.sortDescending
    //         ? query.orderByDescending((element) => element.fullName)
    //         : query.orderBy((element) => element.fullName);
    //     break;
    //
    //   // case "authorGender":
    //   //   query = sortDescending
    //   //       ? query.orderByDescending((element) => element.authorGender.name)
    //   //       : query.orderBy((element) => element.authorGender.name);
    //   //   break;
    // }

    final response = await _getStudentsUseCase.execute(GetStudentsInput(
        schoolId: getSchoolId(_roleUseCase),
        search: e.searchQuery,
        page: int.tryParse(e.pageToken ?? "1") ?? 1,
        perPage: e.pageSize));
    query = response.students;
    var resultSet = query.take(e.pageSize + 1).toList();
    if (resultSet.isNotEmpty) {
      logD(resultSet.toString());
      emit(state.copyWith(status: StudentBlocStatus.loaded,
          students:
          PaginatedList(
              items: resultSet, nextPageToken: response.nextPageToken),
          schoolId: getSchoolId(_roleUseCase)));
    } else {
      emit(state.copyWith(status: StudentBlocStatus.empty, schoolId: getSchoolId(_roleUseCase)));
    }
  }

  _initial(_Started e, Emitter<StudentsState> emit) {}

  _deleteStudent(_DeleteStudents e, Emitter<StudentsState> emit) async {
    return runBlocCatching(action: () async {
      await _deleteStudentUseCase.execute(DeleteStudentInput(
          schoolId: getSchoolId(_roleUseCase), studentId: e.studentId));
    }, doOnError: (e) async {
      emit(state.copyWith(status: StudentBlocStatus.error, errorMessage: exceptionMessageMapper.map(e)));
    });
  }

  _assignAutoRoute(e, Emitter<StudentsState> emit) {
    return runBlocCatching(action: () async {
      final response =
          await _autoAssignStudentsUseCase.execute(AutoAssignStudentsInput(
        schoolId: getSchoolId(_roleUseCase),
      ));
    }, doOnError: (e) async {
      logE("Error : - ${exceptionMessageMapper.map(e)}");
      emit(state.copyWith(status: StudentBlocStatus.error, errorMessage: exceptionMessageMapper.map(e)));
    });
  }
}
