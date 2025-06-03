part of 'dropdown_bloc.dart';

@freezed
sealed class DropdownState<T> with _$DropdownState<T> {
  const factory DropdownState({
    required List<T> items,
    T? selectedItem,
    @Default(false) bool isLoading,
    String? errorMessage,
  }) = _DropdownState;

  factory DropdownState.initial() => DropdownState(items: []);
}
