

import 'package:freezed_annotation/freezed_annotation.dart';

enum UserRole {
  @JsonValue("admin")
  admin,
  @JsonValue("school_admin")
  schoolAdmin,
  @JsonValue("parent")
  parent,
  @JsonValue("driver")
  driver,
}