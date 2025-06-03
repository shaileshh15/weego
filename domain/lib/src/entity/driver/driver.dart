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
    @JsonKey(name: 'date_of_birth') @Default('') String dateOfBirth,
    @JsonKey(name: 'age') @Default(0) int age,
    @JsonKey(name: 'license_number') @Default('') String licenseNumber,
    @JsonKey(name: 'aadhar_number') @Default('') String aadharNumber,
    @JsonKey(name: 'pan_number') @Default('') String panNumber,
    @JsonKey(name: 'license_validity_upto') @Default('') String licenseValidityUpto,
    @JsonKey(name: 'vehicle') Vehicle? vehicle,
    @JsonKey(name: 'completed_trips_count') @Default(0) int completedTripsCount,
    @JsonKey(name: 'address') Address? address,
    @JsonKey(name: 'routes') @Default([]) List<Routes> routes,
    @JsonKey(name: 'status') @Default('') String status,
    @JsonKey(name: 'profile_image') @Default(null) String? profileImage,
    @JsonKey(name: 'is_verified') @Default(false) bool isVerified,
    @JsonKey(name: 'emergency_contact_number') @Default('') String emergencyContactNumber,
  }) = _Driver;

  factory Driver.fromJson(Map<String, Object?> json) => _$DriverFromJson(json);
}

extension DriverInfoExtension on Driver {
  // Custom toJson with condition
  Map<String, dynamic> toFilteredJson({bool ignoreId = false}) {
    final data = toJson();
    if (ignoreId) {
      data.remove('id'); // Remove sensitive field based on condition
    }
    return data;
  }
}