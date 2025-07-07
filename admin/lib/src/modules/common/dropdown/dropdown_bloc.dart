import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'dropdown_event.dart';

part 'dropdown_state.dart';

part 'dropdown_bloc.freezed.dart';

// dropdown_bloc.dart
class DropdownBloc<T> extends Bloc<DropdownEvent<T>, DropdownState<T>> {
  DropdownBloc({List<T>? initialItems, T? initialSelection})
      : super(DropdownState.initial()) {
    on<ItemSelected<T>>(_onItemSelected);
    on<LoadItems<T>>(_onLoadItems);
    on<ClearSelection<T>>(_onClearSelection);

    if (initialItems != null) {
      add(DropdownEvent.loadItems(initialItems));
    }

    if (initialSelection != null) {
      add(DropdownEvent.itemSelected(initialSelection));
    }
  }

  void _onItemSelected(ItemSelected<T> event, Emitter<DropdownState<T>> emit) {
    emit(state.copyWith(selectedItem: event.item));
  }

  void _onLoadItems(LoadItems<T> event, Emitter<DropdownState<T>> emit) {
    emit(state.copyWith(items: event.items));
  }

  void _onClearSelection(
      ClearSelection<T> event, Emitter<DropdownState<T>> emit) {
    emit(state.copyWith(selectedItem: null));
  }
}
