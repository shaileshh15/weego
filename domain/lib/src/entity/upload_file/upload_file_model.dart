import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../domain.dart';

part 'upload_file_model.freezed.dart';

@freezed
sealed class UploadFile with _$UploadFile {
  const factory UploadFile({
    required String fileName,
    required String fileSize,
    required int progress,
    String? errorMessage,
    @Default(UploadStatus.idle) UploadStatus status,
  }) = _UploadFile;
}
