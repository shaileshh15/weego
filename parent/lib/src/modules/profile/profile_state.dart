part of 'profile_bloc.dart';

@freezed
abstract class ProfileState with _$ProfileState {
  const factory ProfileState({
    @Default(false) bool isLoading,
    @Default(false) bool isLogoutLoading,
    User? user,
    String? errorMessage,
  }) = _ProfileState;
}