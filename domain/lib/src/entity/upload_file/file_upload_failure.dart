import 'package:freezed_annotation/freezed_annotation.dart';

part 'file_upload_failure.freezed.dart';

@freezed
sealed class FileUploadFailure with _$FileUploadFailure {
  const factory FileUploadFailure.server(String message) = ServerFailure;
  const factory FileUploadFailure.network(String message) = NetworkFailure;
  const factory FileUploadFailure.unexpected(String message) = UnexpectedFailure;
}
