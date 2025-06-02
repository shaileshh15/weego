// Simple widget implementation
// lib/widgets/simple_places_dialog.dart
import 'package:flutter/material.dart';
import 'package:shared/shared.dart';
import '../services/simple_google_places_service.dart';

class SimplePlacesDialog extends StatefulWidget with LogMixin {
  final String hintText;
  final String? initialValue;

  const SimplePlacesDialog({
    Key? key,
    this.hintText = 'Search for a place...',
    this.initialValue,
  }) : super(key: key);

  static Future<SimplePlaceSuggestion?> show(BuildContext context, {
    String hintText = 'Search for a place...',
    String? initialValue,
  }) {
    return showDialog<SimplePlaceSuggestion>(
      context: context,
      builder: (context) => SimplePlacesDialog(
        hintText: hintText,
        initialValue: initialValue,
      ),
    );
  }

  @override
  State<SimplePlacesDialog> createState() => _SimplePlacesDialogState();
}

class _SimplePlacesDialogState extends State<SimplePlacesDialog> with LogMixin {
  final TextEditingController _controller = TextEditingController();
  List<SimplePlaceSuggestion> _suggestions = [];
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialValue ?? '';
    _controller.addListener(_onTextChanged);
    _initializeService();
  }

  void _initializeService() async {
    try {
      await SimpleGooglePlacesService.initialize();
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Failed to initialize Google Places: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTextChanged() {
    final text = _controller.text.trim();
    if (text.isEmpty) {
      setState(() {
        _suggestions = [];
        _error = null;
      });
      return;
    }

    Future.delayed(const Duration(milliseconds: 500), () {
      if (_controller.text.trim() == text && mounted) {
        _searchPlaces(text);
      }
    });
  }

  Future<void> _searchPlaces(String query) async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final suggestions = await SimpleGooglePlacesService.getPlaceSuggestions(query);
      if (mounted) {
        setState(() {
          _suggestions = suggestions;
          _isLoading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _suggestions = [];
          _isLoading = false;
          _error = 'Search failed: $error';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 400,
        height: 500,
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Row(
              children: [
                const Icon(Icons.location_on, color: Colors.blue),
                const SizedBox(width: 8),
                const Text('Search Places', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Search field
            TextField(
              controller: _controller,
              decoration: InputDecoration(
                hintText: widget.hintText,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _isLoading
                    ? const Padding(
                  padding: EdgeInsets.all(12),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                )
                    : _controller.text.isNotEmpty
                    ? IconButton(
                  onPressed: () => _controller.clear(),
                  icon: const Icon(Icons.clear),
                )
                    : null,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            // Results
            Expanded(
              child: _buildResults(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResults() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _searchPlaces(_controller.text.trim()),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_controller.text.trim().isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('Start typing to search', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    if (_isLoading && _suggestions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_suggestions.isEmpty && !_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 48, color: Colors.grey),
            SizedBox(height: 16),
            Text('No places found', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    logD("suggestions : ${_suggestions.length}");
    return ListView.builder(
      itemCount: _suggestions.length,
      itemBuilder: (context, index) {
        final suggestion = _suggestions[index];
        logD("suggestions item : ${suggestion.mainText}");
        return ListTile(
          leading: const Icon(Icons.location_on, color: Colors.blue),
          title: Text(suggestion.mainText, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w500)),
          subtitle: suggestion.secondaryText.isNotEmpty
              ? Text(suggestion.secondaryText)
              : null,
          onTap: () => Navigator.pop(context, suggestion),
        );
      },
    );
  }
}