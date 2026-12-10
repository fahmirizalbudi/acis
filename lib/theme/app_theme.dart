import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color bgOuter = Color(0xFFF4F6F5);
  static const Color bgApp = Color(0xFFFFFFFF);
  static const Color bgHeaderTop = Color(0xFFECF1EE);
  static const Color bgHeaderBottom = Color(0xFFF1F5F3);
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF141715);
  static const Color textSecondary = Color(0xFF757B78);
  static const Color textMuted = Color(0xFF8E9491);
  static const Color textQuickLabel = Color(0xFF5B615E);
  static const Color textCurrencyPill = Color(0xFF363B38);
  static const Color textNavInactive = Color(0xFF6B716E);

  static const Color accentOlive = Color(0xFF5D7334);
  static const Color accentOliveHover = Color(0xFF4F622C);
  static const Color accentDarkGreen = Color(0xFF165134);
  static const Color accentLime = Color(0xFFC4F078);
  static const Color scanIconDark = Color(0xFF162211);

  static const Color amountRed = Color(0xFFD94141);
  static const Color notifDotRed = Color(0xFFE04848);
  static const Color flagRed = Color(0xFFE02424);

  static const Color spendingBg = Color(0xFFFDF4F4);
  static const Color spendingIcon = Color(0xFFD64545);
  static const Color savedBg = Color(0xFFF4F2FD);
  static const Color savedIcon = Color(0xFF6B5CE7);

  static const Color borderLight = Color(0xFFEDF0EE);
  static const Color borderCard = Color(0xFFF2F4F3);
  static const Color borderSubtle = Color(0xFFF0F2F1);
  static const Color pillBg = Color(0xFFF7F8F7);
  static const Color quickBoxBg = Color(0xFFFBFCFB);
  static const Color avatarFallbackBg = Color(0xFF1D5C57);
  static const Color initialsAvatarBg = Color(0xFF161D1A);
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final fontFamily = GoogleFonts.plusJakartaSans().fontFamily;
    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      scaffoldBackgroundColor: AppColors.bgApp,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.accentDarkGreen,
        surface: AppColors.bgApp,
      ),
    );
  }
}
