part of 'add_attendee_bloc.dart';

@freezed
sealed class AddAttendeeState with _$AddAttendeeState {
  const factory AddAttendeeState({
    @Default(Attendee()) Attendee attendee,
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitting,
    @Default('') String errorMessage,
    @Default(false) bool isSuccess,
    @Default({}) Map<String, String> validationErrors,
  }) = _AddAttendeeState;
}
