import 'package:data/data.dart';
import 'package:freezed_annotation/freezed_annotation.dart';


part 'server_user_data.freezed.dart';
part 'server_user_data.g.dart';

@freezed
sealed class ServerUserData with _$ServerUserData {

  const factory ServerUserData({
    @JsonKey(name: 'user') AuthResponseData? user,
  }) = _ServerUserData;

  factory ServerUserData.fromJson(Map<String, dynamic> json) => _$ServerUserDataFromJson(json);
}
