import 'package:admin/src/navigation/app_router.dart';
import 'package:auto_route/auto_route.dart';
import 'package:domain/domain.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

part 'dashboard_event.dart';

part 'dashboard_state.dart';

part 'dashboard_bloc.freezed.dart';

@Injectable()
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._logoutUseCase)
      : super(const DashboardState.initial(false, "", "", [])) {
    on<DashboardEvent>((event, emit) async {
      await event.map(
        started: (e) async => _initial(e, emit),
        subRouteForWeb: (e) async => _updateSubRoute(e, emit),
        changeNavbarState: (e) async => _changeNavbarState(e, emit),
        logout: (e) async => _logout(e, emit),
      );
    });
  }

  final LogoutUseCase _logoutUseCase;

  _changeNavbarState(_ChangeNavbarState e, Emitter<DashboardState> emit) {
    emit(state.copyWith(navBarCollapsed: !e.collapseNavBarState));
  }

  _updateSubRoute(_SubRouteForWeb event, Emitter<DashboardState> emit) {
    emit(state.copyWith(
        subRouteOption: event.selectedPage,
        subRouteInfo: event.subRouteOptions));
  }

  _initial(_Started event, Emitter<DashboardState> emit) {
    emit(state.copyWith(selectedPage: event.selectedPage));
  }

  _logout(e, Emitter<DashboardState> emit) async {
    runBlocCatching(
        action: () async {
          await _logoutUseCase.execute(LogoutInput());
          getIt<AppRootRouter>().replaceAll([AuthenticationRoute()]);
        },
        doOnError: (e) async {});
  }
}
