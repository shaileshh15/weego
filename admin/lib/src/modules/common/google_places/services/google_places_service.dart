// import 'dart:js_interop';
// import '../google_places_interop.dart';
// import '../models/place_suggestion.dart';
//
// class GooglePlacesService {
//   static const String _apiKey = 'YOUR_API_KEY_HERE'; // Replace with your API key
//
//   static bool _isInitialized = false;
//
//   static Future<void> initialize() async {
//     if (_isInitialized) return;
//
//     // Load Google Maps JavaScript API
//     await _loadGoogleMapsScript();
//     _isInitialized = true;
//   }
//
//   static Future<void> _loadGoogleMapsScript() async {
//     final script = '''
//       if (!window.google || !window.google.maps) {
//         const script = document.createElement('script');
//         script.src = 'https://maps.googleapis.com/maps/api/js?key=$_apiKey&libraries=places&callback=initMap';
//         script.async = true;
//         script.defer = true;
//         document.head.appendChild(script);
//
//         window.initMap = function() {
//           console.log('Google Maps API loaded');
//         };
//
//         return new Promise((resolve) => {
//           script.onload = resolve;
//         });
//       }
//     ''';
//
//     // Execute the script
//     final result = await executeJavaScript(script);
//
//     // Wait for Google Maps to be available
//     int attempts = 0;
//     while (attempts < 50) {
//       if (isGoogleMapsLoaded()) break;
//       await Future.delayed(Duration(milliseconds: 100));
//       attempts++;
//     }
//
//     if (!isGoogleMapsLoaded()) {
//       throw Exception('Failed to load Google Maps API');
//     }
//   }
//
//   static bool isGoogleMapsLoaded() {
//     return executeJavaScript('typeof google !== "undefined" && typeof google.maps !== "undefined"') as bool;
//   }
//
//   static Future<JSAny?> executeJavaScript(String script) async {
//     return (globalContext['eval'] as JSFunction).callAsFunction(null, script.toJS);
//   }
//
//   static Future<List<PlaceSuggestion>> getPlaceSuggestions(String input) async {
//     if (!_isInitialized) {
//       await initialize();
//     }
//
//     if (input.trim().isEmpty) return [];
//
//     try {
//       final request = AutocompleteSuggestionRequest(
//         input: input,
//         includedPrimaryTypes: ['establishment', 'geocode'].toJS.cast<JSString>(),
//       );
//
//       final autocompleteSuggestion = AutocompleteSuggestion(request);
//       final response = await autocompleteSuggestion.getSuggestions().toDart;
//
//       final suggestions = response.suggestions;
//       final List<PlaceSuggestion> result = [];
//
//       for (int i = 0; i < suggestions.length; i++) {
//         final prediction = suggestions[i];
//         result.add(PlaceSuggestion(
//           placeId: prediction.placeId,
//           description: prediction.description,
//           mainText: prediction.structuredFormatting.mainText,
//           secondaryText: prediction.structuredFormatting.secondaryText,
//         ));
//       }
//
//       return result;
//     } catch (e) {
//       print('Error getting place suggestions: $e');
//       return [];
//     }
//   }
// }