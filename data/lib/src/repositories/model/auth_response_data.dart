import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'auth_response_data.freezed.dart';
part 'auth_response_data.g.dart';

@freezed
sealed class AuthResponseData with _$AuthResponseData {
  const factory AuthResponseData({
    @JsonKey(name: 'access_token') String? accessToken,
    @JsonKey(name: 'id') int? id,
    @JsonKey(name: 'role') UserRole? role,
    @JsonKey(name: 'email') String? email,
    @JsonKey(name: 'username') String? username,
    @JsonKey(name: 'full_name') String? name,
    @JsonKey(name: 'gender') String? gender,
    @JsonKey(name: 'age_range') String? ageRange,
    @JsonKey(name: 'phoneNumber') String? phoneNumber,
    @JsonKey(name: 'sign_in_count') int? signInCount,
  }) = _AuthResponseData;

  factory AuthResponseData.fromJson(Map<String, dynamic> json) =>
      _$AuthResponseDataFromJson(json);
}
