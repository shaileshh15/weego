import 'package:domain/domain.dart';
import 'package:domain/src/entity/routes/routes.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../students/student_info.dart';
import '../vehicle/vehicle.dart';

part 'driver.freezed.dart';

part 'driver.g.dart';

@freezed
sealed class Driver with _$Driver {
  const factory Driver({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'first_name') @Default('') String firstName,
    @JsonKey(name: 'last_name') @Default('') String lastName,
    @JsonKey(name: 'full_name') @Default('') String fullName,
    @JsonKey(name: 'email') @Default('') String email,
    @JsonKey(name: 'phone_number') @Default('') String phoneNumber,
    @JsonKey(name: 'date_of_birth') DateTime? dateOfBirth,
    @JsonKey(name: 'age') @Default(0) int age,
    @JsonKey(name: 'license_number') @Default('') String licenseNumber,
    @JsonKey(name: 'aadhar_number') @Default('') String aadharNumber,
    @JsonKey(name: 'pan_number') @Default('') String panNumber,
    @JsonKey(name: 'license_validity_upto') DateTime? licenseValidityUpto,
    @JsonKey(name: 'vehicle') Vehicle? vehicle,
    @JsonKey(name: 'completed_trips_count') @Default(0) int completedTripsCount,
    @JsonKey(name: 'address') Address? address,
    @JsonKey(name: 'routes') @Default([]) List<Routes> routes,
    @JsonKey(name: 'status') @Default('') String status,
    @JsonKey(name: 'profile_image') @Default(null) String? profileImage,
    @JsonKey(name: 'is_verified') @Default(false) bool isVerified,
    @JsonKey(name: 'emergency_contact_phone_number')
    @Default('')
    String emergencyContactNumber,
    @JsonKey(name: 'emergency_contact_name')
    @Default('')
    String emergencyContactName,
    @JsonKey(name: 'documents_urls') @Default([]) List<Document> documents,
  }) = _Driver;

  factory Driver.fromJson(Map<String, Object?> json) => _$DriverFromJson(json);
}

extension DriverInfoExtension on Driver {
  // Custom toJson with condition
  Map<String, dynamic> toFilteredJson({bool ignoreId = false}) {
    final data = toJson();
    if (ignoreId) {
      final updateDocuments = documents
          .map((item) => item?.toFilteredJson(ignoreId: true))
          .toList();
      data['documents_urls'] = updateDocuments;
      final updatedAddress = address?.toFilteredJson(ignoreId: true);
      data['address'] = updatedAddress;
      data.remove('id'); // Remove sensitive field based on condition
    }
    return data;
  }

  Driver extractNamesFromFullName() {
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
