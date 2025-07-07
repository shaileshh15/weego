import 'dart:async';

import 'package:admin/src/modules/common/address/place_suto_complete_widget.dart';
import 'package:admin/src/modules/common/address/places_app_state.dart';
import 'package:admin/src/modules/common/address/places_search_widget.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:get_it/get_it.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:shared/shared.dart';

import 'place_bloc.dart';

class AddressSearchContent extends StatelessWidget implements AutoRouteWrapper {
  final TextEditingController searchController;
  final void Function(String) onSearchChanged;
  final TextEditingController _controller = TextEditingController();
  final GooglePlacesService _placesService = GooglePlacesService();

  String _searchText = '';
  List<PlacePrediction> _predictions = [];
  bool _isLoading = false;
  PlaceDetails? _selectedPlace;
  AddressSearchContent({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
  });

  final TextEditingController controller = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 450,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.theme.colorScheme.surface,
        shape: BoxShape.rectangle,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10.0,
            offset: Offset(0.0, 10.0),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Search Address',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 16),
          //_buildSearchField(context),
          // AddressSearchContent(),
          //const PlacesAppValueNotifier(),
          // PlacesAutocompleteWidget(
          //   searchText: _searchText,
          //   predictions: _predictions,
          //   isLoading: _isLoading,
          //   controller: _controller,
          //   onTextChanged: _onTextChanged,
          //   onPredictionSelected: _onPredictionSelected,
          // ),
          //const SizedBox(height: 16),
          //_buildResultsList(),
          const SizedBox(height: 16),
          _buildButtons(context),
        ],
      ),
    );
  }



  // Widget addressFiled(BuildContext context) {
  //   final placesState = PlacesState();
  //
  //   return Padding(
  //     padding: const EdgeInsets.all(16.0),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Text(
  //           'Search for a place:',
  //           style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
  //         ),
  //         const SizedBox(height: 16),
  //         PlacesAutocompleteWidget(
  //           searchText: placesState.searchText,
  //           predictions: placesState.predictions,
  //           isLoading: placesState.isLoading,
  //           // onTextChanged: placesState.updateSearchText,
  //           // onPredictionSelected: placesState.selectPrediction,
  //         ),
  //         const SizedBox(height: 24),
  //         PlaceDetailsWidget(placeDetails: placesState.selectedPlace),
  //       ],
  //     ),
  //   );
  // }


  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: searchController,
      style: TextStyle().descriptionStyle(context),
      decoration: InputDecoration(
        hintText: 'Enter address',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        suffixIcon: IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            searchController.clear();
            context.read<PlaceBloc>().add(const PlaceEvent.clear());
          },
        ),
      ),
      onChanged: onSearchChanged,
    );
  }

  Widget _buildResultsList() {
    return BlocBuilder<PlaceBloc, PlaceState>(
      builder: (context, state) {
      return switch (state) {
          PlaceInitial() => const Text('Type to search for an address'),
          PlaceLoading() => const Center(child: CircularProgressIndicator()),
          PlaceLoaded(:final places) => () {
            if (places.isEmpty) {
              return const Text('No results found');
            }

            return Container(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: places.length,
                itemBuilder: (context, index) {
                  final place = places[index];
                  return ListTile(
                    title: Text(place.name),
                    subtitle: Text(place.address),
                    trailing: Text(
                      '${place.latitude.toStringAsFixed(4)}, ${place.longitude.toStringAsFixed(4)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    onTap: () {
                      context.router.maybePop(place);
                      // Navigator.of(context).pop(place);
                    },
                  );
                },
              ),
            );
          }(),
          PlaceError(:final message) => Text(
            'Error: $message',
            style: const TextStyle(color: Colors.red),
          ),
          _ => const SizedBox.shrink(),
        };
      },
    );
  }

  // Future<Place?> showAddressDialog(BuildContext context, String apiKey) async {
  //   final TextEditingController searchController = TextEditingController();
  //   Timer? debounce;
  //   final placeBloc = GetIt.instance.get<PlaceBloc>();
  //
  //   void onSearchChanged(String query) {
  //     if (debounce?.isActive ?? false) debounce!.cancel();
  //     debounce = Timer(const Duration(milliseconds: 500), () {
  //       placeBloc.add(PlaceEvent.search(query));
  //     });
  //   }
  //
  //   try {
  //     return await showDialog<Place>(
  //       context: context,
  //       builder: (context) {
  //         return Dialog(
  //           shape: RoundedRectangleBorder(
  //             borderRadius: BorderRadius.circular(16),
  //           ),
  //           elevation: 0,
  //           backgroundColor: Colors.transparent,
  //           child: BlocProvider.value(
  //             value: placeBloc,
  //             child: AddressSearchContent(
  //               searchController: searchController,
  //               onSearchChanged: onSearchChanged,
  //             ),
  //           ),
  //         );
  //       },
  //     );
  //   } finally {
  //     // Clean up
  //     searchController.dispose();
  //     debounce?.cancel();
  //     placeBloc.close();
  //   }
  // }

  Widget _buildButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
      ],
    );
  }

  void _onTextChanged(String text) {
    //setState(() {
      _searchText = text;
    //});

    if (text.isNotEmpty && text.length >= 3) {
      _searchPlaces(text);
    } else {
     // setState(() {
        _predictions.clear();
      //});
    }
  }

  Future<void> _searchPlaces(String query) async {
    //setState(() {
      _isLoading = true;
    //});

    try {
      final predictions = await _placesService.getAutocompletePredictions(query);
     // setState(() {
        _predictions = predictions;
        _isLoading = false;
      //});
    } catch (e) {
      //setState(() {
        _isLoading = false;
      //});
      print('Error searching places: $e');
    }
  }

  Future<void> _onPredictionSelected(PlacePrediction prediction) async {
   // setState(() {
      _isLoading = true;
    //});

    try {
      final placeDetails = await _placesService.getPlaceDetails(prediction.placeId);
      _controller.text = placeDetails.formattedAddress;
      //setState(() {
        _selectedPlace = placeDetails;
        _predictions.clear();
        _isLoading = false;
      //});
    } catch (e) {
      // setState(() {
        _isLoading = false;
      // });
      print('Error getting place details: $e');
    }
  }

  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance.get<PlaceBloc>()..add(PlaceEvent.started()),
      child: this, // this as the child Important!
    );
  }
}


