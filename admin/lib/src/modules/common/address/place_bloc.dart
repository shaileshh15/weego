import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:domain/domain.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'place_event.dart';

part 'place_state.dart';

part 'place_bloc.freezed.dart';

@Injectable()
class PlaceBloc extends Bloc<PlaceEvent, PlaceState> {
  PlaceBloc(this._googleAddressUseCase) : super(const PlaceState.initial()) {
    on<PlaceEvent>((event, emit) async {
      await event.map(
        started: (e) async => _initial(e, emit),
        search: (e) async => _onPlaceSearch(e, emit),
        clear: (e) async => _onPlaceClear(e, emit),
      );
    });
  }

  final GoogleAddressUseCase _googleAddressUseCase;

  _initial(_Started e, Emitter<PlaceState> emit) {}

  FutureOr<void> _onPlaceSearch(
      _PlaceSearchEvent event, Emitter<PlaceState> emit) async {
    emit(const PlaceState.loading());

    try {
      if (event.query.length < 3) {
        emit(const PlaceState.loaded([]));
        return;
      }

      final places = await _googleAddressUseCase.execute(GoogleAddressInput(search: event.query));
      emit(PlaceState.loaded(places.places));
    } catch (e) {
      emit(PlaceState.error(e.toString()));
    }
  }

  FutureOr<void> _onPlaceClear(
      _PlaceClearEvent event, Emitter<PlaceState> emit) {
    emit(const PlaceState.initial());
  }
}
