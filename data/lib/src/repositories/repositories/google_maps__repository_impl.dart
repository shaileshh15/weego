// Repository with address components parsing
import 'dart:convert';
import 'package:domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

@Injectable(as: GoogleMapsRepository)
class GoogleMapsRepositoryImpl with LogMixin implements GoogleMapsRepository {
  final String apiKey = "AIzaSyCVfH11gvDSk75rFSG_A-Fpsp6iwkzOJ5E";
  final String baseUrl = 'https://maps.googleapis.com/maps/api/place';
  // https://places.googleapis.com/v1/places/ChIJj61dQgK6j4AR4GeTYWZsKWw?fields=id,displayName&key=YOUR_API_KEY
  GoogleMapsRepositoryImpl();

  @override
  Future<List<Place>> getPlaceSuggestions(String query) async {
    final url = '$baseUrl/autocomplete/json?input=$query&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);
      logD("data : - $data");
      if (data['status'] == 'OK') {
        final predictions = data['predictions'] as List;

        List<Place> places = [];
        for (var prediction in predictions) {
          final String placeId = prediction['place_id'];
          final placeDetails = await getPlaceDetails(placeId);
          places.add(placeDetails);
        }

        return places;
      } else {
        throw Exception('API Error: ${data['status']}');
      }
    } else {
      throw Exception('Failed to load place suggestions');
    }
  }

  @override
  Future<Place> getPlaceDetails(String placeId) async {
    final url = '$baseUrl/details/json?place_id=$placeId&fields=formatted_address,geometry,name,address_component&key=$apiKey';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['status'] == 'OK') {
        final result = data['result'];
        final addressComponents = result['address_components'] as List;

        // Parse address components
        String? streetNumber;
        String? street;
        String? city;
        String? state;
        String? zipCode;
        String? country;

        for (final component in addressComponents) {
          final types = component['types'] as List;

          if (types.contains('street_number')) {
            streetNumber = component['long_name'];
          } else if (types.contains('route')) {
            street = component['long_name'];
          } else if (types.contains('locality')) {
            city = component['long_name'];
          } else if (types.contains('administrative_area_level_1')) {
            state = component['short_name'];
          } else if (types.contains('postal_code')) {
            zipCode = component['long_name'];
          } else if (types.contains('country')) {
            country = component['long_name'];
          }
        }

        return Place(
          id: placeId,
          name: result['name'],
          address: result['formatted_address'],
          latitude: result['geometry']['location']['lat'],
          longitude: result['geometry']['location']['lng'],
          streetNumber: streetNumber,
          street: street,
          city: city,
          state: state,
          zipCode: zipCode,
          country: country,
        );
      } else {
        throw Exception('API Error: ${data['status']}');
      }
    } else {
      throw Exception('Failed to load place details');
    }
  }
}
