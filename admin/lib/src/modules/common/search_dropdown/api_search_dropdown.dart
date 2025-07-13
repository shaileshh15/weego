import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';

// Generic class for searchable dropdown with external API suggestions
class ApiSearchDropdown<T> extends StatefulWidget {
  final String label;
  final String hint;
  final Function(T) onSelected;
  final Function(String) onSearchChanged;
  final List<T> suggestions;
  final bool isLoading;
  final String Function(T) displayStringForOption;
  final T? selectedItem;
  final bool enabled;

  const ApiSearchDropdown({
    super.key,
    required this.label,
    required this.hint,
    required this.onSelected,
    required this.onSearchChanged,
    required this.suggestions,
    required this.isLoading,
    required this.displayStringForOption,
    this.selectedItem,
    this.enabled = true,
  });

  @override
  State<ApiSearchDropdown<T>> createState() => _ApiSearchDropdownState<T>();
}

class _ApiSearchDropdownState<T> extends State<ApiSearchDropdown<T>> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    // Initial value based on selection
    if (widget.selectedItem != null) {
      _searchController.text =
          widget.displayStringForOption(widget.selectedItem!);
    }
  }

  @override
  void didUpdateWidget(ApiSearchDropdown<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update controller text if selected item changes externally
    if (widget.selectedItem != oldWidget.selectedItem &&
        widget.selectedItem != null) {
      // Schedule the controller update for after the build phase to avoid setState during build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _searchController.text =
              widget.displayStringForOption(widget.selectedItem!);
        }
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Always visible search field
        TextFormField(
          controller: _searchController,
          focusNode: _focusNode,
          enabled: widget.enabled,
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Show clear button if there's text
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: widget.enabled
                        ? () {
                            _searchController.clear();
                            widget.onSearchChanged('');
                            setState(() {});
                          }
                        : null,
                  ),
                // Loading indicator or dropdown toggle
                widget.isLoading
                    ? const Padding(
                        padding: EdgeInsets.only(right: 12),
                        child: SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2)),
                      )
                    : IconButton(
                        icon: Icon(
                          _isDropdownOpen
                              ? Icons.arrow_drop_up
                              : Icons.arrow_drop_down,
                        ),
                        onPressed: widget.enabled
                            ? () {
                                setState(() {
                                  _isDropdownOpen = !_isDropdownOpen;
                                  if (_isDropdownOpen) {
                                    // Trigger search on opening if needed
                                    widget.onSearchChanged(
                                        _searchController.text);
                                  }
                                });
                              }
                            : null,
                      ),
              ],
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 12,
              horizontal: 16,
            ),
          ),
          onChanged: (value) {
            widget.onSearchChanged(value);
            setState(() {
              // Open dropdown when typing
              if (!_isDropdownOpen && value.isNotEmpty) {
                _isDropdownOpen = true;
              }
            });
          },
          onTap: () {
            if (widget.enabled && !_isDropdownOpen) {
              setState(() {
                _isDropdownOpen = true;
              });
              // Trigger search with current text
              widget.onSearchChanged(_searchController.text);
            }
          },
        ),

        // Dropdown suggestions
        if (_isDropdownOpen && widget.enabled)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            margin: const EdgeInsets.only(top: 4),
            constraints: const BoxConstraints(maxHeight: 250),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.2),
                  spreadRadius: 1,
                  blurRadius: 3,
                )
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: widget.isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(16.0),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : widget.suggestions.isEmpty
                      ? ListTile(
                          title: Text(
                            _searchController.text.isEmpty
                                ? 'Type to search'
                                : 'No results found',
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          shrinkWrap: true,
                          itemCount: widget.suggestions.length,
                          itemBuilder: (context, index) {
                            final item = widget.suggestions[index];
                            final bool isSelected = widget.selectedItem == item;

                            return InkWell(
                              onTap: () {
                                _searchController.text =
                                    widget.displayStringForOption(item);
                                widget.onSelected(item);
                                setState(() {
                                  _isDropdownOpen = false;
                                });
                                _focusNode.unfocus();
                              },
                              child: Container(
                                color: isSelected ? Colors.grey.shade100 : null,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        widget.displayStringForOption(item),
                                        style: TextStyle(
                                          fontWeight: isSelected
                                              ? FontWeight.bold
                                              : null,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      const Icon(Icons.check,
                                          color: Colors.green),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          ),
      ],
    );
  }
}
