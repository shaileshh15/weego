import '../style/theme_data_ext.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared/shared.dart';

class MaterialTheme {
  final TextTheme textTheme;

  MaterialTheme(this.textTheme);

  ThemeData theme(ColorScheme colorScheme) => ThemeData(
        useMaterial3: true,
        brightness: colorScheme.brightness,
        colorScheme: colorScheme,
        scaffoldBackgroundColor: colorScheme.surface,
        canvasColor: colorScheme.surface,
      ).copyWith(
        inputDecorationTheme: InputDecorationTheme(
          fillColor: colorScheme.surface.withValues(alpha: 0.2),
          filled: true,
          iconColor: colorScheme.onSurface,
          prefixIconColor: colorScheme.onSurface,
          suffixIconColor: colorScheme.onSurface,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 4.sp,
            // vertical: 16.sp,
          ),
          hintStyle: TextStyle(color: colorScheme.onSurface),
          border: OutlineInputBorder(
            borderSide: BorderSide(
                color: colorScheme.inverseSurface.withValues(alpha: 0.4),
                width: 1.0),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: colorScheme.inverseSurface.withValues(alpha: 0.4),
                width: 1.0),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: colorScheme.inverseSurface.withValues(alpha: 0.4),
                width: 1.0),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          errorBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: colorScheme.error.withValues(alpha: 0.4), width: 1.0),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: colorScheme.error.withValues(alpha: 0.6), width: 1.0),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
          disabledBorder: OutlineInputBorder(
            borderSide: BorderSide(
                color: colorScheme.inverseSurface.withValues(alpha: 0.4),
                width: 1.0),
            borderRadius: BorderRadius.all(Radius.circular(8)),
          ),
        ),
        brightness: colorScheme.brightness,
        cardTheme: CardThemeData(
            color: colorScheme.surfaceContainerHighest,
            surfaceTintColor: colorScheme.onPrimary,
            elevation: 5),
        textTheme: TextTheme(
          bodyLarge: GoogleFonts.poppins(
            fontWeight: FontWeight.w400,
            color: colorScheme.onSurface,
          ),
          bodyMedium: GoogleFonts.poppins(
              fontWeight: FontWeight.w400, color: colorScheme.onSurface),
          bodySmall: GoogleFonts.poppins(
              fontWeight: FontWeight.w400, color: colorScheme.onSurface),
          titleLarge: GoogleFonts.poppins(fontWeight: FontWeight.w400),
          displayLarge: GoogleFonts.poppins(fontWeight: FontWeight.w400),
        ).apply(
          bodyColor: colorScheme.onSurface,
          displayColor: colorScheme.onSurface,
        ),
        dialogTheme: DialogThemeData(
            backgroundColor: colorScheme.surface,
            contentTextStyle: GoogleFonts.openSans(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w400,
                fontSize: 18),
            titleTextStyle: GoogleFonts.openSans(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 22)),
        splashColor: colorScheme.primary,
        scaffoldBackgroundColor: colorScheme.surface,
        primaryColor: colorScheme.primary,
        visualDensity: const VisualDensity(vertical: 0.5, horizontal: 0.5),
        appBarTheme: AppBarTheme(
            backgroundColor: colorScheme.surface,
            // systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(systemNavigationBarColor: Colors.blue),
            systemOverlayStyle: SystemUiOverlayStyle(
              // Status bar color
              statusBarColor: Colors.transparent,
              //Color.fromRGBO(37, 82, 150, 1),
              systemNavigationBarColor: colorScheme.surface,
              // Status bar brightness (optional)
              statusBarIconBrightness: colorScheme.brightness,
              // For Android (light icons)
              statusBarBrightness: colorScheme.brightness == Brightness.dark
                  ? Brightness.light
                  : Brightness.dark, // For iOS (light icons)
            ),
            iconTheme: IconThemeData(color: colorScheme.onSurface)),
        splashFactory: NoSplash.splashFactory,
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: colorScheme.inverseSurface,

          /// It only work when the BottomNavigationBarType is set to fixed.
          showUnselectedLabels: false,
          showSelectedLabels: false,
          selectedItemColor: colorScheme.onInverseSurface,
          elevation: 13,
          type: BottomNavigationBarType.fixed,
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            textStyle: GoogleFonts.poppins(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w400,
              fontSize: 16,
            ),
            foregroundColor: colorScheme.onSurface,
            backgroundColor: Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
            style: OutlinedButton.styleFrom(
                textStyle: GoogleFonts.poppins(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w400,
                  fontSize: 16,
                ),
                side: BorderSide(
                    color: colorScheme.onSurface.withValues(alpha: 0.5),
                    width: 2),
                foregroundColor: colorScheme.onSurface,
                backgroundColor: Colors.transparent,
                // minimumSize: Size.fromHeight(kToolbarHeight),
                maximumSize: const Size(400.0, kToolbarHeight),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                  side: BorderSide(
                      color: colorScheme.onSurface.withValues(alpha: 0.5),
                      width: 1),
                ))),
        elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
          textStyle: GoogleFonts.poppins(
            color: colorScheme.onPrimary,
            fontWeight: FontWeight.w400,
            fontSize: 17,
          ),
          foregroundColor: colorScheme.onPrimary,
          backgroundColor: colorScheme.primary,
          //minimumSize: const Size(350, kToolbarHeight),
          // minimumSize: Size.infinite,
          maximumSize: const Size(400.0, kToolbarHeight),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(5)),
          ),
        )),
        bottomSheetTheme: BottomSheetThemeData(
          backgroundColor: colorScheme.surface,
        ),
        dataTableTheme: const DataTableThemeData(
          dividerThickness: 0.5,
          headingRowColor: WidgetStatePropertyAll(Colors.grey),
        ),
        drawerTheme: DrawerThemeData(
          backgroundColor: colorScheme.surfaceDim,
          // surfaceTintColor: colorScheme.onPrimary
        ),
        navigationRailTheme: NavigationRailThemeData(
          backgroundColor: colorScheme.inverseSurface,
          minWidth: 250,
        ),
        dropdownMenuTheme: DropdownMenuThemeData(
            menuStyle: MenuStyle(),
            inputDecorationTheme: InputDecorationTheme(
              border: OutlineInputBorder(
                borderSide: BorderSide(
                    color: colorScheme.inverseSurface.withValues(alpha: 0.4),
                    width: 1.0),
                borderRadius: BorderRadius.all(Radius.circular(8)),
              ),
              filled: true,
              fillColor: colorScheme.surface,
              iconColor: colorScheme.onSurface,
              alignLabelWithHint: true,
            )),
        searchBarTheme: SearchBarThemeData(
            surfaceTintColor: WidgetStateColor.resolveWith(
              (states) => colorScheme.onSurface,
            ),
            textStyle: WidgetStateTextStyle.resolveWith(
              (states) => TextStyle(color: colorScheme.onSurface),
            )),
      );

  ColorScheme lightScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff003664),
      surfaceTint: Color(0xff25609f),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff004d8b),
      onPrimaryContainer: Color(0xff90bfff),
      secondary: Color(0xff006e1c),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff4caf50),
      onSecondaryContainer: Color(0xff003c0b),
      tertiary: Color(0xff785900),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xffffc107),
      onTertiaryContainer: Color(0xff6d5100),
      error: Color(0xffaf101a),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffd32f2f),
      onErrorContainer: Color(0xfffff2f0),
      surface: Color(0xFFFFFFFF),
      onSurface: Color(0xff1c1b1b),
      onSurfaceVariant: Color(0xff444748),
      outline: Color(0xff747878),
      outlineVariant: Color(0xffc4c7c8),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff313030),
      inversePrimary: Color(0xffa3c9ff),
      primaryFixed: Color(0xffd3e3ff),
      onPrimaryFixed: Color(0xff001c39),
      primaryFixedDim: Color(0xffa3c9ff),
      onPrimaryFixedVariant: Color(0xff004882),
      secondaryFixed: Color(0xff94f990),
      onSecondaryFixed: Color(0xff002204),
      secondaryFixedDim: Color(0xff78dc77),
      onSecondaryFixedVariant: Color(0xff005313),
      tertiaryFixed: Color(0xffffdf9e),
      onTertiaryFixed: Color(0xff261a00),
      tertiaryFixedDim: Color(0xfffabd00),
      onTertiaryFixedVariant: Color(0xff5b4300),
      surfaceDim: Color(0xFFF5F6FC),
      surfaceBright: Color(0xfffdf8f8),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff7f3f2),
      surfaceContainer: Color(0xfff1edec),
      surfaceContainerHigh: Color(0xffebe7e7),
      surfaceContainerHighest: Color(0xffe5e2e1),
    );
  }

  ThemeData light() {
    return theme(lightScheme())
      ..addAppColor(AppThemeType.light, lightAppColors);
  }

  static ColorScheme lightMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff3d3700),
      surfaceTint: Color(0xff695f00),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff796e00),
      onPrimaryContainer: Color(0xffffffff),
      secondary: Color(0xff353636),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff6d6d6d),
      onSecondaryContainer: Color(0xffffffff),
      tertiary: Color(0xff003d42),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff007982),
      onTertiaryContainer: Color(0xffffffff),
      error: Color(0xff740006),
      onError: Color(0xffffffff),
      errorContainer: Color(0xffcf2c27),
      onErrorContainer: Color(0xffffffff),
      surface: Color(0xfffff9e8),
      onSurface: Color(0xff131107),
      onSurfaceVariant: Color(0xff3a3723),
      outline: Color(0xff57533d),
      outlineVariant: Color(0xff726d57),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xfff5f6fc),
      inversePrimary: Color(0xffdcc800),
      primaryFixed: Color(0xff796e00),
      onPrimaryFixed: Color(0xffffffff),
      primaryFixedDim: Color(0xff5f5600),
      onPrimaryFixedVariant: Color(0xffffffff),
      secondaryFixed: Color(0xff6d6d6d),
      onSecondaryFixed: Color(0xffffffff),
      secondaryFixedDim: Color(0xff545555),
      onSecondaryFixedVariant: Color(0xffffffff),
      tertiaryFixed: Color(0xff007982),
      onTertiaryFixed: Color(0xffffffff),
      tertiaryFixedDim: Color(0xff005e66),
      onTertiaryFixedVariant: Color(0xffffffff),
      surfaceDim: Color(0xffccc6b5),
      surfaceBright: Color(0xfffff9e8),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff9f3e1),
      surfaceContainer: Color(0xffeee8d6),
      surfaceContainerHigh: Color(0xffe2ddcb),
      surfaceContainerHighest: Color(0xffd7d2c0),
    );
  }

  ThemeData lightMediumContrast() {
    return theme(lightMediumContrastScheme());
  }

  static ColorScheme lightHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xff322d00),
      surfaceTint: Color(0xff695f00),
      onPrimary: Color(0xffffffff),
      primaryContainer: Color(0xff524a00),
      onPrimaryContainer: Color(0xffffffff),
      secondary: Color(0xff2b2c2c),
      onSecondary: Color(0xffffffff),
      secondaryContainer: Color(0xff484949),
      onSecondaryContainer: Color(0xffffffff),
      tertiary: Color(0xff003236),
      onTertiary: Color(0xffffffff),
      tertiaryContainer: Color(0xff005258),
      onTertiaryContainer: Color(0xffffffff),
      error: Color(0xff600004),
      onError: Color(0xffffffff),
      errorContainer: Color(0xff98000a),
      onErrorContainer: Color(0xffffffff),
      surface: Color(0xfffff9e8),
      onSurface: Color(0xff000000),
      onSurfaceVariant: Color(0xff000000),
      outline: Color(0xff2f2c1a),
      outlineVariant: Color(0xff4d4a35),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xff333124),
      inversePrimary: Color(0xffdcc800),
      primaryFixed: Color(0xff524a00),
      onPrimaryFixed: Color(0xffffffff),
      primaryFixedDim: Color(0xff393300),
      onPrimaryFixedVariant: Color(0xffffffff),
      secondaryFixed: Color(0xff484949),
      onSecondaryFixed: Color(0xffffffff),
      secondaryFixedDim: Color(0xff323333),
      onSecondaryFixedVariant: Color(0xffffffff),
      tertiaryFixed: Color(0xff005258),
      onTertiaryFixed: Color(0xffffffff),
      tertiaryFixedDim: Color(0xff00393e),
      onTertiaryFixedVariant: Color(0xffffffff),
      surfaceDim: Color(0xffbeb9a8),
      surfaceBright: Color(0xfffff9e8),
      surfaceContainerLowest: Color(0xffffffff),
      surfaceContainerLow: Color(0xfff6f1de),
      surfaceContainer: Color(0xffe8e2d0),
      surfaceContainerHigh: Color(0xffdad4c2),
      surfaceContainerHighest: Color(0xffccc6b5),
    );
  }

  ThemeData lightHighContrast() {
    return theme(lightHighContrastScheme());
  }

  static ColorScheme darkScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffffea3d),
      surfaceTint: Color(0xffdcc800),
      onPrimary: Color(0xff373100),
      primaryContainer: Color(0xFFC3DBFF),
      onPrimaryContainer: Color(0xff605700),
      secondary: Color(0xffc7c6c6),
      onSecondary: Color(0xff2f3031),
      secondaryContainer: Color(0xff919191),
      onSecondaryContainer: Color(0xff262728),
      tertiary: Color(0xff60d7e4),
      onTertiary: Color(0xff00363b),
      tertiaryContainer: Color(0xff00a0ac),
      onTertiaryContainer: Color(0xff002f33),
      error: Color(0xffffb4ab),
      onError: Color(0xff690005),
      errorContainer: Color(0xff93000a),
      onErrorContainer: Color(0xffffdad6),
      surface: Color(0xff2f2d2d),
      onSurface: Color(0xffe8e2d0),
      onSurfaceVariant: Color(0xffcdc7ac),
      outline: Color(0xff969178),
      outlineVariant: Color(0xff4b4733),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffe8e2d0),
      inversePrimary: Color(0xff695f00),
      primaryFixed: Color(0xfffae52b),
      onPrimaryFixed: Color(0xff201c00),
      primaryFixedDim: Color(0xffdcc800),
      onPrimaryFixedVariant: Color(0xff4f4700),
      secondaryFixed: Color(0xffe3e2e2),
      onSecondaryFixed: Color(0xff1b1c1c),
      secondaryFixedDim: Color(0xffc7c6c6),
      onSecondaryFixedVariant: Color(0xff464747),
      tertiaryFixed: Color(0xff86f3ff),
      onTertiaryFixed: Color(0xff002023),
      tertiaryFixedDim: Color(0xff60d7e4),
      onTertiaryFixedVariant: Color(0xff004f55),
      surfaceDim: Color(0xff222222),
      surfaceBright: Color(0xff3c392d),
      surfaceContainerLowest: Color(0xff100e05),
      surfaceContainerLow: Color(0xff1e1c11),
      surfaceContainer: Color(0xff222014),
      surfaceContainerHigh: Color(0xff2c2a1e),
      surfaceContainerHighest: Color(0xff373528),
    );
  }

  ThemeData dark() {
    return theme(darkScheme())
      ..addAppColor(AppThemeType.dark, darkAppColors);
  }

  static ColorScheme darkMediumContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xffffea3d),
      surfaceTint: Color(0xffdcc800),
      onPrimary: Color(0xff342e00),
      primaryContainer: Color(0xffe2ce00),
      onPrimaryContainer: Color(0xff413b00),
      secondary: Color(0xffdddcdc),
      onSecondary: Color(0xff252626),
      secondaryContainer: Color(0xff919191),
      onSecondaryContainer: Color(0xff000000),
      tertiary: Color(0xff78edfa),
      onTertiary: Color(0xff002b2e),
      tertiaryContainer: Color(0xff00a0ac),
      onTertiaryContainer: Color(0xff000000),
      error: Color(0xffffd2cc),
      onError: Color(0xff540003),
      errorContainer: Color(0xffff5449),
      onErrorContainer: Color(0xff000000),
      surface: Color(0xff151409),
      onSurface: Color(0xffffffff),
      onSurfaceVariant: Color(0xffe3ddc1),
      outline: Color(0xffb8b298),
      outlineVariant: Color(0xff969178),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffe8e2d0),
      inversePrimary: Color(0xff504900),
      primaryFixed: Color(0xfffae52b),
      onPrimaryFixed: Color(0xff141100),
      primaryFixedDim: Color(0xffdcc800),
      onPrimaryFixedVariant: Color(0xff3d3700),
      secondaryFixed: Color(0xffe3e2e2),
      onSecondaryFixed: Color(0xff101112),
      secondaryFixedDim: Color(0xffc7c6c6),
      onSecondaryFixedVariant: Color(0xff353636),
      tertiaryFixed: Color(0xff86f3ff),
      onTertiaryFixed: Color(0xff001416),
      tertiaryFixedDim: Color(0xff60d7e4),
      onTertiaryFixedVariant: Color(0xff003d42),
      surfaceDim: Color(0xff151409),
      surfaceBright: Color(0xff474537),
      surfaceContainerLowest: Color(0xff090702),
      surfaceContainerLow: Color(0xff201e12),
      surfaceContainer: Color(0xff2a281c),
      surfaceContainerHigh: Color(0xff353326),
      surfaceContainerHighest: Color(0xff403e31),
    );
  }

  ThemeData darkMediumContrast() {
    return theme(darkMediumContrastScheme());
  }

  static ColorScheme darkHighContrastScheme() {
    return const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xfffff299),
      surfaceTint: Color(0xffdcc800),
      onPrimary: Color(0xff000000),
      primaryContainer: Color(0xffe2ce00),
      onPrimaryContainer: Color(0xff1b1800),
      secondary: Color(0xfff1f0ef),
      onSecondary: Color(0xff000000),
      secondaryContainer: Color(0xffc3c2c2),
      onSecondaryContainer: Color(0xff0a0b0c),
      tertiary: Color(0xffc6f9ff),
      onTertiary: Color(0xff000000),
      tertiaryContainer: Color(0xff5bd3e0),
      onTertiaryContainer: Color(0xff000e10),
      error: Color(0xffffece9),
      onError: Color(0xff000000),
      errorContainer: Color(0xffffaea4),
      onErrorContainer: Color(0xff220001),
      surface: Color(0xff151409),
      onSurface: Color(0xffffffff),
      onSurfaceVariant: Color(0xffffffff),
      outline: Color(0xfff7f0d4),
      outlineVariant: Color(0xffc9c3a8),
      shadow: Color(0xff000000),
      scrim: Color(0xff000000),
      inverseSurface: Color(0xffe8e2d0),
      inversePrimary: Color(0xff504900),
      primaryFixed: Color(0xfffae52b),
      onPrimaryFixed: Color(0xff000000),
      primaryFixedDim: Color(0xffdcc800),
      onPrimaryFixedVariant: Color(0xff141100),
      secondaryFixed: Color(0xffe3e2e2),
      onSecondaryFixed: Color(0xff000000),
      secondaryFixedDim: Color(0xffc7c6c6),
      onSecondaryFixedVariant: Color(0xff101112),
      tertiaryFixed: Color(0xff86f3ff),
      onTertiaryFixed: Color(0xff000000),
      tertiaryFixedDim: Color(0xff60d7e4),
      onTertiaryFixedVariant: Color(0xff001416),
      surfaceDim: Color(0xff151409),
      surfaceBright: Color(0xff535042),
      surfaceContainerLowest: Color(0xff000000),
      surfaceContainerLow: Color(0xff222014),
      surfaceContainer: Color(0xff333124),
      surfaceContainerHigh: Color(0xff3e3c2f),
      surfaceContainerHighest: Color(0xff4a473a),
    );
  }

  ThemeData darkHighContrast() {
    return theme(darkHighContrastScheme());
  }

  List<ExtendedColor> get extendedColors => [];
}

