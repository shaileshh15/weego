import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

import '../model/preference_user_data.dart';
import 'base/base_data_mapper.dart';

@Injectable()
class PreferenceUserDataMapper extends BaseDataMapper<PreferenceUserData, User>
    with DataMapperMixin {
  @override
  User mapToEntity(PreferenceUserData? data) {
    return User(
      uid: data?.uid ?? '',
      email: data?.email ?? '',
      displayName: data?.displayName ?? '',
      photoUrl: data?.photoUrl ?? '',
      phoneNumber: data?.phoneNumber ?? '',
    );
  }

  @override
  PreferenceUserData mapToData(User entity) {
    return PreferenceUserData(
        uid: entity.uid,
        email: entity.email,
        displayName: entity.displayName,
        photoUrl: entity.photoUrl,
        phoneNumber: entity.phoneNumber);
  }
}




