
import 'package:admin/src/modules/common/address/place_suto_complete_widget.dart';
import 'package:flutter/material.dart';

class PlacesAppState {
  String searchText = '';
  List<PlacePrediction> predictions = [];
  bool isLoading = false;
  PlaceDetails? selectedPlace;
}

class PlacesAppValueNotifier extends StatelessWidget {
  const PlacesAppValueNotifier({super.key});

  @override
  Widget build(BuildContext context) {
    final stateNotifier = ValueNotifier(PlacesAppState());
    final placesService = GooglePlacesService();

    void updateSearchText(String text) async {
      final currentState = stateNotifier.value;
      stateNotifier.value = PlacesAppState()
        ..searchText = text
        ..predictions = text.isEmpty ? [] : currentState.predictions
        ..isLoading = text.length >= 3
        ..selectedPlace = currentState.selectedPlace;

      if (text.isEmpty || text.length < 3) return;

      try {
        final predictions = await placesService.getAutocompletePredictions(text);
        stateNotifier.value = PlacesAppState()
          ..searchText = text
          ..predictions = predictions
          ..isLoading = false
          ..selectedPlace = currentState.selectedPlace;
      } catch (e) {
        stateNotifier.value = PlacesAppState()
          ..searchText = text
          ..predictions = []
          ..isLoading = false
          ..selectedPlace = currentState.selectedPlace;
      }
    }

    void selectPrediction(PlacePrediction prediction) async {
      final currentState = stateNotifier.value;
      stateNotifier.value = PlacesAppState()
        ..searchText = currentState.searchText
        ..predictions = []
        ..isLoading = true
        ..selectedPlace = currentState.selectedPlace;

      try {
        final placeDetails = await placesService.getPlaceDetails(prediction.placeId);
        stateNotifier.value = PlacesAppState()
          ..searchText = placeDetails.formattedAddress
          ..predictions = []
          ..isLoading = false
          ..selectedPlace = placeDetails;
      } catch (e) {
        stateNotifier.value = PlacesAppState()
          ..searchText = currentState.searchText
          ..predictions = []
          ..isLoading = false
          ..selectedPlace = currentState.selectedPlace;
      }
    }

    return ValueListenableBuilder<PlacesAppState>(
      valueListenable: stateNotifier,
      builder: (context, state, child) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Search for a place:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              PlacesAutocompleteWidget(
                searchText: state.searchText,
                predictions: state.predictions,
                isLoading: state.isLoading,
                onTextChanged: updateSearchText,
                onPredictionSelected: selectPrediction,
              ),
              const SizedBox(height: 24),
              PlaceDetailsWidget(placeDetails: state.selectedPlace),
            ],
          ),
        );
      },
    );
  }
}