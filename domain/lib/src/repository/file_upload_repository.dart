import 'package:dartz/dartz.dart';
import 'package:file_selector/file_selector.dart';

import '../entity/upload_file/file_upload_failure.dart';
import '../entity/upload_file/upload_item.dart';
import '../entity/upload_file/upload_state.dart';

abstract class FileUploadRepository {
  Stream<UploadState> uploadFileWithStream({
    required XFile file,
    required String uploadUrl,
    Map<String, dynamic>? extraData,
  });

  Stream<Map<String, UploadState>> uploadMultipleFiles({
    required List<UploadItem> files,
    required String uploadUrl,
    Map<String, dynamic>? commonData,
  });

  Future<Either<FileUploadFailure, String>> uploadFile(
    XFile file,
    // Use dynamic to support both File and web file types
    void Function(double progress) onProgress,
  );

  Future<String> bulkUpload(int? school, String method, XFile file,
      void Function(int, int)? onProgress);

  Future<XFile?> downloadFile(
      int? schoolId, String method, void Function(int, int)? onProgress);
}

//
// abstract class FileUploadFailure {
//   final String message;
//   FileUploadFailure(this.message);
// }
//
// class NetworkFailure extends FileUploadFailure {
//   NetworkFailure(super.message);
// }
//
// class ServerFailure extends FileUploadFailure {
//   ServerFailure(super.message);
// }
