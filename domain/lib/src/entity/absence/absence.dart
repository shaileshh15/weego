
// domain/lib/src/entity/absence/absence.dart
import 'package:freezed_annotation/freezed_annotation.dart';

import '../enum/enum.dart';

part 'absence.freezed.dart';
part 'absence.g.dart';

@freezed
sealed class Absence with _$Absence {
  const factory Absence({
    required DateTime date,
    required AbsenceCategory category,
    required int studentId,
  }) = _Absence;

  factory Absence.fromJson(Map<String, dynamic> json) =>
      _$AbsenceFromJson(json);
}