import 'package:data/data.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

import '../../../domain.dart';

part 'profile_use_case.freezed.dart';

@Injectable()
class ProfileUseCase extends BaseFutureUseCase<ProfileInput, ProfileOutput> {
  const ProfileUseCase(this._repository);

  final Repository _repository;

  @protected
  @override
  Future<ProfileOutput> buildUseCase(ProfileInput input) async {
    await _repository.saveProfileData(PreferenceUserData(
      uid: input.uid,
      displayName: input.displayName,
      email: input.email,
      phoneNumber: input.phoneNumber,
      photoUrl: input.photoUrl,
    ));
    bool isSaved = true;
    return ProfileOutput(
      isSaved: isSaved,
    );
  }
}

@freezed
abstract class ProfileInput extends BaseInput with _$ProfileInput {
  const ProfileInput._();
  factory ProfileInput({
    required String uid,
    required String displayName,
    required String email,
    required String phoneNumber,
    required String photoUrl,
  }) = _ProfileInput;
}

@freezed
abstract class ProfileOutput extends BaseOutput with _$ProfileOutput {
  const ProfileOutput._();

  const factory ProfileOutput({@Default(false) bool isSaved}) = _ProfileOutput;
}
