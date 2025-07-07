// Alternative simplified implementation using direct JavaScript evaluation
// lib/services/simple_google_places_service.dart
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:shared/shared.dart';

class SimplePlaceSuggestion {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  SimplePlaceSuggestion({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  factory SimplePlaceSuggestion.fromJson(Map<String, dynamic> json) {
    return SimplePlaceSuggestion(
      placeId: json['place_id'] ?? '',
      description: json['description'] ?? '',
      mainText: json['structured_formatting']?['main_text'] ?? json['main_text'] ?? '',
      secondaryText: json['structured_formatting']?['secondary_text'] ?? json['secondary_text'] ?? '',
    );
  }
}

class SimpleGooglePlacesService with LogMixin {
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    await _loadGoogleMapsAPI();
    _isInitialized = true;
  }

  static Future<void> _loadGoogleMapsAPI() async {
    final isLoaded = _executeJS('!!(window.google && window.google.maps && window.google.maps.places)');

    if (isLoaded == true) {
      print('Google Maps API already loaded');
      return;
    }

    print('Loading Google Maps API...');

    final loadScript = '''
      new Promise((resolve, reject) => {
        const script = document.createElement('script');
        script.src = 'https://maps.googleapis.com/maps/api/js?key=${GoogleConstant.googlePlaceApikey}&libraries=places&v=weekly';
        script.async = true;
        script.onload = () => {
          console.log('Google Maps script loaded');
          setTimeout(() => {
            if (window.google && window.google.maps && window.google.maps.places) {
              console.log('Google Maps API ready');
              resolve(true);
            } else {
              reject(new Error('Google Maps API not ready'));
            }
          }, 100);
        };
        script.onerror = () => reject(new Error('Failed to load script'));
        document.head.appendChild(script);
      })
    ''';

    try {
      await _executeJSPromise(loadScript);
      print('Google Maps API loaded successfully');
    } catch (e) {
      throw Exception('Failed to load Google Maps API: $e');
    }
  }

  static Future<List<SimplePlaceSuggestion>> getPlaceSuggestions(String input) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (input.trim().isEmpty) return [];

    try {
      // Implementation directly following the official example
      final jsCode = '''
      (function() {
        return new Promise((resolve, reject) => {
          try {
            const service = new google.maps.places.AutocompleteService();
            
            service.getPlacePredictions(
              {
                input: "${input.replaceAll('"', '\\"')}",
                componentRestrictions: { country: ["in"] },
                fields: ["name", "formatted_address"]
              },
              (predictions, status) => {
                if (status !== google.maps.places.PlacesServiceStatus.OK || !predictions) {
                  console.log("Autocomplete status:", status);
                  resolve([]);
                  return;
                }
                
                console.log("Raw predictions:", predictions);
                
                const results = predictions.map(prediction => ({
                  place_id: prediction.place_id || "",
                  description: prediction.description || "",
                  structured_formatting: {
                    main_text: prediction.structured_formatting?.main_text || "",
                    secondary_text: prediction.structured_formatting?.secondary_text || ""
                  }
                }));
                
                console.log("Formatted results:", results);
                resolve(results);
              }
            );
          } catch (error) {
            console.error("JavaScript error in getPlaceSuggestions:", error);
            reject(error);
          }
        });
      })()
      ''';

      final result = await _executeJSPromise(jsCode);

      if (result is List) {
        return result.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          return SimplePlaceSuggestion.fromJson(map);
        }).toList();
      }

