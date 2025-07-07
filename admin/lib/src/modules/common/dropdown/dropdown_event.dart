part of 'dropdown_bloc.dart';

@freezed
class DropdownEvent<T> with _$DropdownEvent<T> {
  const factory DropdownEvent.itemSelected(T item) = ItemSelected;
  const factory DropdownEvent.loadItems(List<T> items) = LoadItems;
  const factory DropdownEvent.clearSelection() = ClearSelection;
}
