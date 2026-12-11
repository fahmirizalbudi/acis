import 'package:flutter_svg/flutter_svg.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:idn_finlogos/idn_finlogos.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';

class WalletView extends StatefulWidget {
  const WalletView({
    super.key,
    required this.store,
    required this.screenWidth,
    required this.topInset,
    required this.isDesktop,
    required this.bottomPadding,
    required this.onSettingsTap,
    required this.onLinkAccountTap,
    required this.onWalletTap,
    this.onRefresh,
  });

  final WalletStore store;
  final double screenWidth;
  final double topInset;
  final bool isDesktop;
  final double bottomPadding;
  final VoidCallback onSettingsTap;
  final VoidCallback onLinkAccountTap;
  final ValueChanged<ConnectedWalletData> onWalletTap;
  final Future<void> Function()? onRefresh;

  @override
  State<WalletView> createState() => _WalletViewState();
}

class _WalletViewState extends State<WalletView> {
  bool _isBalanceHidden = false;

  @override
  Widget build(BuildContext context) {
    final screenWidth = widget.screenWidth;
    final wallets = widget.store.wallets;

    return WalletBackdropPage(
      screenWidth: screenWidth,
      topInset: widget.topInset,
      isDesktop: widget.isDesktop,
      bottomPadding: widget.bottomPadding,
      onRefresh: widget.onRefresh,
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              'Dompet Saya',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.pageTitle(screenWidth),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          HeaderCircleButton(
            semanticLabel: 'Pengaturan Dompet',
            icon: HugeIcons.strokeRoundedMoreHorizontal,
            onTap: widget.onSettingsTap,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          HeroCardContainer(
            screenWidth: screenWidth,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const CurrencyFlagPill(),
                    EyeVisibilityButton(
                      isHidden: _isBalanceHidden,
                      onTap: () {
                        setState(() => _isBalanceHidden = !_isBalanceHidden);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Total Saldo Gabungan',
                  style: AppTypography.subtitle,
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
                          const Text('Rp', style: AppTypography.currencyPrefix),
                          const SizedBox(width: 6),
                          Flexible(
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 180),
                              switchInCurve: Curves.easeOut,
                              switchOutCurve: Curves.easeIn,
                              child: Text(
                                _isBalanceHidden
                                    ? '•••••••'
                                    : WalletDummyData.formatIdr(
                                        widget.store.totalCombinedBalance,
                                      ),
                                key: ValueKey<bool>(_isBalanceHidden),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.balanceDisplay(
                                  screenWidth,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    PrimaryPillButton(
                      label: 'Tambah Akun',
                      leadingIcon: HugeIcons.strokeRoundedAdd01,
                      onTap: widget.onLinkAccountTap,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xxl),
          SectionHeader(
            title: 'Akun Terhubung',
            screenWidth: screenWidth,
            trailing: Text(
              '${wallets.length} Akun',
              style: AppTypography.subtitle.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (wallets.isEmpty)
            EmptyStateCard(
              icon: HugeIcons.strokeRoundedWallet01,
              title: 'Belum ada akun dompet',
              subtitle:
                  'Tambahkan rekening bank, e-wallet, atau uang tunai pertamamu.',
              actionLabel: 'Tambah Akun',
              onActionTap: widget.onLinkAccountTap,
            )
          else
            _buildWalletsGrid(screenWidth, wallets),
        ],
      ),
    );
  }

  Widget _buildWalletsGrid(
    double screenWidth,
    List<ConnectedWalletData> wallets,
  ) {
    final isTwoColumn = screenWidth >= 640;
    final gap = isTwoColumn ? 14.0 : AppSpacing.md;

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
    final logo =
        item.logoSlug != null ? IdnFinLogos.get(item.logoSlug!) : null;

    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadii.cardItem),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.cardItem),
        hoverColor: AppColors.surfaceHover,
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.cardItem),
            border: AppBorders.card,
            boxShadow: AppShadows.subtleCard,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    if (logo != null) ...[
                      SizedBox(
                        width: 54,
                        height: 44,
                        child: Center(
                          child: SvgPicture.asset(
                            logo.assetPath,
                            width: 52,
                            height: 42,
                            fit: BoxFit.contain,
                            semanticsLabel: logo.name,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.itemTitle,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.accountMasked,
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
                    'Rp ${isHidden ? '•••••••' : item.formattedBalance}',
                    style: AppTypography.itemAmount,
                  ),
                  const SizedBox(height: 2),
                  Text(item.type, style: AppTypography.caption),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
