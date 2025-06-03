import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'get_attendees_use_case.freezed.dart';

@Injectable()
class GetAttendeesUseCase extends BaseFutureUseCase<GetAttendeesInput, GetAttendeesOutput> {
  const GetAttendeesUseCase(this._repository);
  final AttendeeRepository _repository;

  @protected
  @override
  Future<GetAttendeesOutput> buildUseCase(GetAttendeesInput input) async {
    final output = await _repository.fetchAttendees(input.schoolId, input.search,  input.withoutVehicle ,input.page, input.perPage);
    return GetAttendeesOutput(attendees: output.data, nextPageToken: output.nextPage?.toString());
  }
}

@freezed
abstract class GetAttendeesInput extends BaseInput with _$GetAttendeesInput {
  const GetAttendeesInput._();
  factory GetAttendeesInput({
    required int? schoolId,
    required String? search,
    required bool withoutVehicle,
    required int page,
    required int perPage,
  }) = _GetAttendeesInput;
}

@freezed
abstract class GetAttendeesOutput extends BaseOutput with _$GetAttendeesOutput {
  const GetAttendeesOutput._();

  const factory GetAttendeesOutput({
    @Default([]) List<Attendee> attendees,
    String? nextPageToken,
  }) = _GetAttendeesOutput;
}
