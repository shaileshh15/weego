// Address Dialog Manager - handles state but uses stateless widget for rendering
import 'dart:async';

import 'package:admin/src/modules/common/address/place_bloc.dart';
import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:shared/shared.dart';

import 'address_selection_dialog.dart';

@Injectable()
class AddressDialogManager {
  Future<Place?> showAddressDialog(BuildContext context, String apiKey) async {
    final TextEditingController searchController = TextEditingController();
    Timer? debounce;
     final placeBloc = GetIt.instance.get<PlaceBloc>();

    void onSearchChanged(String query) {
      if (debounce?.isActive ?? false) debounce!.cancel();
      debounce = Timer(const Duration(milliseconds: 500), () {
        placeBloc.add(PlaceEvent.search(query));
      });
    }

    try {
      return await showDialog<Place>(
        context: context,
        builder: (context) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: BlocProvider(
              create: (context) => placeBloc..add(PlaceEvent.started()),
              child: AddressSearchContent(
                searchController: searchController,
                onSearchChanged: onSearchChanged,
              ),
            ),
          );
        },
      );
    } finally {
      // Clean up
      searchController.dispose();
      debounce?.cancel();
      placeBloc.close();
    }
  }
}
