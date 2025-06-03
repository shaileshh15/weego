import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user.freezed.dart';

@freezed
sealed class User with _$User {
  const factory User({
    @Default(0) int uid,
    @Default('') String email,
    @Default('') String displayName,
    @Default('') String firstName,
    @Default('') String lastName,
    @Default('') String phoneNumber,
    @Default('') String photoUrl,
    @Default(Gender.unknown) Gender gender,
    @Default('') String birthdate,
    @Default(false) bool isEmailVerified,
    //@Default(BigDecimal.zero) BigDecimal money,
    //DateTime? birthday,
    // @Default(ImageUrl()) ImageUrl avatar,
    // @Default(<ImageUrl>[]) List<ImageUrl> photos,
    // @Default(Gender.unknown) Gender gender,
  }) = _User;
}
