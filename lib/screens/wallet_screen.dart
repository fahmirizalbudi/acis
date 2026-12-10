import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/custom_marks.dart';

class ConnectedWalletItem {
  const ConnectedWalletItem({
    required this.name,
    required this.accountMasked,
    required this.amount,
    required this.type,
    required this.badgeBgColor,
    required this.badgeFgColor,
    this.badgeText,
    this.badgeIcon,
  });

  final String name;
  final String accountMasked;
  final String amount;
  final String type;
  final Color badgeBgColor;
  final Color badgeFgColor;
  final String? badgeText;
  final List<List<dynamic>>? badgeIcon;
}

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
  final ValueChanged<ConnectedWalletItem> onWalletTap;

  static const List<ConnectedWalletItem> wallets = [
    ConnectedWalletItem(
      name: 'Main Wallet',
      accountMasked: 'Primary Balance • •••• 0812',
      amount: '1.503.000',
      type: 'E-Wallet',
      badgeBgColor: Color(0xFFEEF4E6),
      badgeFgColor: AppColors.accentOlive,
      badgeIcon: HugeIcons.strokeRoundedWallet01,
    ),
    ConnectedWalletItem(
      name: 'SeaBank',
      accountMasked: '•••• •••• 7741',
      amount: '6.450.000',
      type: 'Digital Bank',
      badgeBgColor: Color(0xFFFFF3EB),
      badgeFgColor: Color(0xFFF05A22),
      badgeText: 'Sea',
    ),
    ConnectedWalletItem(
      name: 'Bank Central Asia',
      accountMasked: '•••• •••• 3920',
      amount: '9.800.000',
      type: 'Bank Account',
      badgeBgColor: Color(0xFFEBF3FC),
      badgeFgColor: Color(0xFF005BAA),
      badgeText: 'BCA',
    ),
    ConnectedWalletItem(
      name: 'Bank Mandiri',
      accountMasked: '•••• •••• 5108',
      amount: '4.200.000',
      type: 'Bank Account',
      badgeBgColor: Color(0xFFFDF8E7),
      badgeFgColor: Color(0xFF003D79),
      badgeText: 'MDR',
    ),
    ConnectedWalletItem(
      name: 'Bank Jago',
      accountMasked: '•••• •••• 8824',
      amount: '1.650.000',
      type: 'Digital Bank',
      badgeBgColor: Color(0xFFFEF6E6),
      badgeFgColor: Color(0xFFC97A00),
      badgeText: 'Jago',
    ),
    ConnectedWalletItem(
      name: 'GoPay',
      accountMasked: '0812 •••• 9940',
      amount: '650.000',
      type: 'E-Wallet',
      badgeBgColor: Color(0xFFEAF7FB),
      badgeFgColor: Color(0xFF00880D),
      badgeText: 'GP',
    ),
  ];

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
                      'My Wallet',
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
                    label: 'Wallet Settings',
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
                            'Connected Wallets',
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
                        const Text(
                          '6 Accounts',
                          style: TextStyle(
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
    const wallets = WalletView.wallets;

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
                      'Indonesian IDR',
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
                label: 'Toggle Balance Visibility',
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
            'Total Combined Balance',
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
                      'IDR',
                      style: TextStyle(
                        fontSize: codeSize,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isHidden ? '•••••••' : '24.253.000',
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
                            'Link Account',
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

  final ConnectedWalletItem item;
  final bool isHidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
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
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: item.badgeBgColor,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: item.badgeIcon != null
                          ? HugeIcon(
                              icon: item.badgeIcon!,
                              size: 22,
                              color: item.badgeFgColor,
                            )
                          : Text(
                              item.badgeText ?? '',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.26,
                                color: item.badgeFgColor,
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
                    'IDR ${isHidden ? '•••••••' : item.amount}',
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
