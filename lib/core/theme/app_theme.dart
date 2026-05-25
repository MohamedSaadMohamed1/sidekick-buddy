import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color background = Color(0xFF090A0F);
  static const Color cardBackground = Color(0xFF141622);
  static const Color cardBorder = Color(0xFF222539);
  
  static const Color neonPurple = Color(0xFF825EE4);
  static const Color neonMint = Color(0xFF00F2FE);
  static const Color neonPink = Color(0xFFFD79A8);
  static const Color neonGreen = Color(0xFF2ECC71);
  static const Color neonRed = Color(0xFFFF7675);
  static const Color neonGold = Color(0xFFF1C40F);
  
  static const Color textPrimary = Color(0xFFF1F2F6);
  static const Color textSecondary = Color(0xFF8B92B0);
  static const Color textMuted = Color(0xFF535A75);

  static const LinearGradient purpleMintGradient = LinearGradient(
    colors: [neonPurple, neonMint],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGlassGradient = LinearGradient(
    colors: [
      Color(0x0F825EE4),
      Color(0x0500F2FE),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Metal/Glass visual styles for credit cards
  static const LinearGradient bankCardGradient = LinearGradient(
    colors: [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cashCardGradient = LinearGradient(
    colors: [Color(0xFF11998e), Color(0xFF38ef7d)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldCardGradient = LinearGradient(
    colors: [Color(0xFFbf953f), Color(0xFFfcf6ba), Color(0xFFb38728), Color(0xFFfbf5b7)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cryptoCardGradient = LinearGradient(
    colors: [Color(0xFFec008c), Color(0xFFfc6767)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient defaultCardGradient = LinearGradient(
    colors: [Color(0xFF4e54c8), Color(0xFF8f94fb)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      primaryColor: AppColors.neonPurple,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neonPurple,
        secondary: AppColors.neonMint,
        surface: AppColors.cardBackground,
        error: AppColors.neonRed,
      ),
      textTheme: GoogleFonts.outfitTextTheme(
        const TextTheme(
          displayLarge: TextStyle(color: AppColors.textPrimary, fontSize: 32, fontWeight: FontWeight.w700),
          headlineLarge: TextStyle(color: AppColors.textPrimary, fontSize: 24, fontWeight: FontWeight.bold),
          headlineMedium: TextStyle(color: AppColors.textPrimary, fontSize: 20, fontWeight: FontWeight.w600),
          titleLarge: TextStyle(color: AppColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
          titleMedium: TextStyle(color: AppColors.textPrimary, fontSize: 16, fontWeight: FontWeight.w500),
          bodyLarge: TextStyle(color: AppColors.textPrimary, fontSize: 14, fontWeight: FontWeight.normal),
          bodyMedium: TextStyle(color: AppColors.textSecondary, fontSize: 12, fontWeight: FontWeight.normal),
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardBackground,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.cardBorder, width: 1.5),
        ),
        elevation: 0,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.cardBackground,
        selectedItemColor: AppColors.neonPurple,
        unselectedItemColor: AppColors.textMuted,
        type: BottomNavigationBarType.fixed,
        elevation: 10,
      ),
    );
  }
}
