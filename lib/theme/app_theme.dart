import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// ธีมหลักของแอป UNIQLO (สไตล์มินิมอล)
/// รวมสี ฟอนต์ สไตล์ปุ่ม และเส้นคั่นไว้ที่เดียวเพื่อให้ทุกหน้าจอเหมือนกัน
class AppTheme {
  // ชุดสีหลักของแบรนด์
  static const Color primaryRed = Color(0xFFE60012); // สีแดงเน้นแบบ Uniqlo
  static const Color black = Color(0xFF111111); // ตัวอักษรและปุ่มหลัก
  static const Color darkGray = Color(0xFF444444); // ตัวอักษรรอง
  static const Color mutedGray = Color(0xFF767676); // คำอธิบาย/ป้ายกำกับ
  static const Color borderGray = Color(0xFFE5E5E5); // เส้นคั่นบาง
  static const Color surfaceGray = Color(0xFFF4F4F4); // พื้นหลังรูปสินค้า
  static const Color white = Color(0xFFFFFFFF); // พื้นหลังหลัก

  /// จัดรูปแบบราคาเงินบาทไทย เช่น 1290 -> ฿1,290
  static String formatBaht(int price) {
    final text = price.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final fromRight = text.length - i;
      if (i > 0 && fromRight % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(text[i]);
    }
    return '฿$buffer';
  }

  /// แปลงรหัสสี HEX เช่น "#E60012" เป็น Color ของ Flutter
  static Color parseHexColor(String hex) {
    final cleaned = hex.replaceAll('#', '').trim();
    if (cleaned.length == 6) {
      return Color(int.parse('FF$cleaned', radix: 16));
    }
    return surfaceGray;
  }

  /// ThemeData หลักที่ใช้ทั่วทั้งแอป
  static ThemeData get lightTheme {
    final thaiFontFamily = GoogleFonts.notoSansThai().fontFamily;

    return ThemeData(
      useMaterial3: true,
      fontFamily: thaiFontFamily,
      scaffoldBackgroundColor: white,
      colorScheme: const ColorScheme.light(
        primary: primaryRed,
        onPrimary: white,
        secondary: black,
        onSecondary: white,
        surface: white,
        onSurface: black,
        outline: borderGray,
        error: primaryRed,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.notoSansThai(color: black),
        displayMedium: GoogleFonts.notoSansThai(color: black),
        displaySmall: GoogleFonts.notoSansThai(color: black),
        headlineLarge: GoogleFonts.notoSansThai(color: black),
        headlineMedium: GoogleFonts.notoSansThai(color: black),
        headlineSmall: GoogleFonts.notoSansThai(color: black),
        titleLarge: GoogleFonts.notoSansThai(color: black, fontWeight: FontWeight.w700),
        titleMedium: GoogleFonts.notoSansThai(color: black, fontWeight: FontWeight.w600),
        titleSmall: GoogleFonts.notoSansThai(color: black, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.notoSansThai(color: black),
        bodyMedium: GoogleFonts.notoSansThai(color: black),
        bodySmall: GoogleFonts.notoSansThai(color: darkGray),
        labelLarge: GoogleFonts.notoSansThai(color: black, fontWeight: FontWeight.w600),
        labelMedium: GoogleFonts.notoSansThai(color: darkGray),
        labelSmall: GoogleFonts.notoSansThai(color: mutedGray),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: white,
        foregroundColor: black,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.notoSansThai(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: black,
        ),
        shape: const Border(
          bottom: BorderSide(color: borderGray, width: 1),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: borderGray,
        thickness: 1,
        space: 1,
      ),
      // ปุ่มหลักแบบเหลี่ยม (มุมโค้ง = 0) ตามสไตล์มินิมอล Uniqlo
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: black,
          foregroundColor: white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 48),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
          textStyle: GoogleFonts.notoSansThai(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: black,
          side: const BorderSide(color: black, width: 1),
          minimumSize: const Size(double.infinity, 48),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
          textStyle: GoogleFonts.notoSansThai(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: black,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
          ),
          textStyle: GoogleFonts.notoSansThai(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceGray,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: borderGray),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: borderGray),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: black, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.zero,
          borderSide: BorderSide(color: primaryRed),
        ),
        labelStyle: GoogleFonts.notoSansThai(
          fontSize: 14,
          color: darkGray,
        ),
        floatingLabelStyle: GoogleFonts.notoSansThai(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: black,
        ),
        hintStyle: GoogleFonts.notoSansThai(
          fontSize: 14,
          color: mutedGray,
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: white,
        selectedItemColor: primaryRed,
        unselectedItemColor: mutedGray,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.notoSansThai(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.notoSansThai(
          fontSize: 11,
          fontWeight: FontWeight.w400,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: black,
        contentTextStyle: GoogleFonts.notoSansThai(
          color: white,
          fontSize: 13,
        ),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
        ),
      ),
    );
  }
}
