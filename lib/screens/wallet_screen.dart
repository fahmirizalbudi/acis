import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idn_finlogos/idn_finlogos.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';
import '../widgets/custom_marks.dart';

class WalletView extends StatefulWidget {
  const WalletView({
    super.key,
    required this.screenWidth,
    required this.topInset,
    required this.isDesktop,
    required this.onSettingsTap,
    required this.onLinkAccountTap,
    required this.onWalletTap,
  });

  final double screenWidth;
  final double topInset;
  final bool isDesktop;
  final VoidCallback onSettingsTap;
  final VoidCallback onLinkAccountTap;
  final ValueChanged<ConnectedWalletData> onWalletTap;

  @override
  State<WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<WalletView> {
  bool _isBalanceHidden = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = widget.screenWidth;
    final horizontalPad = (screenWidth * 0.04).clamp(16.0, 32.0);
    final headerTopPad =
        widget.topInset + (screenWidth * 0.04).clamp(20.0, 28.0);
    final overlapAmount = (screenWidth * 0.11).clamp(86.0, 102.0);
    final backdropBottomExtra = (screenWidth * 0.03).clamp(16.0, 24.0);
    final sectionGap = (screenWidth * 0.04).clamp(22.0, 28.0);
    final titleSize = (screenWidth * 0.045).clamp(18.0, 22.0);
    final sectionTitleSize = (screenWidth * 0.04).clamp(15.0, 17.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                headerTopPad,
                horizontalPad,
                overlapAmount + backdropBottomExtra,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [AppColors.bgHeaderTop, AppColors.bgHeaderBottom],
                ),
                borderRadius: widget.isDesktop
                    ? const BorderRadius.vertical(top: Radius.circular(28))
                    : null,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Dompet Saya',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: titleSize,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.01 * titleSize,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Semantics(
                    button: true,
                    label: 'Pengaturan Dompet',
                    child: Material(
                      color: AppColors.surfaceWhite,
                      shape: CircleBorder(
                        side: BorderSide(
                          color: AppColors.textPrimary.withValues(alpha: 0.04),
                          width: 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: widget.onSettingsTap,
                        customBorder: const CircleBorder(),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x08000000),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const HugeIcon(
                            icon: HugeIcons.strokeRoundedMoreHorizontal,
                            size: 21,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                headerTopPad + 44 + backdropBottomExtra,
                horizontalPad,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TotalCombinedBalanceCard(
                    screenWidth: screenWidth,
                    isHidden: _isBalanceHidden,
                    onToggleVisibility: () {
                      setState(() => _isBalanceHidden = !_isBalanceHidden);
                    },
                    onLinkAccountTap: widget.onLinkAccountTap,
                  ),
                  SizedBox(height: sectionGap),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Akun Terhubung',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: sectionTitleSize,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${WalletDummyData.wallets.length} Akun',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildWalletsGrid(screenWidth),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: widget.isDesktop ? 36 : 16),
      ],
    );
  }

  Widget _buildWalletsGrid(double screenWidth) {
    final isTwoColumn = screenWidth >= 640;
    final gap = isTwoColumn ? 14.0 : 12.0;
    const wallets = WalletDummyData.wallets;

    if (!isTwoColumn) {
      return Column(
        children: [
          for (var i = 0; i < wallets.length; i++) ...[
            if (i > 0) SizedBox(height: gap),
            _WalletItemCard(
              item: wallets[i],
              isHidden: _isBalanceHidden,
              onTap: () => widget.onWalletTap(wallets[i]),
            ),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (var i = 0; i < wallets.length; i += 2) {
      if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
      rows.add(
        Row(
          children: [
            Expanded(
              child: _WalletItemCard(
                item: wallets[i],
                isHidden: _isBalanceHidden,
                onTap: () => widget.onWalletTap(wallets[i]),
              ),
            ),
            SizedBox(width: gap),
            if (i + 1 < wallets.length)
              Expanded(
                child: _WalletItemCard(
                  item: wallets[i + 1],
                  isHidden: _isBalanceHidden,
                  onTap: () => widget.onWalletTap(wallets[i + 1]),
                ),
              )
            else
              const Expanded(child: SizedBox.shrink()),
          ],
        ),
      );
    }
    return Column(children: rows);
  }
}

class _TotalCombinedBalanceCard extends StatelessWidget {
  const _TotalCombinedBalanceCard({
    required this.screenWidth,
    required this.isHidden,
    required this.onToggleVisibility,
    required this.onLinkAccountTap,
  });

  final double screenWidth;
  final bool isHidden;
  final VoidCallback onToggleVisibility;
  final VoidCallback onLinkAccountTap;

  @override
  Widget build(BuildContext context) {
    final cardPadding = (screenWidth * 0.04).clamp(18.0, 24.0);
    final codeSize = (screenWidth * 0.035).clamp(14.0, 16.0);
    final nominalSize = (screenWidth * 0.065).clamp(24.0, 30.0);

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0E141715),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
                decoration: BoxDecoration(
                  color: AppColors.pillBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IndonesianFlagIcon(size: 18),
                    SizedBox(width: 8),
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
              ),
              Semantics(
                button: true,
                label: 'Sembunyikan atau Tampilkan Saldo',
                child: Material(
                  color: AppColors.pillBg,
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onToggleVisibility,
                    customBorder: const CircleBorder(),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: HugeIcon(
                          icon: isHidden
                              ? HugeIcons.strokeRoundedEye
                              : HugeIcons.strokeRoundedEyeOff,
                          size: 18,
                          color: const Color(0xFF4A504D),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Total Saldo Gabungan',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      'Rp',
                      style: TextStyle(
                        fontSize: codeSize,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isHidden
                            ? '•••••••'
                            : WalletDummyData.formatIdr(
                                WalletDummyData.totalCombinedBalance,
                              ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: nominalSize,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.02 * nominalSize,
                          height: 1.15,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Material(
                color: AppColors.accentOlive,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  onTap: onLinkAccountTap,
                  borderRadius: BorderRadius.circular(999),
                  hoverColor: AppColors.accentOliveHover,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          HugeIcon(
                            icon: HugeIcons.strokeRoundedAdd01,
                            size: 16,
                            color: AppColors.surfaceWhite,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'Tambah Akun',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.surfaceWhite,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _WalletItemCard extends StatelessWidget {
  const _WalletItemCard({
    required this.item,
    required this.isHidden,
    required this.onTap,
  });

  final ConnectedWalletData item;
  final bool isHidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final logo = IdnFinLogos.get(item.logoSlug);

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        hoverColor: const Color(0xFFFCFDFC),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFECEEED), width: 1),
            boxShadow: const [
              BoxShadow(
                color: Color(0x05141715),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    SizedBox(
                      width: 54,
                      height: 44,
                      child: Center(
                        child: logo != null
                            ? SvgPicture.asset(
                                logo.assetPath,
                                width: 52,
                                height: 42,
                                fit: BoxFit.contain,
                                semanticsLabel: logo.name,
                              )
                            : const HugeIcon(
                                icon: HugeIcons.strokeRoundedWallet01,
                                size: 30,
                                color: AppColors.accentOlive,
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.accountMasked,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Rp ${isHidden ? '•••••••' : item.formattedBalance}',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.type,
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
