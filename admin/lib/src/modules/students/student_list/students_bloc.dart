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
class StudentsBloc extends Bloc<StudentsEvent, StudentsState> {
  StudentsBloc(this._getStudentsUseCase, this._roleUseCase, this._deleteStudentUseCase)
      : super(const StudentsState.initial()) {
    exceptionMessageMapper = const ExceptionMessageMapper();
    on<StudentsEvent>((event, emit) async {
      await event.map(
        started: (e) async => _initial(e, emit),
        getStudents: (e) async => _fetchAllStudents(e, emit),
        deleteStudent: (e) async => _deleteStudent(e, emit),
      );
    });
  }

  final GetStudentsUseCase _getStudentsUseCase;
  final UserRoleUseCase _roleUseCase;
  final DeleteStudentUseCase _deleteStudentUseCase;
  late final ExceptionMessageMapper exceptionMessageMapper;
  Iterable<StudentInfo> query = [];

  // final int? schoolId;

  UserRole _userRole() {
    return _roleUseCase.execute(UserRoleInput()).role;
  }

  int? getSchoolId() {
    switch (_userRole()) {
      case UserRole.admin:
        return 2;
      case UserRole.schoolAdmin:
        return null;
    }
  }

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
        schoolId: getSchoolId(),
        search: e.searchQuery,
        page: int.tryParse(e.pageToken ?? "1") ?? 1,
        perPage: e.pageSize));
    query = response.students;
    var resultSet = query.take(e.pageSize + 1).toList();
    if (resultSet.isNotEmpty) {
      emit(_Loaded(PaginatedList(
          items: resultSet, nextPageToken: response.nextPageToken)));
    } else {
      emit(StudentsState.empty(getSchoolId()));
    }
  }

  _initial(_Started e, Emitter<StudentsState> emit) {}

  _deleteStudent(_DeleteStudents e, Emitter<StudentsState> emit) async {
    return runBlocCatching(action: () async {
      await _deleteStudentUseCase.execute(
          DeleteStudentInput(schoolId: getSchoolId(), studentId: e.studentId));
    }, doOnError: (e) async {
      emit(StudentsState.error(exceptionMessageMapper.map(e)));
    });
  }
}
