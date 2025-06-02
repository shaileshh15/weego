// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import '../services/google_places_service.dart';
// import '../models/place_suggestion.dart';
//
// class PlacesAutocompleteDialog extends StatefulWidget {
//   final String? initialValue;
//   final String hintText;
//   final TextStyle? textStyle;
//   final InputDecoration? decoration;
//   final Duration debounceTime;
//
//   const PlacesAutocompleteDialog({
//     Key? key,
//     this.initialValue,
//     this.hintText = 'Search for a place...',
//     this.textStyle,
//     this.decoration,
//     this.debounceTime = const Duration(milliseconds: 500),
//   }) : super(key: key);
//
//   static Future<PlaceSuggestion?> show({
//     required BuildContext context,
//     String? initialValue,
//     String hintText = 'Search for a place...',
//     TextStyle? textStyle,
//     InputDecoration? decoration,
//     Duration debounceTime = const Duration(milliseconds: 500),
//   }) {
//     return showDialog<PlaceSuggestion>(
//       context: context,
//       builder: (context) => PlacesAutocompleteDialog(
//         initialValue: initialValue,
//         hintText: hintText,
//         textStyle: textStyle,
//         decoration: decoration,
//         debounceTime: debounceTime,
//       ),
//     );
//   }
//
//   @override
//   State<PlacesAutocompleteDialog> createState() => _PlacesAutocompleteDialogState();
// }
//
// class _PlacesAutocompleteDialogState extends State<PlacesAutocompleteDialog> {
//   final TextEditingController _controller = TextEditingController();
//   final FocusNode _focusNode = FocusNode();
//   List<PlaceSuggestion> _suggestions = [];
//   bool _isLoading = false;
//   String? _error;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller.text = widget.initialValue ?? '';
//     _controller.addListener(_onTextChanged);
//
//     // Initialize Google Places Service
//     GooglePlacesService.initialize().catchError((error) {
//       setState(() {
//         _error = 'Failed to initialize Google Places: $error';
//       });
//     });
//   }
//
//   @override
//   void dispose() {
//     _controller.removeListener(_onTextChanged);
//     _controller.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   void _onTextChanged() {
//     final text = _controller.text.trim();
//     if (text.isEmpty) {
//       setState(() {
//         _suggestions = [];
//         _error = null;
//       });
//       return;
//     }
//
//     // Debounce the search
//     Future.delayed(widget.debounceTime, () {
//       if (_controller.text.trim() == text && mounted) {
//         _searchPlaces(text);
//       }
//     });
//   }
//
//   Future<void> _searchPlaces(String query) async {
//     if (!mounted) return;
//
//     setState(() {
//       _isLoading = true;
//       _error = null;
//     });
//
//     try {
//       final suggestions = await GooglePlacesService.getPlaceSuggestions(query);
//       if (mounted) {
//         setState(() {
//           _suggestions = suggestions;
//           _isLoading = false;
//         });
//       }
//     } catch (error) {
//       if (mounted) {
//         setState(() {
//           _suggestions = [];
//           _isLoading = false;
//           _error = 'Error searching places: $error';
//         });
//       }
//     }
//   }
//
//   void _selectSuggestion(PlaceSuggestion suggestion) {
//     Navigator.of(context).pop(suggestion);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Container(
//         width: 400,
//         height: 500,
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // Header
//             Row(
//               children: [
//                 const Icon(Icons.location_on, color: Colors.blue),
//                 const SizedBox(width: 8),
//                 const Text(
//                   'Search Places',
//                   style: TextStyle(
//                     fontSize: 18,
//                     fontWeight: FontWeight.bold,
//                   ),
//                 ),
//                 const Spacer(),
//                 IconButton(
//                   onPressed: () => Navigator.of(context).pop(),
//                   icon: const Icon(Icons.close),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 16),
//
//             // Search TextField
//             TextField(
//               controller: _controller,
//               focusNode: _focusNode,
//               style: widget.textStyle,
//               decoration: widget.decoration ?? InputDecoration(
//                 hintText: widget.hintText,
//                 prefixIcon: const Icon(Icons.search),
//                 suffixIcon: _isLoading
//                     ? const Padding(
//                   padding: EdgeInsets.all(12.0),
//                   child: SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(strokeWidth: 2),
//                   ),
//                 )
//                     : _controller.text.isNotEmpty
//                     ? IconButton(
//                   onPressed: () {
//                     _controller.clear();
//                     _focusNode.requestFocus();
//                   },
//                   icon: const Icon(Icons.clear),
//                 )
//                     : null,
//                 border: const OutlineInputBorder(),
//                 focusedBorder: const OutlineInputBorder(
//                   borderSide: BorderSide(color: Colors.blue, width: 2),
//                 ),
//               ),
//               onSubmitted: (value) {
//                 if (_suggestions.isNotEmpty) {
//                   _selectSuggestion(_suggestions.first);
//                 }
//               },
//             ),
//             const SizedBox(height: 16),
//
//             // Results
//             Expanded(
//               child: _buildResults(),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildResults() {
//     if (_error != null) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.error_outline, size: 48, color: Colors.red),
//             const SizedBox(height: 16),
//             Text(
//               _error!,
//               textAlign: TextAlign.center,
//               style: const TextStyle(color: Colors.red),
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {
//                 if (_controller.text.trim().isNotEmpty) {
//                   _searchPlaces(_controller.text.trim());
//                 }
//               },
//               child: const Text('Retry'),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (_controller.text.trim().isEmpty) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.search, size: 48, color: Colors.grey),
//             SizedBox(height: 16),
//             Text(
//               'Start typing to search for places',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (_isLoading && _suggestions.isEmpty) {
//       return const Center(
//         child: CircularProgressIndicator(),
//       );
//     }
//
//     if (_suggestions.isEmpty && !_isLoading) {
//       return const Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(Icons.location_off, size: 48, color: Colors.grey),
//             SizedBox(height: 16),
//             Text(
//               'No places found',
//               style: TextStyle(color: Colors.grey),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return ListView.builder(
//       itemCount: _suggestions.length,
//       itemBuilder: (context, index) {
//         final suggestion = _suggestions[index];
//         return ListTile(
//           leading: const Icon(Icons.location_on, color: Colors.blue),
//           title: Text(
//             suggestion.mainText,
//             style: const TextStyle(fontWeight: FontWeight.w500),
//           ),
//           subtitle: suggestion.secondaryText.isNotEmpty
//               ? Text(
//             suggestion.secondaryText,
//             style: TextStyle(color: Colors.grey[600]),
//           )
//               : null,
//           onTap: () => _selectSuggestion(suggestion),
//           dense: true,
//         );
//       },
//     );
//   }
// }