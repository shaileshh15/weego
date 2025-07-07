import 'package:freezed_annotation/freezed_annotation.dart';

import '../../usecase/base/io/base_output.dart';

part 'upload_state.freezed.dart';

@freezed
abstract class UploadState extends BaseOutput with _$UploadState {
  const UploadState._();
  const factory UploadState.initial() = _Initial;
  const factory UploadState.uploading({required double progress}) = _Uploading;
  const factory UploadState.success({required String url}) = _Success;
  const factory UploadState.failure({required String message}) = _Failure;
}