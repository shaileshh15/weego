
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:domain/domain.dart';

part 'navigation_instruction.freezed.dart';

@freezed
sealed class NavigationInstruction with _$NavigationInstruction {
  const factory NavigationInstruction({
    required String instruction,
    required String direction,
    required double distanceInMeters,
    required Duration timeToInstruction,
    NavigationManeuver? maneuver,
  }) = _NavigationInstruction;
}

enum NavigationMode {
  standard,
  navigation,
}
