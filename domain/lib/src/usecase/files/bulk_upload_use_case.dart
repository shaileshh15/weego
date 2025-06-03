import 'package:dartz/dartz.dart';
import 'package:domain/domain.dart';
import 'package:file_selector/file_selector.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'bulk_upload_use_case.freezed.dart';

@Injectable()
class BulkUploadUseCase
    extends BaseFutureUseCase<BulkUploadInput, BulkUploadOutput> {
  const BulkUploadUseCase(this._repository);

  final FileUploadRepository _repository;

  @protected
  @override
  Future<BulkUploadOutput> buildUseCase(BulkUploadInput input) async {
    return BulkUploadOutput(
        message: await _repository.bulkUpload(
            input.schoolId, input.method, input.file, input.onProgress));
  }
}

@freezed
abstract class BulkUploadInput extends BaseInput with _$BulkUploadInput {
  const BulkUploadInput._();
  factory BulkUploadInput({
    required int? schoolId,
    required String method,
    required XFile file,
    required String uploadUrl,
    void Function(int, int)? onProgress,
    Map<String, dynamic>? extraData,
  }) = _BulkUploadInput;
}

@freezed
abstract class BulkUploadOutput extends BaseOutput with _$BulkUploadOutput {
  const BulkUploadOutput._();

  const factory BulkUploadOutput({
    required String message,
  }) = _BulkUploadOutput;
}
