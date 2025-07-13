part of 'add_vehicle_bloc.dart';

@freezed
sealed class AddVehicleEvent with _$AddVehicleEvent {
  const factory AddVehicleEvent.started() = _Started;
  const factory AddVehicleEvent.loadVehicle(Vehicle vehicle) = _LoadVehicle;
  const factory AddVehicleEvent.vehicleNumberChanged(String value) =
      _VehicleNumberChanged;

  const factory AddVehicleEvent.numberPlateChanged(String value) =
      _NumberPlateChanged;

  const factory AddVehicleEvent.vehicleTypeChanged(VehicleType? value) =
      _VehicleTypeChanged;

  const factory AddVehicleEvent.capacityChanged(String value) =
      _CapacityChanged;

  const factory AddVehicleEvent.modelChanged(String value) = _ModelChanged;

  const factory AddVehicleEvent.driverSearched(String query) = _DriverSearched;

  const factory AddVehicleEvent.driverSelected(Driver driver) = _DriverSelected;

  const factory AddVehicleEvent.attendeeSearched(String query) = _AttendeeSearched;

  const factory AddVehicleEvent.attendeeSelected(Attendee attendee) = _AttendeeSelected;

  const factory AddVehicleEvent.parkingLocationChanged(String value) =
      _ParkingLocationChanged;

  const factory AddVehicleEvent.fuelTypeChanged(FuelType value) =
      _FuelTypeChanged;

  const factory AddVehicleEvent.statusChanged(VehicleStatus value) = _StatusChanged;

  const factory AddVehicleEvent.noteChanged(String value) = _NoteChanged;

  const factory AddVehicleEvent.imageUploaded(String imageUrl) = _ImageUploaded;

  const factory AddVehicleEvent.documentsUploaded(List<String> documentUrls) = _DocumentsUploaded;

  const factory AddVehicleEvent.documentsSelected(List<XFile> documentFiles) = _DocumentsSelected;

  const factory AddVehicleEvent.submitted() = _Submitted;
  const factory AddVehicleEvent.errorShown() = _ErrorShown;
}
