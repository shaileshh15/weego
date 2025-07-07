// import 'dart:js_interop';
//
// // Direct constructor access
// @JS('google.maps.places.AutocompleteSuggestion')
// external JSFunction get AutocompleteSuggestionConstructor;
//
// @JS()
// extension type AutocompleteSuggestionRequest._(JSObject _) implements JSObject {
//   external factory AutocompleteSuggestionRequest({
//     required String input,
//     JSArray<JSString>? includedPrimaryTypes,
//     JSArray<JSString>? includedRegionCodes,
//     String? locationBias,
//     String? locationRestriction,
//     String? origin,
//     String? sessionToken,
//   });
// }
//
// @JS()
// extension type AutocompleteSuggestion._(JSObject _) implements JSObject {
//   external JSPromise<AutocompleteSuggestionResponse> getSuggestions();
// }
//
// @JS()
// extension type AutocompleteSuggestionResponse._(JSObject _) implements JSObject {
//   external JSArray<PlacePrediction> get suggestions;
// }
//
// @JS()
// extension type PlacePrediction._(JSObject _) implements JSObject {
//   external String get placeId;
//   external StructuredFormatting get structuredFormatting;
//   external String get description;
//   external JSArray<MatchedSubstring>? get matchedSubstrings;
//   external JSArray<PlaceType>? get types;
// }
//
// @JS()
// extension type StructuredFormatting._(JSObject _) implements JSObject {
//   external String get mainText;
//   external String get secondaryText;
//   external JSArray<MatchedSubstring>? get mainTextMatchedSubstrings;
//   external JSArray<MatchedSubstring>? get secondaryTextMatchedSubstrings;
// }
//
// @JS()
// extension type MatchedSubstring._(JSObject _) implements JSObject {
//   external int get offset;
//   external int get length;
// }
//
// @JS()
// extension type PlaceType._(JSObject _) implements JSObject {
//   external String get value;
// }
//
// // Helper function to create AutocompleteSuggestion instance
// AutocompleteSuggestion createAutocompleteSuggestion(AutocompleteSuggestionRequest request) {
//   return AutocompleteSuggestionConstructor.callAsConstructor(request) as AutocompleteSuggestion;
// }