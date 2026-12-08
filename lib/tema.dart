import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'models/pesanan.dart';

class Warna {
  static const latar = Color(0xFFF6F7F5);
  static const kartu = Color(0xFFFFFFFF);
  static const garis = Color(0xFFE4E6E1);
  static const utama = Color(0xFF2E9E4A);
  static const diAtasUtama = Color(0xFFFFFFFF);
  static const teks = Color(0xFF17191C);
  static const teksRedup = Color(0xFF6B7079);
  static const merah = Color(0xFFD93A32);

  /// Warna badge status (latar solid, teks putih).
  static Color status(StatusPesanan status) {
    switch (status) {
      case StatusPesanan.baru:
        return const Color(0xFF6B7079);
      case StatusPesanan.dikonfirmasi:
      case StatusPesanan.dimasak:
      case StatusPesanan.dikirim:
        return const Color(0xFF2B7A3F);
      case StatusPesanan.selesai:
        return const Color(0xFF3A3D45);
    }
  }
}

final ThemeData temaAplikasi = _buatTema();

ThemeData _buatTema() {
  const skema = ColorScheme.light(
    primary: Warna.utama,
    onPrimary: Warna.diAtasUtama,
    secondary: Warna.utama,
    onSecondary: Warna.diAtasUtama,
    surface: Warna.latar,
    onSurface: Warna.teks,
    onSurfaceVariant: Warna.teksRedup,
    surfaceContainerLowest: Warna.latar,
    surfaceContainerLow: Warna.kartu,
    surfaceContainer: Warna.kartu,
    surfaceContainerHigh: Warna.kartu,
    surfaceContainerHighest: Color(0xFFEEF0EC),
    outline: Warna.garis,
    outlineVariant: Warna.garis,
    error: Warna.merah,
    onError: Colors.white,
  );

  final bulat12 = BorderRadius.circular(12);

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: Warna.latar,
    appBarTheme: const AppBarThemeData(
      backgroundColor: Warna.latar,
      foregroundColor: Warna.teks,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: Warna.teks,
      ),
    ),
    cardTheme: CardThemeData(
      color: Warna.kartu,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Warna.garis),
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: Warna.kartu,
      border: OutlineInputBorder(
        borderRadius: bulat12,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: bulat12,
        borderSide: const BorderSide(color: Warna.garis),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: bulat12,
        borderSide: const BorderSide(color: Warna.utama, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: bulat12,
        borderSide: const BorderSide(color: Warna.merah),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: bulat12,
        borderSide: const BorderSide(color: Warna.merah, width: 1.5),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: bulat12),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: Warna.teks,
        side: const BorderSide(color: Warna.garis),
        shape: RoundedRectangleBorder(borderRadius: bulat12),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: Warna.utama,
      foregroundColor: Warna.diAtasUtama,
      shape: CircleBorder(),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Warna.kartu,
      indicatorColor: Warna.utama,
      surfaceTintColor: Colors.transparent,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        return IconThemeData(
          color: states.contains(WidgetState.selected)
              ? Warna.diAtasUtama
              : Warna.teksRedup,
        );
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? Warna.utama
              : Warna.teksRedup,
        );
      }),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Warna.kartu,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    dividerTheme: const DividerThemeData(color: Warna.garis, space: 1),
  );
}
