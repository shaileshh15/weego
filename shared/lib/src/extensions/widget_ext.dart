import 'package:flutter/material.dart';

extension WidgetExt on Widget {
  double fieldWidth(bool isDesktop) {
    return isDesktop ? 300 : double.infinity;
  }

  double fieldAuthWidth(bool isDesktop) {
    return isDesktop ? 400 : double.infinity;
  }

}
