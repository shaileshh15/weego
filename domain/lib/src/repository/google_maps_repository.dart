

import '../../domain.dart';

abstract class GoogleMapsRepository {

  Future<List<Place>> getPlaceSuggestions(String query);
  Future<Place> getPlaceDetails(String placeId);

}