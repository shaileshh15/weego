import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:shared/shared.dart';

part 'student_info.freezed.dart';

part 'student_info.g.dart';

@freezed
// @JsonSerializable(explicitToJson: true)
sealed class StudentInfo with _$StudentInfo {
  const factory StudentInfo({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'first_name') @Default('') String firstName,
    @JsonKey(name: 'last_name') @Default('') String lastName,
    @JsonKey(name: 'full_name') @Default('') String fullName,
    @JsonKey(name: 'age') @Default(0) int age,
    @JsonKey(name: 'date_of_birth') @Default('') String dateOfBirth,
    @JsonKey(name: 'grade_section_label') @Default('') String grade,
    @JsonKey(name: 'grade_section_id') int? gradeId,
    @JsonKey(name: 'roll_number') @Default('') String rollNumber,
    @JsonKey(name: 'admission_number') @Default('') String admissionNumber,
    @JsonKey(name: 'gender') @Default(Gender.empty) Gender gender,
    @JsonKey(name: 'parents') @Default([]) List<Parents?> parents,
    @JsonKey(name: 'address') Address? address,
    @JsonKey(name: 'stop') Stop? stop,
    @JsonKey(name: 'latitude') String? latitude,
    @JsonKey(name: 'longitude') String? longitude,
    @JsonKey(name: 'isPickup') bool? isPickedUp,
    @JsonKey(name: 'profile_image') String? profileImage,
    @JsonKey(name: 'first_parent') Parents? firstParent,
    @JsonKey(name: 'route') StudentRoute? studentRoute,
    @JsonKey(name: 'grade_section') Grade? gradeSection,
    DateTime? createdAt,
  }) = _StudentInfo;

  factory StudentInfo.fromJson(Map<String, Object?> json) =>
      _$StudentInfoFromJson(json);

  static const empty = StudentInfo();
}

extension StudentInfoExtension on StudentInfo {
  // Custom toJson with condition
  Map<String, dynamic> toFilteredJson({bool ignoreId = false}) {
    final data = toJson();
    if (ignoreId) {
      final updatedParents =
          parents.map((item) => item?.toFilteredJson(ignoreId: true)).toList();
      data['parents'] = updatedParents;
      final updatedAddress = address?.toFilteredJson(ignoreId: true);
      data['address'] = updatedAddress;
      data.remove('id');
    }
    return data;
  }

  DateTime getBirthDate() {
    return dateOfBirth.parseDate('yyyy-MM-dd');
  }

  /// Extracts first name and last name from the full name string
  /// Returns a new StudentInfo object with updated name fields
  StudentInfo extractNamesFromFullName() {
    if (fullName.isEmpty) return this;

    final nameParts = fullName.trim().split(' ');
    if (nameParts.isEmpty) return this;

    final extractedFirstName = nameParts.first;
    final extractedLastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    return copyWith(
      firstName: extractedFirstName,
      lastName: extractedLastName,
    );
  }
// int age() {
//   final dob = getBirthDate();
//   DateTime currentDate = DateTime.now();
//   int age = currentDate.year - dob.year;
//   int month1 = currentDate.month;
//   int month2 = dob.month;
//   if (month2 > month1) {
//     age--;
//   } else if (month1 == month2) {
//     int day1 = currentDate.day;
//     int day2 = dob.day;
//     if (day2 > day1) {
//       age--;
//     }
//   }
//   return age;
//   // final year = today.year - dob.year;
//   // final mth = today.month - dob.month;
//   // final days = today.day - dob.day;
//   // if(mth < 0){
//   //   /// negative month means it's still upcoming
//   //   print('you buns is ${year-1}');
//   //   print('turning $year in ${mth.abs()} months and $days days');
//   // }
//   // else {
//   //   print('your next bday is ${12-mth}months and ${28 -days} days away');
//   // }
// }
}
//
// @freezed
// class Stop with _$Stop {
//   const factory Stop({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'latitude') @Default('') String latitude,
//     @JsonKey(name: 'longitude') @Default('') String longitude,
//   }) = _Stop;
//
//   factory Stop.fromJson(Map<String, Object?> json) => _$StopFromJson(json);
// }

