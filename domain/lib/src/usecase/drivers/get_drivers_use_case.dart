
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_drivers_use_case.freezed.dart';

@Injectable()
class GetDriversUseCase
    extends BaseFutureUseCase<GetDriversInput, GetDriversOutput> {
  const GetDriversUseCase(this._repository);

  final DriversRepository _repository;

  @protected
  @override
  Future<GetDriversOutput> buildUseCase(GetDriversInput input) async {
    final output = await _repository.fetchDrivers(
        input.schoolId, input.search, input.page, input.perPage);
    return GetDriversOutput(
        drivers: output.data, nextPageToken: output.nextPage?.toString());
  }
}

@freezed
abstract class GetDriversInput extends BaseInput with _$GetDriversInput {
  const GetDriversInput._();
  factory GetDriversInput({
    required int? schoolId,
    required String? search,
    required int page,
    required int perPage,
  }) = _GetDriversInput;
}

@freezed
abstract class GetDriversOutput extends BaseOutput with _$GetDriversOutput {
  const GetDriversOutput._();

  const factory GetDriversOutput({
    @Default([]) List<Driver> drivers,
    String? nextPageToken,
  }) = _GetDriversOutput;
}
