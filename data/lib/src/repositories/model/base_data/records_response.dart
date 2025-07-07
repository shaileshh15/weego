import 'package:freezed_annotation/freezed_annotation.dart';

part 'records_response.g.dart';

@JsonSerializable(genericArgumentFactories: true)
class RecordsListResponse<T> {
  RecordsListResponse({
    this.records,
    this.page,
    this.offset,
    this.total,
    this.next,
    this.prev,
  });

  // ignore: avoid-dynamic
  factory RecordsListResponse.fromJson(
          Map<String, dynamic> json, T Function(dynamic) fromJsonT) =>
      _$RecordsListResponseFromJson(json, fromJsonT);

  @JsonKey(name: 'records')
  final List<T>? records;
  @JsonKey(name: 'page')
  final int? page;
  @JsonKey(name: 'offset')
  final int? offset;
  @JsonKey(name: 'total')
  final int? total;
  @JsonKey(name: 'next')
  final int? next;
  @JsonKey(name: 'prev')
  final int? prev;
}
