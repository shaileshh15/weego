// // import 'dart:async';
// // import 'package:flutter/material.dart';
// // import 'package:js/js.dart';
// // import 'package:shared/shared.dart';
//
// //
// // class PlacesSearchWidget extends StatelessWidget {
// //   final TextEditingController _controller = TextEditingController();
// //   final ValueNotifier<List<Prediction>> _predictions = ValueNotifier([]);
// //
// //   PlacesSearchWidget({super.key});
// //
// //   bool get isSdkLoaded {
// //     final js = JS.globalThis;
// //     return js.hasProperty('google') &&
// //         js.google.hasProperty('maps') &&
// //         js.google.maps.hasProperty('places');
// //   }
// //
// //
// //   void _onInputChanged(String input) {
// //     if (input.isEmpty) {
// //       _predictions.value = [];
// //       return;
// //     }
// //
// //     final service = createAutocompleteService();
// //     final request = AutocompleteRequest(input: input);
// //
// //     service.getPlacePredictions(
// //       request,
// //       allowInterop((List<Prediction>? results, String status) {
// //         if (status == 'OK' && results != null) {
// //           _predictions.value =
// //               List.generate(results.length, (i) => results[i]);
// //         } else {
// //           _predictions.value = [];
// //         }
// //       }),
// //     );
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Column(
// //       children: [
// //         TextField(
// //           controller: _controller,
// //           onChanged: _onInputChanged,
// //           decoration: const InputDecoration(
// //             hintText: 'Search for places...',
// //             border: OutlineInputBorder(),
// //           ),
// //         ),
// //         const SizedBox(height: 8),
// //         ConstrainedBox(
// //           constraints: const BoxConstraints(maxHeight: 300),
// //           child: ValueListenableBuilder<List<Prediction>>(
// //             valueListenable: _predictions,
// //             builder: (context, predictions, _) {
// //               return ListView.builder(
// //                 shrinkWrap: true,
// //                 itemCount: predictions.length,
// //                 itemBuilder: (context, index) {
// //                   final p = predictions[index];
// //                   return ListTile(
// //
// //                     title: Text(p.description),
// //                     onTap: () {
// //                       debugPrint('Selected: ${p.description}');
// //                       debugPrint('Place ID: ${p.place_id}');
// //                     },
// //                   );
// //                 },
// //               );
// //             },
// //           ),
// //         ),
// //       ],
// //     );
// //   }
// // }
//
// import 'dart:js_interop';
// import 'package:flutter/material.dart';
// // import 'google_places_interop.dart';
// import 'package:js/js.dart';
// import 'package:js/js_util.dart';
// import 'package:shared/shared.dart';
// import 'dart:js_interop';
// import 'dart:js_interop_unsafe'; // Needed for globalThis
//
// class GooglePlacesSearch extends StatelessWidget {
//   final TextEditingController _controller = TextEditingController();
//   final ValueNotifier<List<Prediction>> _results = ValueNotifier([]);
//
//   GooglePlacesSearch({super.key});
//
//   // bool get isSdkLoaded {
//   //   final js = JS.globalThis;
//   //   return js.hasProperty('google') &&
//   //       js.google.hasProperty('maps') &&
//   //       js.google.maps.hasProperty('places');
//   // }
//   bool get isSdkLoaded {
//     final global = globalThis;
//     if (!global.hasProperty('google')) return false;
//
//     final google = global.getProperty('google');
//     if (!google.hasProperty('maps')) return false;
//
//     final maps = google.getProperty('maps');
//     if (!maps.hasProperty('places')) return false;
//
//     return true;
//   }
//
//   void _onChanged(String input) {
//     if (!isSdkLoaded) {
//       debugPrint("Google Places SDK not loaded yet.");
//       return;
//     }
//
//     if (input.trim().isEmpty) {
//       _results.value = [];
//       return;
//     }
//
//     final service = createAutocompleteService();
//     service.getPlacePredictions(
//       AutocompleteRequest(input: input),
//       allowInterop((results, status) {
//         if (status == 'OK' && results != null) {
//           _results.value = List<Prediction>.from(results);
//         } else {
//           _results.value = [];
//         }
//       }),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         TextField(
//           controller: _controller,
//           onChanged: _onChanged,
//           decoration: const InputDecoration(
//             hintText: "Search for places...",
//             border: OutlineInputBorder(),
//           ),
//         ),
//         const SizedBox(height: 8),
//         Expanded(
//           child: ValueListenableBuilder<List<Prediction>>(
//             valueListenable: _results,
//             builder: (context, items, _) {
//               return ListView.builder(
//                 itemCount: items.length,
//                 itemBuilder: (_, index) {
//                   final item = items[index];
//                   return ListTile(
//                     title: Text(item.description),
//                     onTap: () {
//                       debugPrint("Place ID: ${item.place_id}");
//                     },
//                   );
//                 },
//               );
//             },
//           ),
//         ),
//       ],
//     );
//   }
// }
//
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