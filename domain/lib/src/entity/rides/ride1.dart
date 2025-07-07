//
// // File: lib/models/ride1.dart
// import 'package:freezed_annotation/freezed_annotation.dart';
// import 'stop.dart';
//
// part 'ride.g.dart';
// part 'ride.freezed.dart';
//
// enum RideStatus { notStarted, inProgress, completed, cancelled }
//
// @freezed
// class Ride with _$Ride {
//   const factory Ride({
//     required int id,
//     required String routeNumber,
//     required DateTime date,
//     required String driverName,
//     required String driverImage,
//     required double driverRating,
//     required String vehicleNumber,
//     required String vehicleImage,
//     required DateTime startTime,
//     required DateTime endTime,
//     required int totalStudents,
//     required int availableSeats,
//     required double distance,
//     required int duration,
//     required List<Stop> stops,
//     required RideStatus status,
//     required bool requiresEquipment,
//     required String bookedBy,
//     String? currentLocation,
//     DateTime? nextStopEta,
//   }) = _Ride;
//
//   factory Ride.fromJson(Map<String, dynamic> json) => _$RideFromJson(json);
// }
// {
// "id": 24,
// "trip_type": "drop_off",
// "status": "ended",
// "scheduled_at": "2025-04-11T17:30:00.000Z",
// "started_at": "2025-04-12T10:54:52.880Z",
// "ended_at": "2025-04-12T10:54:52.891Z",
// "total_stops": 10,
// "total_students": 39,
// "route": {
// "id": 4,
// "name": "Route 952",
// "depot_latitude": "18.5204",
// "depot_longitude": "73.8567",
// "total_distance_text": "43 km",
// "total_duration_text": "1h 56min"
// },
// "vehicle": {
// "id": 8,
// "name": "LARGE_BUS MH-12 AB 1235",
// "vehicle_type": "large_bus",
// "number_plate": "MH-12 AB 1235",
// "model": "Ashok Leyland",
// "capacity": 40
// },
// "driver": {
// "id": 9,
// "full_name": "Ishaan Sandal",
// "email": "hansh49@sawhney-brar.com",
// "phone_number": "1043384213",
// "date_of_birth": "1980-12-12",
// "age": 44,
// "license_number": "MH394350",
// "aadhar_number": "172563364535",
// "pan_number": "UAKFF6717F",
// "license_validity_upto": "2034-07-11",
// "emergency_contact_name": "Yasmin Handa",
// "emergency_contact_phone_number": "5131521054"
// },
// "attendee": {
// "id": 8,
// "full_name": "Divya Nair",
// "email": "divya.nair@email.com",
// "phone_number": "9876543224",
// "date_of_birth": "1989-05-14",
// "age": 35,
// "aadhar_number": "890123456789",
// "pan_number": "CDEAB8901N",
// "emergency_contact_name": "Ajay Nair",
// "emergency_contact_phone_number": "9876543225"
// }
// }