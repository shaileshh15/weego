


import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_location_stream_use_case.freezed.dart';

@Injectable()
class GetLocationStreamUseCase
    extends BaseStreamUseCase<GetLocationStreamInput, Location?> {
  const GetLocationStreamUseCase(this._repository);

  final VehicleTrackingRepository _repository;

  @protected
  @override
  Stream<Location?> buildUseCase(GetLocationStreamInput input) {
    return _repository.getLocationStream(input.tripId);
  }
}

@freezed
abstract class GetLocationStreamInput extends BaseInput
    with _$GetLocationStreamInput {
  const GetLocationStreamInput._();
  factory GetLocationStreamInput({
    @Default(0) int tripId,
  }) = _GetLocationStreamInput;
}
//
// @freezed
// class GetLocationStreamOutput extends BaseOutput with _$GetLocationStreamOutput {
//   const GetLocationStreamOutput._();
//
//   const factory GetLocationStreamOutput({
//     @Default([]) Location location,
//   }) = _GetLocationStreamOutput;
// }