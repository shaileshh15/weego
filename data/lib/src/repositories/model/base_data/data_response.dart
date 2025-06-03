import 'package:freezed_annotation/freezed_annotation.dart';

part 'data_response.freezed.dart';
part 'data_response.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class DataResponse<T> {
  DataResponse({
    @JsonKey(name: 'id') this.id,
    @JsonKey(name: 'FormContent') this.FormContent,
    @JsonKey(name: 'data') this.data,
    @JsonKey(name: 'meta') this.meta,
    @JsonKey(name: 'success') this.success,
    @JsonKey(name: 'code') this.code,
    @JsonKey(name: 'message') this.message,
  });

  // ignore: avoid-dynamic
  factory DataResponse.fromJson(
          Map<String, dynamic> json, T Function(dynamic) fromJsonT) =>
      _$DataResponseFromJson(json, fromJsonT);

  final String? id;
  final T? FormContent;
  final T? data;
  final bool? success;
  final int? code;
  final String? message;
  final Meta? meta;
}

@JsonSerializable(genericArgumentFactories: true)
class DataListResponse<T> {
  DataListResponse({
    @JsonKey(name: 'data') this.data,
    @JsonKey(name: 'meta') this.meta,
    @JsonKey(name: 'success') this.success,
    @JsonKey(name: 'code') this.code,
    @JsonKey(name: 'message') this.message,
    @JsonKey(name: 'total') this.total,
    @JsonKey(name: 'pages') this.pages,
  });

  // ignore: avoid-dynamic
  factory DataListResponse.fromJson(
          Map<String, dynamic> json, T Function(dynamic) fromJsonT) =>
      _$DataListResponseFromJson(json, fromJsonT);

  final List<T>? data;
  final Meta? meta;
  final bool? success;
  final int? code;
  final String? message;
  final int? total;
  final int? pages;
}

@freezed
sealed class Meta with _$Meta {
  factory Meta({
   // @JsonKey(name: 'pagy_info') PageInfo? pageInfo,
    @JsonKey(name: 'total_count') int? totalCount,
    @JsonKey(name: 'current_page') int? currentPage,
    @JsonKey(name: 'per_page') int? perPage,
    @JsonKey(name: 'total_pages') int? totalPages,
    @JsonKey(name: 'next_page') int? nextPage,
    @JsonKey(name: 'prev_page') int? prevPage,
  }) = _Meta;

  factory Meta.fromJson(Map<String, dynamic> json) => _$MetaFromJson(json);
}

@freezed
sealed class PageInfo with _$PageInfo {
  factory PageInfo({
    @JsonKey(name: 'next') int? next,
  }) = _PageInfo;

  factory PageInfo.fromJson(Map<String, dynamic> json) =>
      _$PageInfoFromJson(json);
}
