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
      switch (event) {
        case _Started e:
          await _initial(e, emit);
        case _SubRouteForWeb e:
          await _updateSubRoute(e, emit);
        case _ChangeNavbarState e:
          await _changeNavbarState(e, emit);
        case _Logout e:
          await _logout(e, emit);
      }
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
