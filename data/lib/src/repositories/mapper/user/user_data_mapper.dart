import 'package:data/data.dart';
import 'package:domain/domain.dart';
import 'package:injectable/injectable.dart';

@Injectable()
class UserDataMapper extends BaseDataMapper<AuthResponseData, User> {

  @override
  User mapToEntity(AuthResponseData? data) {
    return User(
      uid: data?.id ?? 0,
      email: data?.email ?? "",
      displayName: data?.name ?? "" ,
    );
  }
}
