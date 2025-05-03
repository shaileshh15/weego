import 'package:json_annotation/json_annotation.dart';
import 'package:shared/src/utils/date_time_utils.dart';

class TimestampSerializer implements JsonConverter<DateTime, String> {
  const TimestampSerializer();

  @override
  DateTime fromJson(String timestamp) => DateTime.parse(timestamp);

  @override
  String toJson(DateTime date) => date.toStringWithFormat("yyyy/mm/dd");
}
