import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared/shared.dart';

extension TextStyleExt on TextStyle {
  TextStyle titleFontStyle(BuildContext context,
          {Color? color,
          double? fontSize,
          FontWeight fontWeight = FontWeight.w700,
          TextDecoration decoration = TextDecoration.none,
          double? decorationThickness}) =>
      merge(GoogleFonts.poppins(
        color: color ?? context.theme.colorScheme.onSurface,
        fontWeight: fontWeight,
        fontSize: fontSize ?? 30,
        decoration: decoration,
        decorationThickness: decorationThickness,
      ));

  TextStyle styleProximaNova(BuildContext context,
          {Color? color,
          double? fontSize,
          FontWeight fontWeight = FontWeight.w700,
          TextDecoration decoration = TextDecoration.none,
          double? decorationThickness}) =>
      merge(TextStyle(
          fontFamily: 'ProximaNova',
          color: color ?? context.theme.colorScheme.onSurface,
          fontWeight: fontWeight,
          fontSize: fontSize ?? 18,
          decoration: decoration,
          decorationThickness: decorationThickness));

  TextStyle descriptionStyle(BuildContext context,
          {Color? color,
          double? fontSize,
          FontWeight fontWeight = FontWeight.w400,
          TextDecoration decoration = TextDecoration.none,
          double? decorationThickness}) =>
      merge(GoogleFonts.poppins(
          color: color ?? context.theme.colorScheme.onSurface,
          fontWeight: fontWeight,
          fontSize: fontSize ?? 18,
          decoration: decoration,
          decorationThickness: decorationThickness));

  TextStyle buttonLabelStyle(BuildContext context,
          {Color? color,
          double? fontSize,
          FontWeight fontWeight = FontWeight.w500,
          TextDecoration decoration = TextDecoration.none,
          double? decorationThickness}) =>
      merge(GoogleFonts.poppins(
          color: color ?? context.theme.colorScheme.onPrimary,
          fontWeight: fontWeight,
          fontSize: fontSize ?? 18,
          decoration: decoration,
          decorationThickness: decorationThickness));

  TextStyle listItemStyle(BuildContext context,
          {Color? color,
          double? fontSize,
          FontWeight fontWeight = FontWeight.w400,
          TextDecoration decoration = TextDecoration.none,
          double? decorationThickness}) =>
      merge(GoogleFonts.poppins(
          color: color ?? context.theme.colorScheme.onSurface,
          fontWeight: fontWeight,
          fontSize: fontSize ?? 14,
          decoration: decoration,
          decorationThickness: decorationThickness));

  TextStyle errorLabelStyle(BuildContext context,
          {Color? color,
          double? fontSize,
          FontWeight fontWeight = FontWeight.w400,
          TextDecoration decoration = TextDecoration.none,
          double? decorationThickness}) =>
      merge(GoogleFonts.poppins(
          color: color ?? context.theme.colorScheme.error,
          fontWeight: fontWeight,
          fontSize: fontSize ?? 14,
          decoration: decoration,
          decorationThickness: decorationThickness));

  TextStyle linkLabelStyle(BuildContext context,
          {Color? color,
          double? fontSize,
          FontWeight fontWeight = FontWeight.w400,
          TextDecoration decoration = TextDecoration.none,
          double? decorationThickness}) =>
      merge(GoogleFonts.poppins(
          color: color ?? Colors.blueAccent,
          fontWeight: fontWeight,
          fontSize: fontSize ?? 12,
          decoration: decoration,
          decorationThickness: decorationThickness));
}
