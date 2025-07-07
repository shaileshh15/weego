part of 'dashboard_bloc.dart';

@freezed
sealed class DashboardState with _$DashboardState {
  const factory DashboardState.initial(
      bool navBarCollapsed,
      String selectedPage,
      String subRouteOption,
      List<String> subRouteInfo,
      ) = DashboardStateInitial;
}
