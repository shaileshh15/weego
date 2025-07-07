part of 'file_upload_bloc.dart';

@freezed
sealed class FileUploadState with _$FileUploadState {
  // const factory FileUploadState({
  //   @Default([]) List<UploadFile> files,
  //   @Default(false) bool isUploading,
  // }) = _FileUploadState;
  // const factory FileUploadState({
  //   required bool isUploading,
  //   required double progress,
  //   String? uploadedUrl,
  //   String? errorMessage,
  // }) = _FileUploadState;
  //
  // factory FileUploadState.initial() => const FileUploadState(
  //   isUploading: false,
  //   progress: 0.0,
  // );

  const factory FileUploadState({
    required List<UploadFile> files,
    required bool isUploading,
    required int progress,
    String? errorMessage,
  }) = _FileUploadState;

  factory FileUploadState.initial() => const FileUploadState(
    files: [],
    isUploading: false,
    progress: 0,
  );
}
