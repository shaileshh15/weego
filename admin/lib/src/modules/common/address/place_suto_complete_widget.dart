
// lib/services/places_js_interop.dart
import 'dart:js_interop';
// lib/services/google_places_service.dart
import 'dart:js_interop';
import 'dart:async';
// lib/widgets/places_autocomplete_widget.dart
import 'package:flutter/material.dart';
// import '../services/google_places_service.dart';
// import 'places_js_interop.dart';

// Define the JavaScript interop interfaces
@JS()
@staticInterop
class PlacesService {}

@JS()
@staticInterop
class AutocompleteService {}

@JS()
@staticInterop
class PlacesServiceStatus {}

@JS()
@staticInterop
class AutocompletePrediction {}

@JS()
@staticInterop
class PlaceDetailsRequest {}

@JS()
@staticInterop
class PlaceResult {}

@JS()
@staticInterop
class AutocompleteRequest {}

// Extensions for accessing properties and methods
extension PlacesServiceExtension on PlacesService {
  external void getDetails(
      PlaceDetailsRequest request,
      JSFunction callback,
      );
}

extension AutocompleteServiceExtension on AutocompleteService {
  external void getPlacePredictions(
      AutocompleteRequest request,
      JSFunction callback,
      );
}

extension AutocompletePredictionExtension on AutocompletePrediction {
  external String get description;
  external String get place_id;
  external JSArray get terms;
}

extension PlaceResultExtension on PlaceResult {
  external String get name;
  external String get formatted_address;
  external String get place_id;
  external JSObject get geometry;
}

// Global JavaScript objects
@JS('google.maps.places.PlacesService')
external PlacesService createPlacesService(JSObject map);

@JS('google.maps.places.AutocompleteService')
external AutocompleteService createAutocompleteService();

@JS('google.maps.places.PlacesServiceStatus.OK')
external String get placesServiceStatusOK;

@JS('google.maps.Map')
external JSObject createMap(JSObject element, JSObject options);

@JS('document.createElement')
external JSObject createElement(String tagName);



class GooglePlacesService {
  late PlacesService _placesService;
  late AutocompleteService _autocompleteService;
  bool _isInitialized = false;

  GooglePlacesService() {
    _initializeServices();
  }

  void _initializeServices() {
    try {
      // // Create a dummy div element for the map (required by PlacesService)
      // final mapDiv = createElement('div');
      //
      // // Create map options
      // final mapOptions = <String, dynamic>{
      //   'center': {'lat': 0, 'lng': 0},
      //   'zoom': 15,
      // }.jsify();

      // Initialize map and places service
      //final map = createMap(mapDiv, mapOptions as JSObject);
     // _placesService = createPlacesService(map);
      _autocompleteService = createAutocompleteService();

      _isInitialized = true;
    } catch (e) {
      print('Error initializing Google Places Service: $e');
      _isInitialized = false;
    }
  }

  Future<List<PlacePrediction>> getAutocompletePredictions(String input) async {
    if (!_isInitialized) {
      throw Exception('Google Places Service not initialized');
    }

    final completer = Completer<List<PlacePrediction>>();

    // Create request object
    final request = <String, dynamic>{
      'input': input,
      'types': ['establishment', 'geocode'],
    }.jsify();

    // Create callback function
    final callback = (JSArray? predictions, String status) {
      if (status == placesServiceStatusOK && predictions != null) {
        final List<PlacePrediction> results = [];

        for (int i = 0; i < predictions.length; i++) {
          final prediction = predictions[i] as AutocompletePrediction;
          results.add(PlacePrediction(
            description: prediction.description,
            placeId: prediction.place_id,
          ));
        }

        completer.complete(results);
      } else {
        completer.completeError('Failed to get predictions: $status');
      }
    }.toJS;

    _autocompleteService.getPlacePredictions(
      request as AutocompleteRequest,
      callback,
    );

    return completer.future;
  }

  Future<PlaceDetails> getPlaceDetails(String placeId) async {
    if (!_isInitialized) {
      throw Exception('Google Places Service not initialized');
    }

    final completer = Completer<PlaceDetails>();

    // Create request object
    final request = <String, dynamic>{
      'placeId': placeId,
      'fields': ['name', 'formatted_address', 'place_id', 'geometry'],
    }.jsify();

    // Create callback function
    final callback = (PlaceResult? place, String status) {
      if (status == placesServiceStatusOK && place != null) {
        final geometry = place.geometry.dartify() as Map<String, dynamic>;
        final location = geometry['location'] as Map<String, dynamic>;

        completer.complete(PlaceDetails(
          name: place.name,
          formattedAddress: place.formatted_address,
          placeId: place.place_id,
          latitude: location['lat'] as double,
          longitude: location['lng'] as double,
        ));
      } else {
        completer.completeError('Failed to get place details: $status');
      }
    }.toJS;

    _placesService.getDetails(
      request as PlaceDetailsRequest,
      callback,
    );

    return completer.future;
  }
}

// Data models
class PlacePrediction {
  final String description;
  final String placeId;

  PlacePrediction({
    required this.description,
    required this.placeId,
  });
}

class PlaceDetails {
  final String name;
  final String formattedAddress;
  final String placeId;
  final double latitude;
  final double longitude;

  PlaceDetails({
    required this.name,
    required this.formattedAddress,
    required this.placeId,
    required this.latitude,
    required this.longitude,
  });
}



class PlacesAutocompleteWidget extends StatelessWidget {
  final String searchText;
  final List<PlacePrediction> predictions;
  final bool isLoading;
  final Function(String) onTextChanged;
  final Function(PlacePrediction) onPredictionSelected;
  final TextEditingController? controller;

  const PlacesAutocompleteWidget({
    Key? key,
    required this.searchText,
    required this.predictions,
    required this.isLoading,
    required this.onTextChanged,
    required this.onPredictionSelected,
    this.controller,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextField(
          controller: controller,
          onChanged: onTextChanged,
          decoration: InputDecoration(
            hintText: 'Search for a place...',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: isLoading
                ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : null,
            border: const OutlineInputBorder(),
          ),
        ),
        if (predictions.isNotEmpty)
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: predictions.length,
              itemBuilder: (context, index) {
                final prediction = predictions[index];
                return ListTile(
                  title: Text(prediction.description),
                  onTap: () => onPredictionSelected(prediction),
                );
              },
            ),
          ),
      ],
    );
  }
}

// Stateless widget for displaying place details
class PlaceDetailsWidget extends StatelessWidget {
  final PlaceDetails? placeDetails;

  const PlaceDetailsWidget({
    super.key,
    this.placeDetails,
  });

  @override
  Widget build(BuildContext context) {
    if (placeDetails == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Selected Place:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Name: ${placeDetails!.name}'),
                Text('Address: ${placeDetails!.formattedAddress}'),
                Text('Place ID: ${placeDetails!.placeId}'),
                Text('Latitude: ${placeDetails!.latitude}'),
                Text('Longitude: ${placeDetails!.longitude}'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
