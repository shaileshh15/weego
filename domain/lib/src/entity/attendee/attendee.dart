import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'attendee.freezed.dart';

part 'attendee.g.dart';

@freezed
sealed class Attendee with _$Attendee {
  const factory Attendee({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'full_name') @Default('') String fullName,
    @JsonKey(name: 'first_name') @Default('') String firstName,
    @JsonKey(name: 'last_name') @Default('') String lastName,
    @JsonKey(name: 'email') @Default('') String email,
    @JsonKey(name: 'phone_number') @Default('') String phoneNumber,
    @JsonKey(name: 'date_of_birth') DateTime? dateOfBirth,
    @JsonKey(name: 'age') @Default(0) int age,
    @JsonKey(name: 'aadhar_number') @Default('') String aadharNumber,
    @JsonKey(name: 'pan_number') @Default('') String panNumber,
    @JsonKey(name: 'emergency_contact_name')
    @Default('')
    String emergencyContactName,
    @JsonKey(name: 'emergency_contact_phone_number')
    @Default('')
    String emergencyContactPhoneNumber,
    @JsonKey(name: 'address') @Default(Address()) Address? address,
  }) = _Attendee;

  factory Attendee.fromJson(Map<String, Object?> json) =>
      _$AttendeeFromJson(json);
}


extension AttendeeExtension on Attendee {
  // Custom toJson with condition
  Map<String, dynamic> toFilteredJson({bool ignoreId = false}) {
    final data = toJson();
    if (ignoreId) {
      print(data);
      final updatedAddress = address?.toFilteredJson(ignoreId: true);
      data['address'] = updatedAddress;
      data.remove('id');
    }
    return data;
  }

  Attendee extractNamesFromFullName() {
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
}

// @freezed
// class Attendee with _$Attendee {
//   const factory Attendee({
//     @JsonKey(name: 'id') @Default(0) int id,
//     @JsonKey(name: 'full_name') @Default('') String fullName,
//     @JsonKey(name: 'email') @Default('') String email,
//     @JsonKey(name: 'phone_number') @Default('') String phoneNumber,
//     @JsonKey(name: 'date_of_birth') @Default('') String dateOfBirth,
//     @JsonKey(name: 'aadhar_number') @Default('') String aadharNumber,
//     @JsonKey(name: 'pan_number') @Default('') String panNumber,
//   }) = _Attendee;
//
//   factory Attendee.fromJson(Map<String, Object?> json) => _$AttendeeFromJson(json);
// }
