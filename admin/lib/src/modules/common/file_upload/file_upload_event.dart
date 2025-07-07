part of 'file_upload_bloc.dart';

@freezed
class FileUploadEvent with _$FileUploadEvent {
  const factory FileUploadEvent.initial(String uploadUrl,String method, int? schoolId) = _Initial;
  const factory FileUploadEvent.addFile(XFile file) = _AddFile;
  const factory FileUploadEvent.uploadFile(XFile file) = _UploadFile;
  const factory FileUploadEvent.updateProgress(String fileName, int progress , int total) = _UpdateProgress;
  const factory FileUploadEvent.completeUpload(String fileName) = _CompleteUpload;
  const factory FileUploadEvent.downloadFile() = _DownloadFile;
  const factory FileUploadEvent.errorUpload(String fileName, String error) = _ErrorUpload;
  const factory FileUploadEvent.removeFile(String fileName) = _RemoveFile;
  // const factory FileUploadEvent.fileAdded({
  //   required XFile file,
  //   Map<String, dynamic>? metadata,
  // }) = _FileAdded;
  //
  // const factory FileUploadEvent.fileRemoved({
  //   required String fileId,
  // }) = _FileRemoved;
  //
  // const factory FileUploadEvent.uploadStarted({
  //   required String uploadUrl,
  //   Map<String, dynamic>? commonData,
  // }) = _UploadStarted;
  //
  // const factory FileUploadEvent.uploadProgressUpdated({
  //   required Map<String, UploadState> uploadStates,
  // }) = _UploadProgressUpdated;
  //
  // const factory FileUploadEvent.uploadCancelled() = _UploadCancelled;
}
