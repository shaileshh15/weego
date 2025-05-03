import 'package:auto_route/auto_route.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'dashboard_event.dart';

part 'dashboard_state.dart';

part 'dashboard_bloc.freezed.dart';

@Injectable()
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc() : super(const DashboardState.initial(false, "", "", [])) {
    on<DashboardEvent>((event, emit) async {
      await event.map(
        started: (e) async => _initial(e, emit),
        subRouteForWeb: (e) async => _updateSubRoute(e, emit),
        changeNavbarState: (e) async => _changeNavbarState(e, emit),
      );
    });
  }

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
}
