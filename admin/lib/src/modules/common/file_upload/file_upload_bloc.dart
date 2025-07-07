import 'dart:async';
import 'dart:html' as html;
import 'package:domain/domain.dart';
import 'package:file_selector/file_selector.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import 'package:path/path.dart' as path;
import 'package:shared/shared.dart';

part 'file_upload_event.dart';

part 'file_upload_state.dart';

part 'file_upload_bloc.freezed.dart';

@Injectable()
class FileUploadBloc extends Bloc<FileUploadEvent, FileUploadState>
    with LogMixin {
  FileUploadBloc(this._fileUploadUseCase, this._bulkUploadUseCase,
      this._downloadFileUseCase)
      : super(FileUploadState.initial()) {
    on<_Initial>(_onInitial);
    on<_AddFile>(_onAddFile);
    on<_UploadFile>(_bulkUpload);
    on<_UpdateProgress>(_onUpdateProgress);
    on<_CompleteUpload>(_onCompleteUpload);
    on<_ErrorUpload>(_onErrorUpload);
    on<_RemoveFile>(_onRemoveFile);
    on<_DownloadFile>(_onDownloadFile);
  }

  final FileUploadUseCase _fileUploadUseCase;
  final BulkUploadUseCase _bulkUploadUseCase;
  final DownloadFileUseCase _downloadFileUseCase;
  late final String uploadUrl;
  late final String method;
  late final int? schoolId;

  _onInitial(_Initial event, Emitter<FileUploadState> emit) {
    uploadUrl = event.uploadUrl;
    method = event.method;
    schoolId = event.schoolId;
  }

  Future<void> _onAddFile(_AddFile event, Emitter<FileUploadState> emit) async {
    final fileName = path.basename(event.file.name);

    // Get file size (works for all platforms)
    final bytes = await event.file.length();
    final fileSize = _formatFileSize(bytes);

    final newFile = UploadFile(
      fileName: fileName,
      fileSize: fileSize,
      progress: 0,
      status: UploadStatus.idle,
    );

    emit(state.copyWith(
      files: [...state.files, newFile],
    ));

    add(FileUploadEvent.uploadFile(event.file));
  }

  Future<void> _bulkUpload(_UploadFile event,
      Emitter<FileUploadState> emit) async {
    final fileName = path.basename(event.file.name);
    emit(state.copyWith(
      isUploading: true,
      errorMessage: null,
    ));
    final response = await _bulkUploadUseCase.execute(BulkUploadInput(
        schoolId: schoolId,
        method: method,
        file: event.file,
        onProgress: (progress, total) =>
            add(FileUploadEvent.updateProgress(fileName, progress, total)),
        uploadUrl: uploadUrl));

    add(FileUploadEvent.completeUpload(response.message));
  }

  _onUploadFile1(_UploadFile event, Emitter<FileUploadState> emit) async {
    final fileName = path.basename(event.file.name);
    final result = await _fileUploadUseCase.execute(
      FileUploadInput(
          file: event.file,
          uploadUrl: "",
          onProgress: (progress) =>
              add(
                  FileUploadEvent.updateProgress(
                      fileName, progress.toInt(), 100))),
    );

   result.result.fold(
      (failure) {
        switch (failure.runtimeType) {
          case ServerFailure _:
            final serverFailure = failure as ServerFailure;
            add(FileUploadEvent.errorUpload(fileName, serverFailure.message));
            break;
          case NetworkFailure _:
            final networkFailure = failure as NetworkFailure;
            add(FileUploadEvent.errorUpload(fileName, networkFailure.message));
            break;
          case UnexpectedFailure _:
            final unexpectedFailure = failure as UnexpectedFailure;
            add(FileUploadEvent.errorUpload(fileName, unexpectedFailure.message));
            break;
          default:
            add(FileUploadEvent.errorUpload(fileName, 'Unknown error occurred'));
            break;
        }
      },
      (url) => add(FileUploadEvent.completeUpload(fileName)),
    );
  }

  void _onUpdateProgress(_UpdateProgress event, Emitter<FileUploadState> emit) {
    logD(
        "progress: ${(event.progress / event.total * 100).toStringAsFixed(
            0)}% (${event.progress / event.total})");
    final updatedFiles = state.files.map((file) {
      if (file.fileName == event.fileName) {
        return file.copyWith(
          progress: int.parse(
              (event.progress / event.total * 100).toStringAsFixed(0)),
          status: UploadStatus.uploading,
        );
      }
      return file;
    }).toList();

    emit(state.copyWith(files: updatedFiles, isUploading: true));
  }

  void _onCompleteUpload(_CompleteUpload event, Emitter<FileUploadState> emit) {
    final updatedFiles = state.files.map((file) {
      if (file.fileName == event.fileName) {
        return file.copyWith(status: UploadStatus.completed);
      }
      return file;
    }).toList();

    emit(state.copyWith(files: updatedFiles));

    // Check if any files are still uploading
    final stillUploading =
    updatedFiles.any((file) => file.status == UploadStatus.uploading);
    if (!stillUploading) {
      emit(state.copyWith(isUploading: false));
    }
  }

  void _onErrorUpload(_ErrorUpload event, Emitter<FileUploadState> emit) {
    final updatedFiles = state.files.map((file) {
      if (file.fileName == event.fileName) {
        return file.copyWith(
          status: UploadStatus.error,
          errorMessage: event.error,
        );
      }
      return file;
    }).toList();

    emit(state.copyWith(files: updatedFiles));

    // Check if any files are still uploading
    final stillUploading =
    updatedFiles.any((file) => file.status == UploadStatus.uploading);
    if (!stillUploading) {
      emit(state.copyWith(isUploading: false));
    }
  }

  void _onRemoveFile(_RemoveFile event, Emitter<FileUploadState> emit) {
    final updatedFiles =
    state.files.where((file) => file.fileName != event.fileName).toList();

    emit(state.copyWith(files: updatedFiles));
  }

  void _updateFileStatus(String fileName, UploadStatus status,
      Emitter<FileUploadState> emit) {
    final updatedFiles = state.files.map((file) {
      if (file.fileName == fileName) {
        return file.copyWith(status: status);
      }
      return file;
    }).toList();

    emit(state.copyWith(files: updatedFiles));
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(0)} MB';
  }

  _onDownloadFile(_DownloadFile event, Emitter<FileUploadState> emit) async {
    return runBlocCatching(action: () async {
      final response = await _downloadFileUseCase
          .execute(DownloadFileInput(
          schoolId: schoolId, onProgress: null, method: method));
      // Assuming the response contains an XFile
    }, doOnError: (e) async {
      logE("Error : - ${e}");
    });
  }
}

@freezed
sealed class FileUploadInfo with _$FileUploadInfo {
  const factory FileUploadInfo({
    required UploadItem item,
    required UploadState state,
  }) = _FileUploadInfo;
}
