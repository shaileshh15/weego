import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:driver/src/navigation/app_router.dart';
import 'package:shared/shared.dart';

part 'profile_event.dart';

part 'profile_state.dart';

part 'profile_bloc.freezed.dart';

@Injectable()
class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetUserInfoUseCase _getCurrentUserInfoUseCase;

  ProfileBloc(this._logoutUserUseCase, this._getCurrentUserInfoUseCase)
      : super(const ProfileState()) {
    on<ProfileEvent>((event, emit) async {
      switch (event) {
        case _Started started:
          _started(started, emit);
        case _Logout logout:
          await _logout(logout, emit);
      }
    });
  }

  final LogoutUseCase _logoutUserUseCase;

  void _started(_Started event, Emitter<ProfileState> emit) {
    emit(state.copyWith(isLoading: true));
    final data = _getCurrentUserInfoUseCase.execute(const GetUserInfoInput());
    emit(state.copyWith(user: data.userInfo, isLoading: false));
  }

  _logout(_Logout event, Emitter<ProfileState> emit) {
    runBlocCatching(action: () async {
      await _logoutUserUseCase.execute(LogoutInput());
      getIt<AppRootRouter>().replaceAll([AuthenticationRoute()]);
      // emit(const ProfileState.logout());
    }, doOnError: (e) async {
      // emit(ProfileState.error(e.toString()));
    });
  }
}
