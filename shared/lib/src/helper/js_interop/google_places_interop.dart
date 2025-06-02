// import 'dart:js_interop';
// import 'dart:js_interop_unsafe';
// import 'package:flutter/material.dart';
//
// @JS('google.maps.places.AutocompleteService')
// @staticInterop
// class AutocompleteService {
//   external factory AutocompleteService();
//   external void getPlacePredictions(AutocompleteRequest request, JSFunction callback);
// }
//
// @JS()
// @anonymous
// @staticInterop
// class AutocompleteRequest {
//   external factory AutocompleteRequest({required JSString input});
// }
//
// @JS()
// @anonymous
// @staticInterop
// class Prediction {
//   external JSString get description;
// }
//
// extension AutocompleteServiceExtensions on AutocompleteService {
//   external void getPlacePredictions(AutocompleteRequest request, JSFunction callback);
// }
//
// // JS utils
// @JS('Object.prototype.hasOwnProperty')
// external bool _hasOwnProperty(JSObject obj, JSAny name);
//
// extension JSObjectUtils on JSAny? {
//   bool hasProperty(String name) {
//     if (this == null || this is! JSObject) return false;
//     return _hasOwnProperty(this as JSObject, name.toJS);
//   }
//
//   JSAny? getProperty(String name) {
//     if (this == null || this is! JSObject) return null;
//     return (this as JSObject).getProperty(name.toJS);
//   }
// }
//
//
//
// // @JS('google.maps.places')
// // library google_places;
// //
// // import 'package:js/js.dart';
// //
// // @JS()
// // class AutocompleteService {
// //   external void getPlacePredictions(
// //       AutocompleteRequest request,
// //       void Function(List<Prediction> results, String status) callback,
// //       );
// // }
// //
// // @JS()
// // @anonymous
// // class AutocompleteRequest {
// //   external String get input;
// //   external factory AutocompleteRequest({String input});
// // }
// //
// // @JS()
// // @anonymous
// // class Prediction {
// //   external String get description;
// //   external String get place_id;
// // }
// //
// // @JS('google.maps.places.AutocompleteService')
// // external AutocompleteService createAutocompleteService();
