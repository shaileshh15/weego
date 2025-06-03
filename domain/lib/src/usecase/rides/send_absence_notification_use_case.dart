
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'send_absence_notification_use_case.freezed.dart';

@Injectable()
class SendAbsenceNotificationUseCase extends BaseFutureUseCase<SendAbsenceNotificationInput, SendAbsenceNotificationOutput> {
  const SendAbsenceNotificationUseCase(this._repository);
  final RidesRepository _repository;

  @protected
  @override
  Future<SendAbsenceNotificationOutput> buildUseCase(SendAbsenceNotificationInput input) async {
    await _repository.markAbsentStudentsForDay(input.studentIds ?? []);
    return SendAbsenceNotificationOutput();
  }
}

@freezed
abstract class SendAbsenceNotificationInput extends BaseInput with _$SendAbsenceNotificationInput {
  const SendAbsenceNotificationInput._();
  factory SendAbsenceNotificationInput({
    required List<int>? studentIds,
  }) = _SendAbsenceNotificationInput;
}

@freezed
abstract class SendAbsenceNotificationOutput extends BaseOutput with _$SendAbsenceNotificationOutput {
  const SendAbsenceNotificationOutput._();

  const factory SendAbsenceNotificationOutput() = _SendAbsenceNotificationOutput;
}
