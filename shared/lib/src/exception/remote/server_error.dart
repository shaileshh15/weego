import 'package:freezed_annotation/freezed_annotation.dart';

import 'server_error_detail.dart';

part 'server_error.freezed.dart';

@freezed
sealed class ServerError with _$ServerError {
  const factory ServerError({
    /// server-defined status code
    int? generalServerStatusCode,
    bool? success,
    /// server-defined error id
    String? generalServerErrorId,
    Map<String, dynamic>? errorArray,

    /// server-defined message
    String? generalMessage,
    @Default(<ServerErrorDetail>[]) List<ServerErrorDetail> errors,
  }) = _ServerError;
}
