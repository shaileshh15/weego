
import 'package:file_selector/file_selector.dart';

class UploadMessage {
  final XFile file;
  final String uploadUrl;
  final Map<String, dynamic>? extraData;
  final String? fileId;

  UploadMessage({
    required this.file,
    required this.uploadUrl,
    this.extraData,
    this.fileId,
  });
}

class UploadProgress {
  final String? fileId;
  final double progress;
  final bool isCompleted;
  final String? result;
  final String? error;

  UploadProgress({
    this.fileId,
    required this.progress,
    this.isCompleted = false,
    this.result,
    this.error,
  });
}