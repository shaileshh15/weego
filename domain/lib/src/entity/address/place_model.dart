import 'package:freezed_annotation/freezed_annotation.dart';

part 'place_model.freezed.dart';

part 'place_model.g.dart';

@freezed
sealed class Place with _$Place {
  const factory Place({
    required String id,
    required String name,
    required String address,
    required double latitude,
    required double longitude,
    String? streetNumber,
    String? street,
    String? city,
    String? state,
    String? zipCode,
    String? country,
  }) = _Place;

  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);
}
