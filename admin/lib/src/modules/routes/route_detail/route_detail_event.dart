// route_detail_event.dart
part of 'route_detail_page.dart';

@freezed
sealed class RouteDetailEvent with _$RouteDetailEvent {
  const factory RouteDetailEvent.fetchRouteDetail({required int routeId}) = _FetchRouteDetail;
}