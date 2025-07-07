// Now, let's create our custom stateless dropdown widget
// custom_dropdown.dart
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared/shared.dart';

import 'dropdown_bloc.dart';

class CustomDropdown<T> extends StatelessWidget with LogMixin {
  final List<T> items;
  final T? initialValue;
  final String hint;
  final String label;
  final bool isRequired;
  final String? Function(T?)? validator;
  final void Function(T?)? onChanged;
  final String Function(T) itemLabelGenerator;
  final EdgeInsets? dropdownPadding;
  final double dropdownMaxHeight;
  final Widget? prefixIcon;
  final bool isSearchable;
  final String? searchHint;
  final String? errorText;

  const CustomDropdown({
    super.key,
    required this.items,
    this.initialValue,
    required this.hint,
    required this.label,
    this.isRequired = false,
    this.validator,
    this.onChanged,
    required this.itemLabelGenerator,
    this.dropdownPadding,
    this.dropdownMaxHeight = 300,
    this.prefixIcon,
    this.isSearchable = false,
    this.searchHint,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    logD("Error $errorText");
    return BlocProvider(
      create: (_) => DropdownBloc<T>(
        initialItems: items,
        initialSelection: initialValue,
      ),
      child: _DropdownContent<T>(
        hint: hint,
        label: label,
        isRequired: isRequired,
        validator: validator,
        onChanged: onChanged,
        itemLabelGenerator: itemLabelGenerator,
        dropdownPadding: dropdownPadding,
        dropdownMaxHeight: dropdownMaxHeight,
        prefixIcon: prefixIcon,
        isSearchable: isSearchable,
        searchHint: searchHint,
      ),
    );
  }
}

class _DropdownContent<T> extends StatelessWidget with LogMixin {
  final String hint;
  final String label;
  final bool isRequired;
  final String? Function(T?)? validator;
  final void Function(T?)? onChanged;
  final String Function(T) itemLabelGenerator;
  final EdgeInsets? dropdownPadding;
  final double dropdownMaxHeight;
  final Widget? prefixIcon;
  final bool isSearchable;
  final String? searchHint;
  final String? errorText;

  const _DropdownContent({
    super.key,
    required this.hint,
    required this.label,
    required this.isRequired,
    this.validator,
    this.onChanged,
    required this.itemLabelGenerator,
    this.dropdownPadding,
    required this.dropdownMaxHeight,
    this.prefixIcon,
    required this.isSearchable,
    this.searchHint,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final searchController = TextEditingController();

    return BlocBuilder<DropdownBloc<T>, DropdownState<T>>(
      builder: (context, state) {
        final bloc = context.read<DropdownBloc<T>>();
        logD("Error $errorText");
        return DropdownButtonFormField2<T>(
          isExpanded: true,
          decoration: InputDecoration(
            // Add Horizontal padding using menuItemStyleData.padding so it matches
            // the menu padding when button's width is not specified.
            errorBorder: state.errorMessage == null
                ? null
                : const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: Colors.red),
                  ),
            label: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Text(label),
            ),
            errorText: errorText,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            // Add more decoration..
          ),
          hint: Text(
            hint,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
            ),
          ),
          items: state.items.map((item) {
            return DropdownMenuItem<T>(
              value: item,
              child: Text(
                itemLabelGenerator(item),
                style: const TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          validator: validator,
          value: state.selectedItem,
          onChanged: (value) {
            if (value != null) {
              bloc.add(DropdownEvent.itemSelected(value));
              if (onChanged != null) onChanged!(value);
              context
                  .read<DropdownBloc<T>>()
                  .add(DropdownEvent.itemSelected(value));
            }
          },
          onSaved: (value) {
            // context
            //     .read<DropdownBloc<T>>()
            //     .add(DropdownEvent.itemSelected(value));
          },
          buttonStyleData: const ButtonStyleData(
            padding: EdgeInsets.only(right: 8),
          ),
          iconStyleData: const IconStyleData(
            icon: Icon(Icons.arrow_drop_down),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: dropdownMaxHeight,
            padding: dropdownPadding,
            useSafeArea: true,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
            ),
            scrollbarTheme: ScrollbarThemeData(
              radius: const Radius.circular(40),
              thickness: WidgetStateProperty.all(6),
              thumbVisibility: WidgetStateProperty.all(true),
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 40,
            padding: EdgeInsets.symmetric(horizontal: 16),
          ),
          dropdownSearchData: isSearchable
              ? DropdownSearchData(
                  searchController: searchController,
                  searchInnerWidgetHeight: 50,
                  searchInnerWidget: Container(
                    height: 50,
                    padding: const EdgeInsets.only(
                      top: 8,
                      bottom: 4,
                      right: 8,
                      left: 8,
                    ),
                    child: TextFormField(
                      expands: true,
                      maxLines: null,
                      controller: searchController,
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        hintText: searchHint ??
                            'Search for ${label.toLowerCase()}...',
                        hintStyle: const TextStyle(fontSize: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                  searchMatchFn: (item, searchValue) {
                    return itemLabelGenerator(item.value as T)
                        .toLowerCase()
                        .contains(searchValue.toLowerCase());
                  },
                )
              : null,
          selectedItemBuilder: (context) {
            return state.items.map(
              (item) {
                return Container(
                  alignment: AlignmentDirectional.centerStart,
                  child: Row(
                    children: [
                      if (prefixIcon != null) ...[
                        prefixIcon!,
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          itemLabelGenerator(item),
                          style: const TextStyle(
                            fontSize: 14,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ).toList();
          },
        );
        ;
      },
    );
  }
}