@freezed
sealed class Address with _$Address {
  const factory Address({
    @JsonKey(name: 'address_line_1') @Default('') String addressLine1,
    @JsonKey(name: 'address_line_2') @Default('') String addressLine2,
    @JsonKey(name: 'area') @Default('') String area,
    @JsonKey(name: 'state') @Default('') String state,
    @JsonKey(name: 'country') @Default('') String country,
    @JsonKey(name: 'landmark') @Default('') String landmark,
    @JsonKey(name: 'city') @Default('') String city,
    @JsonKey(name: 'pin_code') @Default('') String pinCode,
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'full_address') @Default('') String fullAddress,
  }) = _Address;

  factory Address.fromJson(Map<String, Object?> json) =>
      _$AddressFromJson(json);
}
extension AddressExtension on Address {
  // Custom toJson with condition
  Map<String, dynamic> toFilteredJson({bool ignoreId = false}) {
    final data = toJson();
    if (ignoreId) {
      data.remove('id'); // Remove sensitive field based on condition
    }
    return data;
  }
}

@freezed
sealed class Parents with _$Parents {
  const factory Parents({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'full_name') @Default('') String fullName,
    @JsonKey(name: 'first_name') @Default('') String firstName,
    @JsonKey(name: 'last_name') @Default('') String lastName,
    @JsonKey(name: 'email') @Default('') String email,
    @JsonKey(name: 'phone_number') @Default('') String phoneNumber,
    @JsonKey(name: 'relationship')
    @Default(Relationship.empty)
    Relationship relationship,
    @Default("Guardian") String guardianLabel,
    @Default(true) bool iOptional,
  }) = _Parents;

  factory Parents.fromJson(Map<String, Object?> json) =>
      _$ParentsFromJson(json);
}

extension ParentsExtension on Parents {
  // Custom toJson with condition
  Map<String, dynamic> toFilteredJson({bool ignoreId = false}) {
    final data = toJson();
    if (ignoreId) {
      data.remove('id'); // Remove sensitive field based on condition
    }
    return data;
  }

  Parents extractNamesFromFullName() {
    if (fullName.isEmpty) return this;
    print('fullName: $fullName');
    final nameParts = fullName.trim().split(' ');
    if (nameParts.isEmpty) return this;

    final extractedFirstName = nameParts.first;
    final extractedLastName =
        nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';
    print('firstName: $extractedFirstName lastName: $extractedLastName');
    return copyWith(
      firstName: extractedFirstName,
      lastName: extractedLastName,
    );
  }
}

enum Relationship {
  @JsonValue("father")
  father,
  @JsonValue("mother")
  mother,
  @JsonValue("guardian")
  guardian,
  @JsonValue("")
  empty

  // const Relationship(this.serverValue);
  //
  // final String serverValue;
}

// enum Gender {
//   @JsonValue("male")
//   male,
//   @JsonValue("father")
//   female,
//   @JsonValue("unknown")
//   unknown
// }

// @freezed
// class FirstParent with _$FirstParent {
//   const factory FirstParent({
//     @JsonKey(name: 'full_name') @Default('') String fullName,
//     @JsonKey(name: 'email') @Default('') String email,
//     @JsonKey(name: 'phone_number') @Default('') String phoneNumber,
//   }) = _FirstParent;
//
//   factory FirstParent.fromJson(Map<String, Object?> json) =>
//       _$FirstParentFromJson(json);
// }

@freezed
sealed class StudentRoute with _$StudentRoute {
  const factory StudentRoute({
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'total_duration_text') @Default('') String totalDurationText,
    @JsonKey(name: 'total_distance_text') @Default('') String totalDistanceText,
    @JsonKey(name: 'depot_latitude') @Default('0.0') String routeStartLatitude,
    @JsonKey(name: 'depot_longitude')
    @Default('0.0')
    String routeStartLongitude,
  }) = _StudentRoute;

  factory StudentRoute.fromJson(Map<String, Object?> json) =>
      _$StudentRouteFromJson(json);
}