      return [];
    } catch (e) {
      print('Error getting place suggestions: $e');
      return [];
    }
  }

  static dynamic _executeJS(String code) {
    try {
      final result = (globalContext['eval'] as JSFunction).callAsFunction(null, code.toJS);
      return _convertJSValue(result);
    } catch (e) {
      print('JavaScript execution error: $e');
      return null;
    }
  }

  static Future<dynamic> _executeJSPromise(String code) async {
    try {
      final jsPromise = (globalContext['eval'] as JSFunction).callAsFunction(null, code.toJS);

      if (jsPromise == null || !jsPromise.isA<JSPromise>()) {
        throw Exception('JavaScript did not return a Promise');
      }

      final result = await (jsPromise as JSPromise).toDart;
      return _convertJSValue(result);
    } catch (e) {
      print('JavaScript promise error: $e');
      rethrow;
    }
  }

  static dynamic _convertJSValue(JSAny? value) {
    if (value == null) return null;

    if (value.isA<JSString>()) {
      return (value as JSString).toDart;
    } else if (value.isA<JSNumber>()) {
      return (value as JSNumber).toDartDouble;
    } else if (value.isA<JSBoolean>()) {
      return (value as JSBoolean).toDart;
    } else if (value.isA<JSArray>()) {
      final jsArray = value as JSArray;
      final List<dynamic> dartList = [];
      for (int i = 0; i < jsArray.length; i++) {
        dartList.add(_convertJSValue(jsArray[i]));
      }
      return dartList;
    } else {
      // Try to convert JSObject to Map
      try {
        final jsObject = value as JSObject;
        final Map<String, dynamic> dartMap = {};

        // Get all property names
        final propertyNames = _executeJS('Object.getOwnPropertyNames(arguments[0])') as List?;

        if (propertyNames != null) {
          for (final propName in propertyNames) {
            if (propName is String) {
              final propValue = _executeJS('arguments[0]["$propName"]');
              dartMap[propName] = propValue;
            }
          }
        }

        return dartMap;
      } catch (e) {
        return value.toString();
      }
    }
  }
}
/*import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:shared/shared.dart';

class SimplePlaceSuggestion {
  final String placeId;
  final String description;
  final String mainText;
  final String secondaryText;

  SimplePlaceSuggestion({
    required this.placeId,
    required this.description,
    required this.mainText,
    required this.secondaryText,
  });

  factory SimplePlaceSuggestion.fromJson(Map<String, dynamic> json) {
    return SimplePlaceSuggestion(
      placeId: json['place_id'] ?? '',
      description: json['description'] ?? '',
      mainText: json['structured_formatting']?['main_text'] ?? '',
      secondaryText: json['structured_formatting']?['secondary_text'] ?? '',
    );
  }
}

class SimpleGooglePlacesService {
  static const String _apiKey = 'YOUR_API_KEY_HERE'; // Replace with your API key
  static bool _isInitialized = false;

  static Future<void> initialize() async {
    if (_isInitialized) return;

    await _loadGoogleMapsAPI();
    _isInitialized = true;
  }

  static Future<void> _loadGoogleMapsAPI() async {
    final isLoaded = _executeJS('!!(window.google && window.google.maps && window.google.maps.places)');

    if (isLoaded == true) {
      print('Google Maps API already loaded');
      return;
    }

    print('Loading Google Maps API...');

    // Create a promise-based script loader
    final loadScript = '''
      new Promise((resolve, reject) => {
        const script = document.createElement('script');
        script.src = 'https://maps.googleapis.com/maps/api/js?key=${GoogleConstant.googlePlaceApikey}&libraries=places&v=weekly';
        script.async = true;
        script.onload = () => {
          console.log('Google Maps script loaded');
          // Wait a bit for the API to initialize
          setTimeout(() => {
            if (window.google && window.google.maps && window.google.maps.places) {
              console.log('Google Maps API ready');
              resolve(true);
            } else {
              reject(new Error('Google Maps API not ready'));
            }
          }, 100);
        };
        script.onerror = () => reject(new Error('Failed to load script'));
        document.head.appendChild(script);
      })
    ''';

    try {
      await _executeJSPromise(loadScript);
      print('Google Maps API loaded successfully');
    } catch (e) {
      throw Exception('Failed to load Google Maps API: $e');
    }
  }

  static Future<List<SimplePlaceSuggestion>> getPlaceSuggestions(String input) async {
    if (!_isInitialized) {
      await initialize();
    }

    if (input.trim().isEmpty) return [];

    try {
      final apiCheck = '''
      (function() {
        const apiInfo = {
          hasAutocompleteSuggestion: false,
          methods: [],
          apiVersion: ''
        };
        
        if (google?.maps?.places?.AutocompleteSuggestion) {
          apiInfo.hasAutocompleteSuggestion = true;
          const tempObj = new google.maps.places.AutocompleteSuggestion({input: ""});
          apiInfo.methods = Object.getOwnPropertyNames(Object.getPrototypeOf(tempObj));
        }
        
        apiInfo.apiVersion = google?.maps?.version || 'unknown';
        console.log("API Info:", apiInfo);
        return apiInfo;
      })()
    ''';

      final apiInfo = await _executeJSPromise(apiCheck);
      print('Google Maps API Info: $apiInfo');

      // Now use the appropriate implementation based on what's available
      final jsCode = '''
      new Promise((resolve, reject) => {
        try {
          // Use the best available method
          if (google.maps.places.AutocompleteSuggestion) {
            const suggestion = new google.maps.places.AutocompleteSuggestion({
              input: "$input"
            });
            
            // Check if fetch method exists (proper name might vary)
            if (typeof suggestion.fetch === 'function') {
              suggestion.fetch().then(response => {
                const results = response.suggestions.map(item => ({
                  place_id: item.placeId || '',
                  description: item.description || '',
                  structured_formatting: {
                    main_text: item.formattedText?.mainText || '',
                    secondary_text: item.formattedText?.secondaryText || ''
                  }
                }));
                resolve(results);
              }).catch(reject);
            } 
            else if (typeof suggestion.getPredictions === 'function') {
              suggestion.getPredictions().then(response => {
                const results = response.predictions.map(item => ({
                  place_id: item.placeId || '',
                  description: item.description || '',
                  structured_formatting: {
                    main_text: item.formattedText?.mainText || '',
                    secondary_text: item.formattedText?.secondaryText || ''
                  }
                }));
                resolve(results);
              }).catch(reject);
            }
            // Fallback to traditional AutocompleteService
            else {
              console.log("Falling back to AutocompleteService");
              const service = new google.maps.places.AutocompleteService();
              const sessionToken = new google.maps.places.AutocompleteSessionToken();
              
              service.getPlacePredictions({
                input: "$input",
                sessionToken: sessionToken
              }, (predictions, status) => {
                if (status === google.maps.places.PlacesServiceStatus.OK && predictions) {
                  const results = predictions.map(prediction => ({
                    place_id: prediction.place_id || '',
                    description: prediction.description || '',
                    structured_formatting: {
                      main_text: prediction.structured_formatting?.main_text || '',
                      secondary_text: prediction.structured_formatting?.secondary_text || ''
                    }
                  }));
                  resolve(results);
                } else {
                  resolve([]);
                }
              });
            }
          } 
          // Fallback if AutocompleteSuggestion is not available
          else {
            console.log("Using AutocompleteService");
            const service = new google.maps.places.AutocompleteService();
            const sessionToken = new google.maps.places.AutocompleteSessionToken();
            
            service.getPlacePredictions({
              input: "$input",
              sessionToken: sessionToken
            }, (predictions, status) => {
              if (status === google.maps.places.PlacesServiceStatus.OK && predictions) {
                const results = predictions.map(prediction => ({
                  place_id: prediction.place_id || '',
                  description: prediction.description || '',
                  structured_formatting: {
                    main_text: prediction.structured_formatting?.main_text || '',
                    secondary_text: prediction.structured_formatting?.secondary_text || ''
                  }
                }));
                resolve(results);
              } else {
                resolve([]);
              }
            });
          }
        } catch (error) {
          console.error('JavaScript error:', error);
          reject(error);
        }
      })
    ''';


      final result = await _executeJSPromise(jsCode);

      if (result is List) {
        return result.map((item) {
          final map = Map<String, dynamic>.from(item as Map);
          return SimplePlaceSuggestion.fromJson(map);
        }).toList();
      }

      return [];
    } catch (e) {
      print('Error getting place suggestions: $e');
      return [];
    }
  }

  static dynamic _executeJS(String code) {
    try {
      final result = (globalContext['eval'] as JSFunction).callAsFunction(null, code.toJS);
      return _convertJSValue(result);
    } catch (e) {
      print('JavaScript execution error: $e');
      return null;
    }
  }

  static Future<dynamic> _executeJSPromise(String code) async {
    try {
      final jsPromise = (globalContext['eval'] as JSFunction).callAsFunction(null, code.toJS) as JSPromise;
      final result = await jsPromise.toDart;
      return _convertJSValue(result);
    } catch (e) {
      print('JavaScript promise error: $e');
      rethrow;
    }
  }

  static dynamic _convertJSValue(JSAny? value) {
    if (value == null) return null;

    if (value.isA<JSString>()) {
      return (value as JSString).toDart;
    } else if (value.isA<JSNumber>()) {
      return (value as JSNumber).toDartDouble;
    } else if (value.isA<JSBoolean>()) {
      return (value as JSBoolean).toDart;
    } else if (value.isA<JSArray>()) {
      final jsArray = value as JSArray;
      final List<dynamic> dartList = [];
      for (int i = 0; i < jsArray.length; i++) {
        dartList.add(_convertJSValue(jsArray[i]));
      }
      return dartList;
    } else {
      // Try to convert JSObject to Map
      try {
        final jsObject = value as JSObject;
        final Map<String, dynamic> dartMap = {};

        // Get all property names
        final propertyNames = _executeJS('Object.getOwnPropertyNames(arguments[0])') as List?;

        if (propertyNames != null) {
          for (final propName in propertyNames) {
            if (propName is String) {
              final propValue = _executeJS('arguments[0]["$propName"]');
              dartMap[propName] = propValue;
            }
          }
        }

        return dartMap;
      } catch (e) {
        return value.toString();
      }
    }
  }
}
*/