import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_current_driver_trip_use_case.freezed.dart';

@injectable
class GetCurrentDriverTripUseCase
    extends BaseFutureUseCase<GetCurrentDriverTripInput, GetCurrentDriverTripOutput> {
  const GetCurrentDriverTripUseCase(this._repository);

  final DriversRepository _repository;

  @protected
  @override
  Future<GetCurrentDriverTripOutput> buildUseCase(GetCurrentDriverTripInput input) async {
    final output = await _repository.fetchCurrentDriverTrips(
         input.status, input.page, input.perPage);
    return GetCurrentDriverTripOutput(
        rides: output.data, nextPageToken: output.nextPage?.toString());
  }
}

@freezed
abstract class GetCurrentDriverTripInput extends BaseInput with _$GetCurrentDriverTripInput {
  const GetCurrentDriverTripInput._();
  factory GetCurrentDriverTripInput({
    required List<Status> status,
    required int page,
    required int perPage,
  }) = _GetCurrentDriverTripInput;
}

@freezed
abstract class GetCurrentDriverTripOutput extends BaseOutput with _$GetCurrentDriverTripOutput {
  const GetCurrentDriverTripOutput._();

  const factory GetCurrentDriverTripOutput({
    @Default([]) List<Trip> rides,
    String? nextPageToken,
  }) = _GetCurrentDriverTripOutput;
}
