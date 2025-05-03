// Stateless widget that uses the controller
import 'dart:async';
import 'dart:convert';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

// Generic class to handle dropdowns with external API suggestions
class SearchDropdown<T> extends StatelessWidget {
  final String label;
  final String hint;
  final Function(T) onSelected;
  final Function(String) onSearchChanged;
  final List<T> suggestions;
  final bool isLoading;
  final String Function(T) displayStringForOption;
  final T? selectedItem;
  final TextEditingController searchController;

  final bool enabled;

  const SearchDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.onSelected,
    required this.onSearchChanged,
    required this.suggestions,
    required this.isLoading,
    required this.displayStringForOption,
    required this.searchController,
    this.selectedItem, this.enabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField2<T>(
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        hintText: suggestions.isEmpty && !isLoading ? 'Type to search' : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      hint: Text(hint),
      items: suggestions.isNotEmpty
          ? suggestions
              .map((item) => DropdownMenuItem<T>(
                    value: item,
                    child: Text(
                      displayStringForOption(item),
                      style: const TextStyle(fontSize: 14),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ))
              .toList()
          : <DropdownMenuItem<T>>[],
      value: selectedItem,
      onChanged: (value) {
        if (value != null) {
          onSelected(value);
        }
      },
      buttonStyleData: ButtonStyleData(
        height: 50,
        padding: EdgeInsets.only(right: 8),
        decoration: BoxDecoration(
          color: enabled ? null : Colors.grey.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      iconStyleData: const IconStyleData(
        icon: Icon(Icons.arrow_drop_down),
        iconSize: 24,
      ),
      dropdownStyleData: DropdownStyleData(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
        ),
        scrollbarTheme: ScrollbarThemeData(
          radius: const Radius.circular(8),
          thickness: WidgetStateProperty.all(4),
          thumbVisibility: WidgetStateProperty.all(true),
        ),
        maxHeight: 300,
      ),
      menuItemStyleData: const MenuItemStyleData(
        height: 40,
        padding: EdgeInsets.symmetric(horizontal: 16),
      ),
      // Custom dropdown search widget
      dropdownSearchData: DropdownSearchData<T>(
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
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : TextFormField(
                  controller: searchController,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    hintText: 'Search for items...',
                    hintStyle: const TextStyle(fontSize: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onChanged: onSearchChanged,
                ),
        ),
        searchMatchFn: (item, searchValue) {
          return displayStringForOption(item.value as T)
              .toLowerCase()
              .contains(searchValue.toLowerCase());
        },
      ),
      openWithLongPress: false,
      onMenuStateChange: (isOpen) {
        if (isOpen && suggestions.isEmpty && !isLoading) {
          // Trigger search with current text when opening an empty dropdown
          onSearchChanged(searchController.text);
        }
      },
    );
  }
}

class ApiSearchDropdown1 extends StatelessWidget {
  final String label;
  final String hint;
  final Function(String) onSelected;

  ApiSearchDropdown1({
    super.key,
    required this.label,
    required this.hint,
    required this.onSelected,
  });

  // Using ValueNotifier to maintain state in a stateless widget
  final ValueNotifier<List<String>> _itemsNotifier =
      ValueNotifier<List<String>>([]);
  final ValueNotifier<bool> _isLoadingNotifier = ValueNotifier<bool>(false);
  final TextEditingController _textEditingController = TextEditingController();
  Timer? _debounce;
  String? _selectedValue;

  // Fetch suggestions from API
  Future<void> _fetchSuggestions(String query) async {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.isEmpty) {
        _itemsNotifier.value = [];
        _isLoadingNotifier.value = false;
        return;
      }

      _isLoadingNotifier.value = true;

      try {
        // Replace with your actual API endpoint
        final response = await http.get(
          Uri.parse('https://api.example.com/search?q=$query'),
        );

        if (response.statusCode == 200) {
          // Parse the response according to your API structure
          final List<dynamic> data = json.decode(response.body);
          _itemsNotifier.value =
              data.map((item) => item['name'].toString()).toList();
        } else {
          _itemsNotifier.value = [];
        }
      } catch (e) {
        _itemsNotifier.value = [];
      }

