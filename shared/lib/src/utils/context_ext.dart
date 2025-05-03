import 'package:flutter/material.dart';

extension CustomContextExtension on BuildContext {
  // bool get isTabletCustom {
  //   var size = mediaQuerySize;
  //   var diagonal = sqrt(
  //       (size.width * size.width) +
  //           (size.height * size.height)
  //   );

  /*
    print(
      'size: ${size.width}x${size.height}\n'
      'pixelRatio: ${query.devicePixelRatio}\n'
      'pixels: ${size.width * query.devicePixelRatio}x${size.height * query.devicePixelRatio}\n'
      'diagonal: $diagonal'
    );
    */

  //   var isTablet = diagonal > 1100.0;
  //   return isTablet;
  // }
}

extension ContextExtensionss on BuildContext {
  /// similar to [MediaQuery.of(context).padding]
  ThemeData get theme => Theme.of(this);

  get screenWidth => MediaQuery.of(this).size.width;

  get isDesktop => (screenWidth > 768);
}
