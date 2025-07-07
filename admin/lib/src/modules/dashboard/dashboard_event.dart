part of 'dashboard_bloc.dart';

@freezed
class DashboardEvent with _$DashboardEvent {
  const factory DashboardEvent.started(String selectedPage) = _Started;

  const factory DashboardEvent.subRouteForWeb(
      String selectedPage, List<String> subRouteOptions) = _SubRouteForWeb;

  const factory DashboardEvent.changeNavbarState(bool collapseNavBarState) =
      _ChangeNavbarState;

  const factory DashboardEvent.logout() = _Logout;
}
