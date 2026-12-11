import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

class AppColors {
  AppColors._();

  static const Color bgOuter = Color(0xFFF4F6F5);
  static const Color bgApp = Color(0xFFFFFFFF);
  static const Color bgHeaderTop = Color(0xFFECF1EE);
  static const Color bgHeaderBottom = Color(0xFFF1F5F3);
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color surfaceMuted = Color(0xFFFBFCFB);
  static const Color surfacePill = Color(0xFFF7F8F7);
  static const Color surfaceHover = Color(0xFFF8FAF9);

  static const Color textPrimary = Color(0xFF141715);
  static const Color textSecondary = Color(0xFF757B78);
  static const Color textMuted = Color(0xFF8E9491);
  static const Color textQuickLabel = Color(0xFF5B615E);
  static const Color textCurrencyPill = Color(0xFF363B38);
  static const Color textNavInactive = Color(0xFF6B716E);
  static const Color iconSecondary = Color(0xFF4A504D);

  static const Color accentOlive = Color(0xFF5D7334);
  static const Color accentOliveHover = Color(0xFF4F622C);
  static const Color accentOliveTint = Color(0xFFEEF4E6);
  static const Color accentDarkGreen = Color(0xFF165134);
  static const Color accentDarkGreenTint = Color(0xFFEEF6F1);
  static const Color accentLime = Color(0xFFC4F078);
  static const Color scanIconDark = Color(0xFF162211);

  static const Color amountRed = Color(0xFFD94141);
  static const Color notifDotRed = Color(0xFFE04848);
  static const Color flagRed = Color(0xFFE02424);

  static const Color spendingBg = Color(0xFFFDF4F4);
  static const Color spendingIcon = Color(0xFFD64545);
  static const Color incomeBg = Color(0xFFEDF7F1);
  static const Color savedBg = Color(0xFFF4F2FD);
  static const Color savedIcon = Color(0xFF6B5CE7);

  static const Color borderLight = Color(0xFFEDF0EE);
  static const Color borderCard = Color(0xFFECEEED);
  static const Color borderSubtle = Color(0xFFF0F2F1);
  static const Color borderInput = Color(0xFFEAEDEB);
  static const Color avatarFallbackBg = Color(0xFF1D5C57);
}

class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;

  static double pageHorizontal(double screenWidth) =>
      screenWidth >= 640 ? xxxl : lg;

  static double heroCardPadding(double screenWidth) =>
      screenWidth >= 640 ? xxl : xl;
}

class AppRadii {
  AppRadii._();

  static const double listTile = 14;
  static const double iconBadge = 14;
  static const double innerBox = 16;
  static const double cardItem = 18;
  static const double cardHero = 22;
  static const double desktopShell = 28;
  static const double pill = 999;
}

class AppSizes {
  AppSizes._();

  static const double maxShellWidth = 1040;
  static const double tapTarget = 44;
  static const double headerBarHeight = 46;
  static const double headerBottomGap = 20;
  static const double backdropOverlap = 100;
  static const double bottomNavHeight = 74;
  static const double scanButton = 58;
  static const double headerIcon = 20;
  static const double listAvatar = 44;
}

class AppBorders {
  AppBorders._();

  static const Border card = Border.fromBorderSide(
    BorderSide(color: AppColors.borderCard, width: 1),
  );

  static const Border subtle = Border.fromBorderSide(
    BorderSide(color: AppColors.borderSubtle, width: 1),
  );

  static const Border input = Border.fromBorderSide(
    BorderSide(color: AppColors.borderInput, width: 1),
  );

  static const Border dividerBottom = Border(
    bottom: BorderSide(color: AppColors.borderLight, width: 1),
  );
}

class AppShadows {
  AppShadows._();

  static const List<BoxShadow> heroCard = [
    BoxShadow(
      color: Color(0x0B141715),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  // Kosong untuk item list/grid agar rendering tetap ringan di HP kentang.
  static const List<BoxShadow> subtleCard = [];

  static const List<BoxShadow> iconButton = [
    BoxShadow(
      color: Color(0x06000000),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const List<BoxShadow> desktopShell = [
    BoxShadow(
      color: Color(0x0C141715),
      blurRadius: 32,
      offset: Offset(0, 12),
    ),
  ];
}

class AppTypography {
  AppTypography._();

  static TextStyle pageTitle(double screenWidth) => TextStyle(
        fontSize: screenWidth >= 640 ? 22 : 20,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      );

  static TextStyle balanceDisplay(double screenWidth) => TextStyle(
        fontSize: screenWidth >= 640 ? 30 : 26,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
        letterSpacing: -0.6,
        height: 1.15,
      );

  static const TextStyle currencyPrefix = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static TextStyle sectionTitle(double screenWidth) => TextStyle(
        fontSize: screenWidth >= 640 ? 17 : 16,
        fontWeight: FontWeight.w700,
        color: AppColors.textPrimary,
      );

  static const TextStyle itemTitle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.textPrimary,
  );

  static const TextStyle itemAmount = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle summaryAmount = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w700,
    color: AppColors.textPrimary,
  );

  static const TextStyle buttonLabel = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.surfaceWhite,
  );

  static const TextStyle subtitle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );

  static const TextStyle mutedSubtitle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: AppColors.textMuted,
  );

  static const TextStyle caption = TextStyle(
    fontSize: 11.5,
    fontWeight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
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
