import 'package:domain/domain.dart';
import 'package:file_selector/file_selector.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'file_upload_with_isolate_use_case.freezed.dart';

@Injectable()
class FileUploadWithIsolateUseCase
    extends BaseStreamUseCase<FileUploadWithIsolateInput, UploadState> {
  const FileUploadWithIsolateUseCase(this._repository);

  final FileUploadRepository _repository;

  @protected
  @override
  Stream<UploadState> buildUseCase(FileUploadWithIsolateInput input) {
    return _repository
        .uploadFileWithStream(
        file: input.file, uploadUrl: input.uploadUrl, extraData: {});
  }
}

@freezed
abstract class FileUploadWithIsolateInput extends BaseInput
    with _$FileUploadWithIsolateInput {
  const FileUploadWithIsolateInput._();
  factory FileUploadWithIsolateInput({
    required XFile file,
    required String uploadUrl,
    Map<String, dynamic>? extraData,
  }) = _FileUploadWithIsolateInput;
}
//
// @freezed
// class GetDriversOutput extends BaseOutput with _$GetDriversOutput {
//   const GetDriversOutput._();
//
//   const factory GetDriversOutput({
//     @Default([]) List<Driver> drivers,
//     String? nextPageToken,
//   }) = _GetDriversOutput;
// }
