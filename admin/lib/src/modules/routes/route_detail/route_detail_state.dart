// route_detail_state.dart
part of 'route_detail_page.dart';

@freezed
sealed class RouteDetailState with _$RouteDetailState {
  const factory RouteDetailState.initial() = Initial;
  const factory RouteDetailState.loading() = Loading;
  const factory RouteDetailState.loaded({required Routes routeDetail}) = Loaded;
  const factory RouteDetailState.error({required String message}) = Error;
}