class PlacesState {
  final GooglePlacesService _service = GooglePlacesService();

  String searchText = '';
  List<PlacePrediction> predictions = [];
  bool isLoading = false;
  PlaceDetails? selectedPlace;

  // Stream controllers for reactive updates
  final StreamController<PlacesState> _stateController = StreamController<PlacesState>.broadcast();
  Stream<PlacesState> get stateStream => _stateController.stream;

  void dispose() {
    _stateController.close();
  }

  void _emitState() {
    _stateController.add(PlacesState()
      ..searchText = searchText
      ..predictions = List.from(predictions)
      ..isLoading = isLoading
      ..selectedPlace = selectedPlace);
  }

  Future<void> updateSearchText(String text) async {
    searchText = text;

    if (text.isEmpty) {
      predictions.clear();
      _emitState();
      return;
    }

    if (text.length < 3) return;

    isLoading = true;
    _emitState();

    try {
      predictions = await _service.getAutocompletePredictions(text);
    } catch (e) {
      print('Error searching places: $e');
      predictions = [];
    }

    isLoading = false;
    _emitState();
  }

  Future<void> selectPrediction(PlacePrediction prediction) async {
    isLoading = true;
    predictions.clear();
    _emitState();

    try {
      selectedPlace = await _service.getPlaceDetails(prediction.placeId);
      searchText = selectedPlace!.formattedAddress;
    } catch (e) {
      print('Error getting place details: $e');
    }

    isLoading = false;
    _emitState();
  }
}

// class PlacesAppValueNotifier extends StatelessWidget {
//   const PlacesAppValueNotifier({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final stateNotifier = ValueNotifier(PlacesAppState());
//     final placesService = GooglePlacesService();
//
//     void updateSearchText(String text) async {
//       final currentState = stateNotifier.value;
//       stateNotifier.value = PlacesAppState()
//         ..searchText = text
//         ..predictions = text.isEmpty ? [] : currentState.predictions
//         ..isLoading = text.length >= 3
//         ..selectedPlace = currentState.selectedPlace;
//
//       if (text.isEmpty || text.length < 3) return;
//
//       try {
//         final predictions = await placesService.getAutocompletePredictions(text);
//         stateNotifier.value = PlacesAppState()
//           ..searchText = text
//           ..predictions = predictions
//           ..isLoading = false
//           ..selectedPlace = currentState.selectedPlace;
//       } catch (e) {
//         stateNotifier.value = PlacesAppState()
//           ..searchText = text
//           ..predictions = []
//           ..isLoading = false
//           ..selectedPlace = currentState.selectedPlace;
//       }
//     }
//
//     void selectPrediction(PlacePrediction prediction) async {
//       final currentState = stateNotifier.value;
//       stateNotifier.value = PlacesAppState()
//         ..searchText = currentState.searchText
//         ..predictions = []
//         ..isLoading = true
//         ..selectedPlace = currentState.selectedPlace;
//
//       try {
//         final placeDetails = await placesService.getPlaceDetails(prediction.placeId);
//         stateNotifier.value = PlacesAppState()
//           ..searchText = placeDetails.formattedAddress
//           ..predictions = []
//           ..isLoading = false
//           ..selectedPlace = placeDetails;
//       } catch (e) {
//         stateNotifier.value = PlacesAppState()
//           ..searchText = currentState.searchText
//           ..predictions = []
//           ..isLoading = false
//           ..selectedPlace = currentState.selectedPlace;
//       }
//     }
//
//     return ValueListenableBuilder<PlacesAppState>(
//       valueListenable: stateNotifier,
//       builder: (context, state, child) {
//         return Scaffold(
//           appBar: AppBar(title: const Text('Google Places Demo')),
//           body: Padding(
//             padding: const EdgeInsets.all(16.0),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Text(
//                   'Search for a place:',
//                   style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 16),
//                 PlacesAutocompleteWidget(
//                   searchText: state.searchText,
//                   predictions: state.predictions,
//                   isLoading: state.isLoading,
//                   onTextChanged: updateSearchText,
//                   onPredictionSelected: selectPrediction,
//                 ),
//                 const SizedBox(height: 24),
//                 PlaceDetailsWidget(placeDetails: state.selectedPlace),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
// }