part of 'student_routes_bloc.dart';

@freezed
sealed class StudentRoutesState with _$StudentRoutesState {
  const factory StudentRoutesState.initial() = Initial;
  const factory StudentRoutesState.loading() = Loading;
  const factory StudentRoutesState.loaded({required Routes? routeDetail}) = Loaded;
  const factory StudentRoutesState.error({required String message}) = Error;
}
