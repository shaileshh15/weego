// domain/lib/src/usecase/tracking/get_current_location_use_case.dart
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_current_location_use_case.freezed.dart';

@injectable
class GetCurrentLocationUseCase extends BaseFutureUseCase<
    GetCurrentLocationInput, GetCurrentLocationOutput> {
  const GetCurrentLocationUseCase(this._repository);

  final VehicleTrackingRepository _repository;

  @protected
  @override
  Future<GetCurrentLocationOutput> buildUseCase(GetCurrentLocationInput input) async {
    logD("use case ");
    return GetCurrentLocationOutput(location: await _repository.getCurrentLocation());
  }
}

@freezed
abstract class GetCurrentLocationInput extends BaseInput
    with _$GetCurrentLocationInput {
  const GetCurrentLocationInput._();

  factory GetCurrentLocationInput() = _GetCurrentLocationInput;
}

@freezed
abstract class GetCurrentLocationOutput extends BaseOutput
    with _$GetCurrentLocationOutput {
  const GetCurrentLocationOutput._();

  factory GetCurrentLocationOutput({
    required Location location,
  }) = _GetCurrentLocationOutput;
}
