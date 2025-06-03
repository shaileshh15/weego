import 'package:dartz/dartz.dart';
import 'package:domain/domain.dart';
import 'package:file_selector/file_selector.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'file_upload_use_case.freezed.dart';

@Injectable()
class FileUploadUseCase
    extends BaseFutureUseCase<FileUploadInput, FileUploadOutput> {
  const FileUploadUseCase(this._repository);

  final FileUploadRepository _repository;

  @protected
  @override
  Future<FileUploadOutput> buildUseCase(FileUploadInput input) async {
    return FileUploadOutput(
        result: await _repository.uploadFile(input.file, input.onProgress));
  }
}

@freezed
abstract class FileUploadInput extends BaseInput with _$FileUploadInput {
  const FileUploadInput._();
  factory FileUploadInput({
    required XFile file,
    required String uploadUrl,
    required void Function(double progress) onProgress,
    Map<String, dynamic>? extraData,
  }) = _FileUploadInput;
}

@freezed
abstract class FileUploadOutput extends BaseOutput with _$FileUploadOutput {
  const FileUploadOutput._();

  const factory FileUploadOutput({
    required Either<FileUploadFailure, String> result,
  }) = _FileUploadOutput;
}
