import 'package:dartz/dartz.dart';
import 'package:domain/domain.dart';
import 'package:file_selector/file_selector.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'download_file_use_case.freezed.dart';

@Injectable()
class DownloadFileUseCase
    extends BaseFutureUseCase<DownloadFileInput, DownloadFileOutput> {
  const DownloadFileUseCase(this._repository);

  final FileUploadRepository _repository;

  @protected
  @override
  Future<DownloadFileOutput> buildUseCase(DownloadFileInput input) async {
    return DownloadFileOutput(
        file: await _repository.downloadFile(
            input.schoolId, input.method, input.onProgress));
  }
}

@freezed
abstract class DownloadFileInput extends BaseInput with _$DownloadFileInput {
  const DownloadFileInput._();
  factory DownloadFileInput({
    required int? schoolId,
    required String method,
    void Function(int, int)? onProgress,
    Map<String, dynamic>? extraData,
  }) = _DownloadFileInput;
}

@freezed
abstract class DownloadFileOutput extends BaseOutput with _$DownloadFileOutput {
  const DownloadFileOutput._();

  const factory DownloadFileOutput({
    required XFile? file,
  }) = _DownloadFileOutput;
}
