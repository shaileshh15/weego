import 'dart:collection';

import 'package:admin/src/modules/students/student_list/students_bloc.dart';
import 'package:darq/darq.dart';
import 'package:domain/domain.dart';
import 'package:faker/faker.dart';
import 'package:flutter/material.dart';

class Student {
  final int id;
  String studentName;
  String parentMobileNo;
  String parentName;
  String area;
  DateTime createdAt;
  bool isEnabled;
  int number;
  Gender authorGender;

  Student({
    required this.id,
    required this.studentName,
    required this.parentMobileNo,
    required this.parentName,
    required this.area,
    required this.createdAt,
    required this.isEnabled,
    required this.number,
    required this.authorGender,
  });

  static final Faker _faker = Faker();
  factory Student.random({required int id}) {
    return Student(
        id: id,
        studentName: _faker.person.name(),
        parentMobileNo: _faker.lorem.sentences(10).join(". "),
        parentName: _faker.lorem.sentences(10).join(". "),
        area: _faker.lorem.sentences(10).join(". "),
        createdAt: _faker.date.dateTime(minYear: 2024, maxYear: 2025),
        isEnabled: _faker.randomGenerator.boolean(),
        number: faker.randomGenerator.integer(9999),
        authorGender: Gender.values[_faker.randomGenerator.integer(3)], );
  }

  @override
  int get hashCode => id.hashCode;

  @override
  bool operator ==(Object other) => other is Student ? other.id == id : false;

  @override
  String toString() =>
      "Post(id: $id, author: $studentName, content: ${parentMobileNo.length > 50 ? parentMobileNo.substring(0, 50) + '...' : parentMobileNo}, createdAt: $createdAt, isEnabled: $isEnabled, number: $number, authorGender: $authorGender)";
}

// enum Gender {
//   male("Male"),
//   female("Female"),
//   unspecified("Unspecified");
//
//   const Gender(this.name);
//
//   final String name;
// }

class PostsRepository {
  PostsRepository._();

  static final List<StudentInfo> _backend = [];

  // static void generate(int count) {
  //   //_backend.clear();
  //   //_backend.addAll(List.generate(count, (index) => StudentInfo.random(id: index)));
  // }

  static Future<PaginatedList<StudentInfo>> getPosts(
      {
        required int pageSize,
        required String? pageToken,
        bool? status,
        Gender? gender,
        DateTimeRange? between,
        String? authorName,
        String? searchQuery,
        String? sortBy,
        bool sortDescending = false}) async {
    await Future.delayed(const Duration(seconds: 1));

    // Decode page token
    int nextId = pageToken == null ? 0 : int.tryParse(pageToken) ?? 1;

    Iterable<StudentInfo> query = _backend;

    if (sortBy == null) {
      query = query.orderBy((element) => element.id);
    } else {
      switch (sortBy) {
        case "createdAt":
          // query = sortDescending
          //     ? query.orderByDescending(
          //         (element) => element.createdAt.millisecondsSinceEpoch)
          //     : query.orderBy(
          //         (element) => element.createdAt.millisecondsSinceEpoch);
          break;

        // case "number":
        //   query = sortDescending
        //       ? query.orderByDescending((element) => element.number)
        //       : query.orderBy((element) => element.number);
        //   break;

        // case "author":
        //   query = sortDescending
        //       ? query.orderByDescending((element) => element.studentName)
        //       : query.orderBy((element) => element.studentName);
        //   break;

        // case "authorGender":
        //   query = sortDescending
        //       ? query.orderByDescending((element) => element.authorGender.name)
        //       : query.orderBy((element) => element.authorGender.name);
        //   break;
      }
    }

    query = query.where((element) => element.id >= nextId);
    // if (status != null) {
    //   query = query.where((element) => element.isEnabled == status);
    // }
    //
    // if (gender != null) {
    //   query = query.where((element) => element.authorGender == gender);
    // }

    // if (between != null) {
    //   query = query.where((element) =>
    //   between.start.isBefore(element.createdAt) &&
    //       between.end.isAfter(element.createdAt));
    // }

    if (authorName != null) {
      query = query.where((element) =>
          element.fullName.toLowerCase().contains(authorName.toLowerCase()));
    }

    if (searchQuery != null) {
      // searchQuery = searchQuery.toLowerCase();
      // query = query.where((element) =>
      // element.fullName.toLowerCase().startsWith(searchQuery!) ||
      //     element.parents?.first.phoneNumber.contains(searchQuery));
    }

    var resultSet = query.take(pageSize + 1).toList();
    String? nextPageToken;
    // if (resultSet.length == pageSize + 1) {
    //   Student lastPost = resultSet.removeLast();
    //   nextPageToken = lastPost.id.toString();
    // }

    return PaginatedList(items: resultSet, nextPageToken: nextPageToken);
  }
}
