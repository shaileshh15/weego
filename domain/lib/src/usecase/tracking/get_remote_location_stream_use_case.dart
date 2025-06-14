





import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_remote_location_stream_use_case.freezed.dart';

@Injectable()
class GetRemoteLocationStreamUseCase
    extends BaseStreamUseCase<GetRemoteLocationStreamInput, Location?> {
  const GetRemoteLocationStreamUseCase(this._repository);

  final VehicleTrackingRepository _repository;

  @protected
  @override
  Stream<Location?> buildUseCase(GetRemoteLocationStreamInput input) {
    return _repository.getRemoteLocationStream();
  }
}

@freezed
abstract class GetRemoteLocationStreamInput extends BaseInput
    with _$GetRemoteLocationStreamInput {
  const GetRemoteLocationStreamInput._();
  factory GetRemoteLocationStreamInput({
    @Default(0) int tripId,
  }) = _GetRemoteLocationStreamInput;
}
//
// @freezed
// class GetRemoteLocationStreamOutput extends BaseOutput with _$GetRemoteLocationStreamOutput {
//   const GetRemoteLocationStreamOutput._();
//
//   const factory GetRemoteLocationStreamOutput({
//     @Default([]) Location location,
//   }) = _GetRemoteLocationStreamOutput;
//