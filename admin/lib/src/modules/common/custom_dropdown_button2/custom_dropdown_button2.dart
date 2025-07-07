import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:shared/shared.dart';

class CustomDropdownButton2<T> extends StatelessWidget {
  CustomDropdownButton2({
    required this.hint,
    required this.value,
    required this.dropdownItems,
    required this.onChanged,
    this.selectedItemBuilder,
    this.hintAlignment,
    this.valueAlignment,
    this.buttonHeight,
    this.buttonWidth,
    this.buttonPadding,
    this.buttonDecoration,
    this.buttonElevation,
    this.icon,
    this.iconSize,
    this.iconEnabledColor,
    this.iconDisabledColor,
    this.itemHeight,
    this.itemPadding,
    this.dropdownHeight,
    this.dropdownWidth,
    this.dropdownPadding,
    this.dropdownDecoration,
    this.dropdownElevation,
    this.scrollbarRadius,
    this.scrollbarThickness,
    this.scrollbarAlwaysShow,
    this.offset = Offset.zero,
    super.key,
    required this.itemLabelGenerator,
    this.errorMessage,
    this.label,
    this.dropdownMaxHeight = 300,
    this.isSearchable = false,
    this.searchHint,
  });

  final String hint;
  final T? value;
  final List<T> dropdownItems;
  final ValueChanged<T?>? onChanged;
  final DropdownButtonBuilder? selectedItemBuilder;
  final String Function(T) itemLabelGenerator;
  final Alignment? hintAlignment;
  final Alignment? valueAlignment;
  final double? buttonHeight, buttonWidth;
  final EdgeInsetsGeometry? buttonPadding;
  final BoxDecoration? buttonDecoration;
  final int? buttonElevation;
  final Widget? icon;
  final double? iconSize;
  final Color? iconEnabledColor;
  final Color? iconDisabledColor;
  final double? itemHeight;
  final EdgeInsetsGeometry? itemPadding;
  final double? dropdownHeight, dropdownWidth;
  final EdgeInsetsGeometry? dropdownPadding;
  final BoxDecoration? dropdownDecoration;
  final int? dropdownElevation;
  final Radius? scrollbarRadius;
  final double? scrollbarThickness;
  final bool? scrollbarAlwaysShow;
  final Offset offset;
  final String? errorMessage;
  final String? label;
  final double dropdownMaxHeight;

  final bool isSearchable;
  final searchController = TextEditingController();

  final String? searchHint;

  @override
  Widget build(BuildContext context) {
    return IntrinsicWidth(
      stepWidth: fieldWidth(context.isDesktop),
      child: DropdownButtonFormField2<T>(
        //To avoid long text overflowing.
        isExpanded: true,
        decoration: InputDecoration(
            // Add Horizontal padding using menuItemStyleData.padding so it matches
            // the menu padding when button's width is not specified.
            errorBorder: errorMessage == null
                ? null
                : const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                    borderSide: BorderSide(color: Colors.red),
                  ),
            labelText: label,
            errorText: errorMessage,
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
            border: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            floatingLabelAlignment: FloatingLabelAlignment.start
            // Add more decoration..
            ),
        hint: Container(
          alignment: hintAlignment,
          child: Text(
            hint,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              fontSize: 14,
              color: Theme.of(context).hintColor,
            ),
          ),
        ),
        value: value,
        items: dropdownItems.map((item) {
          return DropdownMenuItem<T>(
            value: item,
            child: Text(
              itemLabelGenerator(item),
              style: const TextStyle(fontSize: 14),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: onChanged,
        selectedItemBuilder: selectedItemBuilder,
        style: TextStyle().descriptionStyle(context,
            color: context.theme.colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.w500),
        buttonStyleData: ButtonStyleData(
          padding: buttonPadding ?? const EdgeInsets.only(left: 8, right: 8),
          elevation: buttonElevation,
          height: 20,
        ),
        iconStyleData: IconStyleData(
          icon: icon ?? const Icon(Icons.arrow_drop_down_outlined),
          iconSize: iconSize ?? 24,
          iconEnabledColor: iconEnabledColor,
          iconDisabledColor: iconDisabledColor,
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
          //Max height for the dropdown menu & becoming scrollable if there are more items. If you pass Null it will take max height possible for the items.
          // width: dropdownWidth ?? 140,
          elevation: dropdownElevation ?? 8,
          //Null or Offset(0, 0) will open just under the button. You can edit as you want.
          offset: offset,
        ),
        menuItemStyleData: MenuItemStyleData(
          height: itemHeight ?? 35,
          padding: itemPadding ?? const EdgeInsets.only(left: 8, right: 8),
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
                      hintText:
                          searchHint ?? 'Search for ${label?.toLowerCase()}...',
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
      ),
    );
  }
}
