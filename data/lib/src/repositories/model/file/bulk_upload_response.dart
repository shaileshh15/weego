import 'package:json_annotation/json_annotation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
part 'bulk_upload_response.freezed.dart';

part 'bulk_upload_response.g.dart';

@freezed
sealed class BulkUploadResponse with _$BulkUploadResponse {
  const factory BulkUploadResponse({
    @JsonKey(name: 'message') String? message,
  }) = _BulkUploadResponse;

  factory BulkUploadResponse.fromJson(Map<String, dynamic> json) =>
      _$BulkUploadResponseFromJson(json);
}