      _isLoadingNotifier.value = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<String>>(
      valueListenable: _itemsNotifier,
      builder: (context, items, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: _isLoadingNotifier,
          builder: (context, isLoading, _) {
            return DropdownButtonFormField2<String>(
              isExpanded: true,
              decoration: InputDecoration(
                labelText: label,
                contentPadding: const EdgeInsets.symmetric(vertical: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              hint: Text(hint),
              items: items
                  .map((item) => DropdownMenuItem<String>(
                        value: item,
                        child: Text(
                          item,
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                  .toList(),
              value: _selectedValue,
              onChanged: (value) {
                if (value != null) {
                  _selectedValue = value;
                  _textEditingController.text = value;
                  onSelected(value);
                }
              },
              buttonStyleData: const ButtonStyleData(
                height: 50,
                padding: EdgeInsets.only(right: 8),
              ),
              iconStyleData: const IconStyleData(
                icon: Icon(Icons.arrow_drop_down),
                iconSize: 24,
              ),
              dropdownStyleData: DropdownStyleData(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                scrollbarTheme: ScrollbarThemeData(
                  radius: const Radius.circular(8),
                  thickness: MaterialStateProperty.all(4),
                  thumbVisibility: MaterialStateProperty.all(true),
                ),
                maxHeight: 300,
              ),
              menuItemStyleData: const MenuItemStyleData(
                height: 40,
                padding: EdgeInsets.symmetric(horizontal: 16),
              ),
              // Custom dropdown search widget
              dropdownSearchData: DropdownSearchData<String>(
                searchController: _textEditingController,
                searchInnerWidgetHeight: 50,
                searchInnerWidget: Container(
                  height: 50,
                  padding: const EdgeInsets.only(
                    top: 8,
                    bottom: 4,
                    right: 8,
                    left: 8,
                  ),
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : TextFormField(
                          controller: _textEditingController,
                          decoration: InputDecoration(
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            hintText: 'Search for items...',
                            hintStyle: const TextStyle(fontSize: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onChanged: (value) {
                            _fetchSuggestions(value);
                          },
                        ),
                ),
                searchMatchFn: (item, searchValue) {
                  return item.value.toString().toLowerCase().contains(
                        searchValue.toLowerCase(),
                      );
                },
              ),
              onMenuStateChange: (isOpen) {
                if (isOpen) {
                  // Initialize search field with current value
                  _textEditingController.text = _selectedValue ?? '';
                  if (_textEditingController.text.isNotEmpty) {
                    _fetchSuggestions(_textEditingController.text);
                  }
                }
              },
            );
          },
        );
      },
    );
  }
}

class SearchableDropdown extends StatelessWidget {
  final String label;
  final String hint;
  final Function(String) onSelected;
  final SearchDropdownController controller;

  const SearchableDropdown({
    Key? key,
    required this.label,
    required this.hint,
    required this.onSelected,
    required this.controller,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return DropdownButtonFormField2<String>(
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            contentPadding:
                const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          hint: Text(hint),
          items: controller.suggestions.map((item) {
            return DropdownMenuItem(
              value: item,
              child: Text(item, overflow: TextOverflow.ellipsis),
            );
          }).toList(),
          value: controller.selectedItem,
          onChanged: (value) {
            if (value != null) {
              controller.selectItem(value);
              onSelected(value);
            }
          },
          // searchController: controller.searchController,
          // searchInnerWidget: Padding(
          //   padding: const EdgeInsets.only(
          //     top: 8,
          //     bottom: 4,
          //     right: 8,
          //     left: 8,
          //   ),
          //   child: TextFormField(
          //     controller: controller.searchController,
          //     decoration: InputDecoration(
          //       isDense: true,
          //       contentPadding: const EdgeInsets.symmetric(
          //         horizontal: 10,
          //         vertical: 8,
          //       ),
          //       hintText: 'Search for item...',
          //       hintStyle: const TextStyle(fontSize: 14),
          //       border: OutlineInputBorder(
          //         borderRadius: BorderRadius.circular(8),
          //       ),
          //     ),
          //     onChanged: (value) {
          //       controller.fetchSuggestions(value);
          //     },
          //   ),
          // ),
          // searchMatchFn: (item, searchValue) {
          //   return item.value.toString().toLowerCase().contains(searchValue.toLowerCase());
          // },
          dropdownSearchData: DropdownSearchData(
            searchController: controller.searchController,
            searchInnerWidgetHeight: 50,
            searchInnerWidget: controller.isLoading
                ? const Center(child: CircularProgressIndicator())
                : null,
            searchMatchFn: (item, searchValue) {
              return item.value
                  .toString()
                  .toLowerCase()
                  .contains(searchValue.toLowerCase());
            },
          ),
          onMenuStateChange: (isOpen) {
            if (isOpen) {
              controller.fetchSuggestions(controller.searchController.text);
            }
          },
          buttonStyleData: const ButtonStyleData(
            height: 50,
            padding: EdgeInsets.only(left: 14, right: 14),
          ),
          dropdownStyleData: DropdownStyleData(
            maxHeight: 300,
            padding: null,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
            ),
            scrollbarTheme: ScrollbarThemeData(
              radius: const Radius.circular(40),
              thickness: MaterialStateProperty.all(6),
              thumbVisibility: MaterialStateProperty.all(true),
            ),
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 40,
            padding: EdgeInsets.only(left: 14, right: 14),
          ),
        );
      },
    );
  }
}

// Controller that manages the state outside the widget
class SearchDropdownController extends ChangeNotifier {
  final TextEditingController searchController = TextEditingController();
  List<String> suggestions = [];
  bool isLoading = false;
  String? selectedItem;
  Timer? _debounce;

  // Fetch suggestions from API
  Future<void> fetchSuggestions(String query) async {
    if (_debounce?.isActive ?? false) _debounce?.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () async {
      if (query.isEmpty) {
        suggestions = [];
        isLoading = false;
        notifyListeners();
        return;
      }

      isLoading = true;
      notifyListeners();

      try {
        // Replace with your actual API endpoint
        final response = await http.get(
          Uri.parse('https://api.example.com/search?q=$query'),
        );

        if (response.statusCode == 200) {
          // Parse the response according to your API structure
          final List<dynamic> data = json.decode(response.body);
          suggestions = data.map((item) => item['name'].toString()).toList();
        } else {
          suggestions = [];
        }
      } catch (e) {
        suggestions = [];
      }

      isLoading = false;
      notifyListeners();
    });
  }

  void selectItem(String? value) {
    selectedItem = value;
    if (value != null) {
      searchController.text = value;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }
}
