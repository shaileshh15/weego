import 'dart:async';
import 'dart:isolate';
import 'package:dartz/dartz.dart';
import 'package:data/data.dart';
import 'package:dio/dio.dart';
import 'package:domain/domain.dart';
import 'package:file_selector/file_selector.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import '../model/file/upload_message.dart';
import '../source/file_upload/file_upload_data_source.dart';

@Injectable(as: FileUploadRepository)
class FileUploadRepositoryImpl implements FileUploadRepository {
  FileUploadRepositoryImpl(this._appApiService);

  // final FileUploadDataSource _dataSource;
  final AppApiService _appApiService;

  @override
  Stream<UploadState> uploadFileWithStream({
    required XFile file,
    required String uploadUrl,
    Map<String, dynamic>? extraData,
  }) {
    final controller = StreamController<UploadState>();

    _startIsolate(
      file: file,
      uploadUrl: uploadUrl,
      extraData: extraData,
      onProgress: (progress) {
        controller.add(UploadState.uploading(progress: progress));
      },
      onSuccess: (url) {
        controller.add(UploadState.success(url: url));
        controller.close();
      },
      onError: (message) {
        controller.add(UploadState.failure(message: message));
        controller.close();
      },
    );

    return controller.stream;
  }

  @override
  Stream<Map<String, UploadState>> uploadMultipleFiles({
    required List<UploadItem> files,
    required String uploadUrl,
    Map<String, dynamic>? commonData,
  }) {
    final controller = StreamController<Map<String, UploadState>>();
    final stateMap = <String, UploadState>{};

    // Initialize with initial states
    for (final file in files) {
      stateMap[file.id] = const UploadState.initial();
    }

    // Create a counter to track completed uploads
    var completedUploads = 0;

    // Start upload for each file
    for (final uploadItem in files) {
      _startIsolate(
        file: uploadItem.file,
        uploadUrl: uploadUrl,
        extraData: {
          ...?commonData,
          ...?uploadItem.metadata,
        },
        fileId: uploadItem.id,
        onProgress: (progress) {
          stateMap[uploadItem.id] = UploadState.uploading(progress: progress);
          controller.add(Map.from(stateMap));
        },
        onSuccess: (url) {
          stateMap[uploadItem.id] = UploadState.success(url: url);
          controller.add(Map.from(stateMap));

          completedUploads++;
          if (completedUploads == files.length) {
            controller.close();
          }
        },
        onError: (message) {
          stateMap[uploadItem.id] = UploadState.failure(message: message);
          controller.add(Map.from(stateMap));

          completedUploads++;
          if (completedUploads == files.length) {
            controller.close();
          }
        },
      );
    }

    return controller.stream;
  }

  void _startIsolate({
    required XFile file,
    required String uploadUrl,
    Map<String, dynamic>? extraData,
    String? fileId,
    required Function(double) onProgress,
    required Function(String) onSuccess,
    required Function(String) onError,
  }) async {
    final receivePort = ReceivePort();

    // Spawn isolate
    await Isolate.spawn(
      _uploadIsolate,
      IsolateData(
        sendPort: receivePort.sendPort,
        message: UploadMessage(
          file: file,
          uploadUrl: uploadUrl,
          extraData: extraData,
          fileId: fileId,
        ),
      ),
    );

    // Listen for messages from the isolate
    receivePort.listen((dynamic message) {
      if (message is UploadProgress) {
        if (message.error != null) {
          onError(message.error!);
        } else if (message.isCompleted && message.result != null) {
          onSuccess(message.result!);
        } else {
          onProgress(message.progress);
        }
      }
    });
  }

  @override
  Future<Either<FileUploadFailure, String>> uploadFile(
      XFile file, void Function(double progress) onProgress) async {
    try {
      final url = ""; //await _dataSource.uploadFile(file, onProgress);
      return Right(url);
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout ||
          e.type == DioExceptionType.sendTimeout) {
        return Left(
            const FileUploadFailure.network('Network connection failed'));
      } else {
        return Left(
            FileUploadFailure.server(e.message ?? 'Server error occurred'));
      }
    } catch (e) {
      return Left(FileUploadFailure.unexpected(e.toString()));
    }
  }

  @override
  Future<String> bulkUpload(int? school, String method, XFile file,
      void Function(int, int)? onProgress) async {
    final message = await _appApiService.bulkUpload(
        schoolId: school, method: method, file: file, onProgress: onProgress);
    return message.data?.message ?? '';
  }

  @override
  Future<XFile?> downloadFile(
      int? schoolId, String method, void Function(int, int)? onProgress) async {
    final response = await _appApiService.downloadSampleFile(
        method: method, schoolId: schoolId, onProgress: onProgress);
    return response.data;
  }
}

class IsolateData {
  final SendPort sendPort;
  final UploadMessage message;

  IsolateData({required this.sendPort, required this.message});
}

// This function runs in a separate isolate
Future<void> _uploadIsolate(IsolateData data) async {
  final SendPort sendPort = data.sendPort;
  final message = data.message;

  try {
    final dio = Dio();

    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        message.file.path,
        filename: message.file.path.split('/').last,
      ),
      ...?message.extraData,
    });

    await dio.post(
      UrlConstants.appApiBaseUrl + message.uploadUrl,
      data: formData,
      onSendProgress: (sent, total) {
        final progress = total > 0 ? sent / total : 0.0;
        sendPort.send(UploadProgress(
          fileId: message.fileId,
          progress: progress,
        ));
      },
    ).then((response) {
      // Assuming the response contains a URL to the uploaded file
      final url = response.data['url'] ?? '';
      sendPort.send(UploadProgress(
        fileId: message.fileId,
        progress: 1.0,
        isCompleted: true,
        result: url,
      ));
    }).catchError((error) {
      sendPort.send(UploadProgress(
        fileId: message.fileId,
        progress: 0.0,
        isCompleted: true,
        error: error.toString(),
      ));
    });
  } catch (e) {
    sendPort.send(UploadProgress(
      fileId: message.fileId,
      progress: 0.0,
      isCompleted: true,
      error: 'Error during upload: $e',
    ));
  }
}
