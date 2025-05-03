import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:get_it/get_it.dart';
import 'package:shared/shared.dart';

import 'place_bloc.dart';

class AddressSearchContent extends StatelessWidget implements AutoRouteWrapper {
  final TextEditingController searchController;
  final void Function(String) onSearchChanged;

  const AddressSearchContent({
    super.key,
    required this.searchController,
    required this.onSearchChanged,
  });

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
          const SizedBox(height: 16),
          _buildResultsList(),
          const SizedBox(height: 16),
          _buildButtons(context),
        ],
      ),
    );
  }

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
        return state.maybeWhen(
          initial: () => const Text('Type to search for an address'),
          loading: () => const Center(child: CircularProgressIndicator()),
          loaded: (places) {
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
          },
          error: (message) => Text(
            'Error: $message',
            style: const TextStyle(color: Colors.red),
          ),
          orElse: () => const SizedBox.shrink(),
        );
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



  @override
  Widget wrappedRoute(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          GetIt.instance.get<PlaceBloc>()..add(PlaceEvent.started()),
      child: this, // this as the child Important!
    );
  }
}
