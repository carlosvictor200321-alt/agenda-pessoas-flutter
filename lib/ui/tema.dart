import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

const papel = Color(0xFFF5F7F2);
const superficie = Color(0xFFFFFFFF);
const tinta = Color(0xFF142B22);
const tintaSuave = Color(0xFF53665C);
const borda = Color(0xFFDCE5DC);
const verde = Color(0xFF174A37);
const folha = Color(0xFFE1F49A);
const menta = Color(0xFFE6F0E4);
const vermelho = Color(0xFF9F3030);

final _temaBase = ThemeData(
  colorScheme: ColorScheme.fromSeed(
    seedColor: verde,
    primary: verde,
    onPrimary: superficie,
    secondaryContainer: menta,
    onSecondaryContainer: tinta,
    surface: superficie,
    onSurface: tinta,
    onSurfaceVariant: tintaSuave,
    outline: const Color(0xFF83968A),
    outlineVariant: borda,
    error: vermelho,
  ),
  scaffoldBackgroundColor: papel,
  appBarTheme: const AppBarThemeData(
    backgroundColor: papel,
    foregroundColor: tinta,
    surfaceTintColor: Colors.transparent,
    scrolledUnderElevation: 0,
    systemOverlayStyle: SystemUiOverlayStyle.dark,
  ),
  inputDecorationTheme: InputDecorationThemeData(
    filled: true,
    fillColor: superficie,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: borda),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: borda),
    ),
  ),
);

final temaPessoas = _temaBase.copyWith(
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      minimumSize: const Size(0, 54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: _temaBase.textTheme.labelLarge!.copyWith(
        fontWeight: FontWeight.w700,
        fontSize: 16,
      ),
    ),
  ),
  floatingActionButtonTheme: FloatingActionButtonThemeData(
    backgroundColor: verde,
    foregroundColor: superficie,
    elevation: 3,
    extendedPadding: const EdgeInsets.symmetric(horizontal: 19),
    extendedTextStyle: _temaBase.textTheme.labelLarge!.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w700,
    ),
  ),
  snackBarTheme: SnackBarThemeData(
    backgroundColor: tinta,
    contentTextStyle: _temaBase.textTheme.bodyMedium!.copyWith(
      color: superficie,
    ),
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
  ),
);
