import 'package:freezed_annotation/freezed_annotation.dart';

part 'preference_user_data.freezed.dart';
part 'preference_user_data.g.dart';

@freezed
sealed class PreferenceUserData with _$PreferenceUserData {
  const factory PreferenceUserData({
    @JsonKey(name: 'id') required String uid,
    @JsonKey(name: 'email') required String email,
    @JsonKey(name: 'display_name') required String displayName,
    @JsonKey(name: 'phone_number') required String phoneNumber,
    @JsonKey(name: 'photo_url') required String photoUrl,
  }) = _PreferenceUserData;

  const PreferenceUserData._();

  factory PreferenceUserData.fromJson(Map<String, dynamic> json) =>
      _$PreferenceUserDataFromJson(json);
}
