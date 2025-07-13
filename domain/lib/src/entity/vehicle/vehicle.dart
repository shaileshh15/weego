import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../attendee/attendee.dart';

part 'vehicle.freezed.dart';

part 'vehicle.g.dart';

@freezed
sealed class Vehicle with _$Vehicle {
  const factory Vehicle({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'name') @Default(null) String? name,
    @JsonKey(name: 'vehicle_type') @Default(VehicleType.none) VehicleType vehicleType,
    @JsonKey(name: 'number_plate') @Default('') String numberPlate,
    @JsonKey(name: 'model') @Default(null) String? model,
    @JsonKey(name: 'capacity') @Default(0) int capacity,
    @JsonKey(name: 'driver') Driver? driver,
    @JsonKey(name: 'attendee') Attendee? attendee,
    @JsonKey(name: 'parkingLocation') String? parkingLocation,
    @JsonKey(name: 'fuelType') FuelType? fuelType,
    @JsonKey(name: 'status') VehicleStatus? status,
    @JsonKey(name: 'note') String? note,
    @JsonKey(name: 'vehicleNumber') String? vehicleNumber,
    @JsonKey(name: 'imageUrl') String? imageUrl,
    @JsonKey(name: 'documents_urls') List<String>? documents,
    @JsonKey(name: 'mileage') @Default(0) int mileage,
    @JsonKey(name: 'vehicle_photo_urls') Map<String, String>? vehiclePhotoUrls,
    @JsonKey(name: 'driver_id') int? driverId,
    @JsonKey(name: 'attendee_id') int? attendeeId,
    @JsonKey(name: 'parking_yard_id') int? parkingYardId,
  }) = _Vehicle;

  factory Vehicle.fromJson(Map<String, Object?> json) =>
      _$VehicleFromJson(json);
}

extension VehicleExtension on Vehicle {
  // Custom toJson with condition
  Map<String, dynamic> addNewVehicle({bool createVehicle = false}) {
    final data = toJson();
    if (createVehicle) {
      data.remove('id'); // Remove sensitive field based on condition
      data.addEntries([
        MapEntry('driver_id', data['driver']?.id),
        MapEntry("attendee_id", data['attendee']?.id)
      ]); // Add driver_id field
      data.remove('driver');
      data.remove('attendee'); // Remove sensitive field based on condition
    }
    return data;
  }
}
