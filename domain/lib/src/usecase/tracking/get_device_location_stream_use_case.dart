// domain/lib/src/usecase/tracking/get_device_location_stream_use_case.dart
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_device_location_stream_use_case.freezed.dart';

@Injectable()
class GetDeviceLocationStreamUseCase
    extends BaseStreamUseCase<GetDeviceLocationStreamInput, Location?> {
  const GetDeviceLocationStreamUseCase(this._repository);

  final VehicleTrackingRepository _repository;

  @protected
  @override
  Stream<Location?> buildUseCase(GetDeviceLocationStreamInput input) {
    return _repository.getLocationStream(input.tripId);
  }
}

@freezed
abstract class GetDeviceLocationStreamInput extends BaseInput
    with _$GetDeviceLocationStreamInput {
  const GetDeviceLocationStreamInput._();
  factory GetDeviceLocationStreamInput({
    @Default(0) int tripId,
  }) = _GetDeviceLocationStreamInput;
}