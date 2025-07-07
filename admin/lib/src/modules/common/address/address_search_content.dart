import 'dart:async';

import 'package:admin/src/modules/common/address/place_bloc.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_google_places_sdk/flutter_google_places_sdk.dart'
    as places_sdk;
import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

class AddressSearchContent extends StatefulWidget {
  const AddressSearchContent({super.key});

  @override
  State<AddressSearchContent> createState() => _AddressSearchContentState();

// @override
// Widget wrappedRoute(BuildContext context) {
//   return BlocProvider(
//     create: (context) =>
//         GetIt.instance.get<PlaceBloc>()..add(PlaceEvent.started()),
//     child: this,
//   );
// }
}

class _AddressSearchContentState extends State<AddressSearchContent> with LogMixin {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  // Places SDK client
  late places_sdk.FlutterGooglePlacesSdk _placesClient;

  List<places_sdk.AutocompletePrediction> _predictions = [];
  bool _isLoading = false;
  places_sdk.Place? _selectedPlace;

  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Initialize the Places SDK client - replace with your actual API key
    _placesClient = places_sdk.FlutterGooglePlacesSdk(
        GoogleConstant.googlePlaceApikey,
        locale: Locale('en', 'IN'),
        useNewApi: true);
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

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
          _buildSearchField(context),
          const SizedBox(height: 8),
          _buildPredictionsList(),
          const SizedBox(height: 16),
          _buildSelectedPlaceDetails(),
          const SizedBox(height: 16),
          _buildButtons(context),
        ],
      ),
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: _searchController,
      focusNode: _searchFocusNode,
      decoration: InputDecoration(
        hintText: 'Enter address',
        prefixIcon: const Icon(Icons.search),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  setState(() {
                    _searchController.clear();
                    _predictions = [];
                    _selectedPlace = null;
                  });
                },
              )
            : null,
      ),
      onChanged: _onSearchChanged,
    );
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();

    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (query.length >= 3) {
        _searchPlaces(query);
      } else {
        setState(() {
          _predictions = [];
        });
      }
    });
  }

  Future<void> _searchPlaces(String query) async {
    setState(() {
      _isLoading = true;
    });

    try {
      final places_sdk.FindAutocompletePredictionsResponse response =
          await _placesClient
              .findAutocompletePredictions(query, countries: ['IN'],);

      setState(() {
        _predictions = response.predictions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _predictions = [];
      });
      print('Error searching places: $e');
    }
  }

  Widget _buildPredictionsList() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_predictions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      constraints: const BoxConstraints(maxHeight: 250),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: ListView.separated(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          itemCount: _predictions.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final prediction = _predictions[index];
            return ListTile(
              dense: true,
              title: Text(
                prediction.primaryText,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                prediction.fullText ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              onTap: () => _onPredictionTapped(prediction),
            );
          },
        ),
      ),
    );
  }

  Future<void> _onPredictionTapped(
      places_sdk.AutocompletePrediction prediction) async {
    setState(() {
      _isLoading = true;
      _predictions = [];
      _searchController.text = prediction.primaryText;
    });

    try {
      final places_sdk.FetchPlaceResponse placeResponse =
          await _placesClient.fetchPlace(
        prediction.placeId,
            fields: [
              places_sdk.PlaceField.Location,
              places_sdk.PlaceField.Address,
              places_sdk.PlaceField.AddressComponents,
              // places_sdk.PlaceField.fromJson('postal_code'),
              places_sdk.PlaceField.Name,
              places_sdk.PlaceField.PhoneNumber,
              places_sdk.PlaceField.PlusCode,
            ]
      );
      logD("placeResponse $placeResponse");
      setState(() {
        _selectedPlace = placeResponse.place;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print('Error fetching place details: $e');
    }
  }

  Widget _buildSelectedPlaceDetails() {
    if (_selectedPlace == null) return const SizedBox.shrink();
    logD("prediction : $_selectedPlace");
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Selected Location',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text('Address: ${_selectedPlace!.address ?? ""}'),
          if (_selectedPlace!.latLng != null)
            Text(
              'Coordinates: ${_selectedPlace!.latLng!.lat.toStringAsFixed(5)}, ${_selectedPlace!.latLng!.lng.toStringAsFixed(5)}',
            ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (_selectedPlace != null) ...[
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: () {
              // Convert to your Place model and return
              final selectedPlace = _selectedPlace!;
              context.router.maybePop(_placeFromSdkPlace(selectedPlace));
            },
            child: const Text('Select'),
          ),
        ],
      ],
    );
  }

  Place _placeFromSdkPlace(places_sdk.Place place) {
    // Parse address components
    String? streetNumber;
    String? route;
    String? premise;
    String? sublocality2;
    String? sublocality1;
    String? locality;
    String? adminArea3;
    String? adminArea2;
    String? adminArea1;
    String? country;
    String? zipCode;

    final components = _selectedPlace!.addressComponents ?? [];

    for (final component in components) {
      final types = component.types;

      if (types.contains('street_number')) {
        streetNumber = component.name;
      } else if (types.contains('route')) {
        route = component.name;
      } else if (types.contains('premise')) {
        premise = component.name;
      } else if (types.contains('sublocality_level_2')) {
        sublocality2 = component.name;
      } else if (types.contains('sublocality_level_1')) {
        sublocality1 = component.name;
      } else if (types.contains('locality')) {
        locality = component.name;
      } else if (types.contains('administrative_area_level_3')) {
        adminArea3 = component.name;
      } else if (types.contains('administrative_area_level_2')) {
        adminArea2 = component.name;
      } else if (types.contains('administrative_area_level_1')) {
        adminArea1 = component.name;
      } else if (types.contains('country')) {
        country = component.name;
      } else if (types.contains('postal_code')) {
        zipCode = component.name;
      }
    }

    // Format the address properly
    String address1 = '';
    if (premise != null) {
      address1 = premise;
    }
    if (streetNumber != null) {
      address1 = address1.isNotEmpty ? '$address1, $streetNumber' : streetNumber;
    }
    if (route != null) {
      address1 = address1.isNotEmpty ? '$address1, $route' : route;
    }

    // Address 2 is generally the neighborhood or sublocality
    String address2 = '';
    if (sublocality2 != null) {
      address2 = sublocality2;
    }

    // Area is typically sublocality_level_1
    String area = sublocality1 ?? '';

    // City from locality
    String? city = locality ?? adminArea3;

    // State from administrative_area_level_1
    String? state = adminArea1;
    if (address1.isEmpty) {
      address1 = _selectedPlace?.address?.split(',').first ?? '';
    }
    if (address2.isEmpty) {
      address2 = _selectedPlace?.address?.split(',')[1] ?? '';
    }
    logD("full address  ${_selectedPlace?.address}");
    return Place(
      placeId: _selectedPlace!.id ?? "",
      name: _selectedPlace!.name ?? _selectedPlace!.address ?? "",
      address: address1,
      address2: address2,
      area: area,
      city: city,
      state: state,
      country: country,
      zipCode: zipCode,
      latitude: _selectedPlace!.latLng?.lat ?? 0,
      longitude: _selectedPlace!.latLng?.lng ?? 0,
      fullAddress: _selectedPlace?.address
    );
  }

}

// Simple Place model to match your existing data structure
class Place {
  final String placeId;
  final String name;
  final String address;
  final String address2;
  final String area;
  final String? city;
  final String? state;
  final String? country;
  final String? zipCode;
  final double latitude;
  final double longitude;
  final String? fullAddress;

  Place( {
    required this.address2,
    required this.city,
    required this.state,
    required this.country,
    required this.zipCode,
    required this.area,
    required this.placeId,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    this.fullAddress,
  });
}
