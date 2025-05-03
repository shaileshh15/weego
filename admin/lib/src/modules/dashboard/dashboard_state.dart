part of 'dashboard_bloc.dart';

@freezed
class DashboardState with _$DashboardState {
  const factory DashboardState.initial(
      bool navBarCollapsed,
      String selectedPage,
      String subRouteOption,
      List<String> subRouteInfo,
      ) = _Initial;
}