class ExtendedColor {
  final Color seed, value;
  final ColorFamily light;
  final ColorFamily lightHighContrast;
  final ColorFamily lightMediumContrast;
  final ColorFamily dark;
  final ColorFamily darkHighContrast;
  final ColorFamily darkMediumContrast;

  const ExtendedColor({
    required this.seed,
    required this.value,
    required this.light,
    required this.lightHighContrast,
    required this.lightMediumContrast,
    required this.dark,
    required this.darkHighContrast,
    required this.darkMediumContrast,
  });
}

class ColorFamily {
  const ColorFamily({
    required this.color,
    required this.onColor,
    required this.colorContainer,
    required this.onColorContainer,
  });

  final Color color;
  final Color onColor;
  final Color colorContainer;
  final Color onColorContainer;
}

class AppThemeSetting {
  const AppThemeSetting._();

  static AppThemeType currentAppThemeType = AppThemeType.light;
}
//
// final lightAppColors = AppColorsExtension(
//   imageGreyBackground: Color(0xFFE3E3E3),
//   inputUnderlineBorder: Color(0xFFC5D4D7),
//   cardGreyBackground: Color(0xFFF3F3F3),
//   complementaryBackground: Color(0xFF849AA8),
//   welcomeBackground: const Color.fromRGBO(226, 244, 242, 1),
//   primaryGradient: const LinearGradient(colors: [
//     Color.fromRGBO(42, 163, 160, 1.0),
//     Color.fromRGBO(33, 137, 134, 1.0)
//   ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
//   cardColor: const Color.fromRGBO(229, 242, 241, 1),
//   buttonGradient: const LinearGradient(
//       colors: [Color(0xFFD3B289), Color(0xFFD3B289), Color(0xFF816848)],
//       begin: Alignment.centerLeft,
//       end: Alignment.centerRight),
//   accountSetupGradient: const LinearGradient(colors: [
//     Color(0xcb223039),
//     Color(0xcb223039),
//     Color(0xcb223039)
//     //Color(0xFF1F2A32),
//   ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
//   buttonWhiteGradient: const LinearGradient(
//       colors: [Color(0xffF8FAEE), Color(0xffC6C8BE)],
//       begin: Alignment.centerLeft,
//       end: Alignment.bottomRight),
//   overlayGradient: const LinearGradient(colors: [
//     Colors.transparent,
//     Color(0xff223039)
//     //Color(0xFF1F2A32),
//   ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
//   accCreationOverlayGradient: const LinearGradient(colors: [
//     Color(0x0b3c4c50),
//     Color(0x453c4c50),
//     Color(0xcb223039)
//     //Color(0xFF1F2A32),
//   ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
//   splashGradient: const LinearGradient(colors: [
//     Color(0xFF454F55),
//     Color(0xFF1F2A32),
//   ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
//   linkColor: Color(0xFF0073EA),
//
// );


final lightAppColors = AppColorsExtension(
  backgroundGradient: const LinearGradient(colors: [
    Color(0xffC3DBFF),
    Color(0xffC3DBFF),
    Color(0xffF9FDFF),
  ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
);

final darkAppColors = AppColorsExtension(
  backgroundGradient: const LinearGradient(colors: [
    Color(0xffF9FDFF),
    Color(0xffDDF5FF),
    Color(0xffDDF5FF),
  ], begin: Alignment.topCenter, end: Alignment.bottomCenter),
);