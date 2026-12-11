import 'dart:async';

import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';
import 'custom_marks.dart';

OverlayEntry? _activeToastEntry;
Timer? _activeToastTimer;

void showAppToast(BuildContext context, String message) {
  _activeToastTimer?.cancel();
  _activeToastEntry?.remove();
  _activeToastEntry = null;

  final overlay = Overlay.maybeOf(context);
  if (overlay == null) return;

  final bottomInset = MediaQuery.paddingOf(context).bottom;
  late final OverlayEntry entry;
  entry = OverlayEntry(
    builder: (ctx) => Positioned(
      left: AppSpacing.xl,
      right: AppSpacing.xl,
      bottom: AppSizes.bottomNavHeight + bottomInset + AppSpacing.lg,
      child: IgnorePointer(
        child: Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 10,
              ),
              decoration: BoxDecoration(
                color: const Color(0xE6141715),
                borderRadius: BorderRadius.circular(AppRadii.pill),
                boxShadow: AppShadows.heroCard,
              ),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: AppTypography.buttonLabel.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  overlay.insert(entry);
  _activeToastEntry = entry;
  _activeToastTimer = Timer(const Duration(seconds: 2), () {
    entry.remove();
    if (_activeToastEntry == entry) {
      _activeToastEntry = null;
    }
  });
}

class WalletBackdropPage extends StatelessWidget {
  const WalletBackdropPage({
    super.key,
    required this.screenWidth,
    required this.topInset,
    required this.isDesktop,
    required this.bottomPadding,
    required this.header,
    required this.body,
    this.onRefresh,
  });

  final double screenWidth;
  final double topInset;
  final bool isDesktop;
  final double bottomPadding;
  final Widget header;
  final Widget body;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final horizontalPad = AppSpacing.pageHorizontal(screenWidth);
    final headerTopPad =
        topInset + (screenWidth >= 640 ? AppSpacing.xxl : AppSpacing.xl);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          width: double.infinity,
          padding: EdgeInsets.fromLTRB(
            horizontalPad,
            headerTopPad,
            horizontalPad,
            AppSizes.headerBottomGap,
          ),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.bgHeaderTop, AppColors.bgHeaderBottom],
            ),
            borderRadius: isDesktop
                ? const BorderRadius.vertical(
                    top: Radius.circular(AppRadii.desktopShell),
                  )
                : null,
          ),
          child: SizedBox(
            height: AppSizes.headerBarHeight,
            child: header,
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.accentOlive,
            backgroundColor: AppColors.surfaceWhite,
            onRefresh: onRefresh ?? () async {},
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.only(bottom: bottomPadding),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    height: AppSizes.backdropOverlap,
                    color: AppColors.bgHeaderBottom,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontalPad),
                    child: body,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class HeaderCircleButton extends StatelessWidget {
  const HeaderCircleButton({
    super.key,
    required this.semanticLabel,
    required this.icon,
    required this.onTap,
    this.showBadgeDot = false,
  });

  final String semanticLabel;
  final List<List<dynamic>> icon;
  final VoidCallback onTap;
  final bool showBadgeDot;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: AppColors.surfaceWhite,
        shape: CircleBorder(
          side: BorderSide(
            color: AppColors.textPrimary.withValues(alpha: 0.04),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Container(
            width: AppSizes.tapTarget,
            height: AppSizes.tapTarget,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: AppShadows.iconButton,
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                HugeIcon(
                  icon: icon,
                  size: AppSizes.headerIcon,
                  color: AppColors.textPrimary,
                ),
                if (showBadgeDot)
                  Positioned(
                    top: 10,
                    right: 11,
                    child: Container(
                      width: 8.5,
                      height: 8.5,
                      decoration: BoxDecoration(
                        color: AppColors.notifDotRed,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.surfaceWhite,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HeroCardContainer extends StatelessWidget {
  const HeroCardContainer({
    super.key,
    required this.screenWidth,
    required this.child,
  });

  final double screenWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(AppSpacing.heroCardPadding(screenWidth)),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(AppRadii.cardHero),
        border: AppBorders.subtle,
        boxShadow: AppShadows.heroCard,
      ),
      child: child,
    );
  }
}

class CurrencyFlagPill extends StatelessWidget {
  const CurrencyFlagPill({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
      decoration: BoxDecoration(
        color: AppColors.surfacePill,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IndonesianFlagIcon(size: 18),
          SizedBox(width: AppSpacing.sm),
          Text(
            'Rupiah Indonesia',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textCurrencyPill,
            ),
          ),
        ],
      ),
    );
  }
}

class EyeVisibilityButton extends StatelessWidget {
  const EyeVisibilityButton({
    super.key,
    required this.isHidden,
    required this.onTap,
  });

  final bool isHidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Sembunyikan atau Tampilkan Saldo',
      child: Material(
        color: AppColors.surfacePill,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: SizedBox(
            width: AppSizes.tapTarget,
            height: AppSizes.tapTarget,
            child: Center(
              child: HugeIcon(
                icon: isHidden
                    ? HugeIcons.strokeRoundedEye
                    : HugeIcons.strokeRoundedEyeOff,
                size: 18,
                color: AppColors.iconSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PrimaryPillButton extends StatelessWidget {
  const PrimaryPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.leadingIcon,
  });

  final String label;
  final VoidCallback onTap;
  final List<List<dynamic>>? leadingIcon;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accentOlive,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        hoverColor: AppColors.accentOliveHover,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xl,
              vertical: 10,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (leadingIcon != null) ...[
                  HugeIcon(
                    icon: leadingIcon!,
                    size: 16,
                    color: AppColors.surfaceWhite,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(label, style: AppTypography.buttonLabel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    required this.screenWidth,
    this.trailing,
  });

  final String title;
  final double screenWidth;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: SizedBox(
        height: 28,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.sectionTitle(screenWidth),
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.md),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}

class TransactionListTile extends StatelessWidget {
  const TransactionListTile({
    super.key,
    required this.item,
    required this.category,
    required this.isCard,
    required this.onTap,
  });

  final WalletTransactionData item;
  final CategoryData category;
  final bool isCard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {

    return Material(
      color: isCard ? AppColors.surfaceWhite : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.listTile),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.listTile),
        hoverColor: AppColors.surfaceHover,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: EdgeInsets.symmetric(
            horizontal: isCard ? 14 : AppSpacing.sm,
            vertical: isCard ? AppSpacing.md : 6,
          ),
          decoration: isCard
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadii.listTile),
                  border: AppBorders.subtle,
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: AppSizes.listAvatar,
                      height: AppSizes.listAvatar,
                      decoration: BoxDecoration(
                        color: category.bgColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: HugeIcon(
                        icon: category.icon,
                        size: AppSizes.headerIcon,
                        color: category.fgColor,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.itemTitle,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${item.timeLabel} – ${category.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.mutedSubtitle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.formattedAmount,
                    style: AppTypography.itemAmount.copyWith(
                      color: item.isIncome
                          ? AppColors.textPrimary
                          : AppColors.amountRed,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(item.status, style: AppTypography.caption),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onActionTap,
  });

  final List<List<dynamic>> icon;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.cardItem),
        border: AppBorders.subtle,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.accentOliveTint,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: HugeIcon(
              icon: icon,
              size: 22,
              color: AppColors.accentOlive,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTypography.itemTitle,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: AppTypography.subtitle,
          ),
          if (actionLabel != null && onActionTap != null) ...[
            const SizedBox(height: AppSpacing.lg),
            PrimaryPillButton(
              label: actionLabel!,
              onTap: onActionTap!,
            ),
          ],
        ],
      ),
    );
  }
}
