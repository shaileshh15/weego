

import 'package:freezed_annotation/freezed_annotation.dart';
part 'document.freezed.dart';

part 'document.g.dart';

@freezed
sealed class Document with _$Document {
  const factory Document({
    @JsonKey(name: 'id') @Default(0) int id,
    @JsonKey(name: 'name') @Default('') String name,
    @JsonKey(name: 'original') @Default('') String original,
    @JsonKey(name: 'createdAt') DateTime? createdAt,
    @JsonKey(name: 'updatedAt') DateTime? updatedAt,
  }) = _Document;

  factory Document.fromJson(Map<String, Object?> json) => _$DocumentFromJson(json);
}

extension DocumentExtension on Document {
  // Custom toJson with condition
  Map<String, dynamic> toFilteredJson({bool ignoreId = false}) {
    final data = toJson();
    if (ignoreId) {
      data.remove('id'); // Remove sensitive field based on condition
    }
    return data;
  }
}