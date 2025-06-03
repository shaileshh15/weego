import 'package:domain/domain.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:injectable/injectable.dart';

part 'google_address_use_case.freezed.dart';

@Injectable()
class GoogleAddressUseCase extends BaseFutureUseCase<GoogleAddressInput, GoogleAddressOutput> {
  const GoogleAddressUseCase(this._repository);
  final GoogleMapsRepository _repository;

  @protected
  @override
  Future<GoogleAddressOutput> buildUseCase(GoogleAddressInput input) async {
    return GoogleAddressOutput(places: await _repository.getPlaceSuggestions(input.search) ?? []);
  }
}

@freezed
abstract class GoogleAddressInput extends BaseInput with _$GoogleAddressInput {
  const GoogleAddressInput._();
  factory GoogleAddressInput({
    required String search,
  }) = _GoogleAddressInput;
}

@freezed
abstract class GoogleAddressOutput extends BaseOutput with _$GoogleAddressOutput {
  const GoogleAddressOutput._();

  const factory GoogleAddressOutput({
    @Default([]) List<Place> places,
  }) = _GoogleAddressOutput;
}
