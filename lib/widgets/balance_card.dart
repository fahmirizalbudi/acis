import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';
import 'design_system.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.availableBalance,
    required this.monthlySpending,
    required this.monthlyIncome,
    required this.isBalanceHidden,
    required this.onToggleVisibility,
    required this.onTopUpTap,
    required this.screenWidth,
  });

  final int availableBalance;
  final int monthlySpending;
  final int monthlyIncome;
  final bool isBalanceHidden;
  final VoidCallback onToggleVisibility;
  final VoidCallback onTopUpTap;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    return HeroCardContainer(
      screenWidth: screenWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const CurrencyFlagPill(),
              EyeVisibilityButton(
                isHidden: isBalanceHidden,
                onTap: onToggleVisibility,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Saldo Tersedia', style: AppTypography.subtitle),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.only(bottom: 18),
            decoration: const BoxDecoration(border: AppBorders.dividerBottom),
            child: Row(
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
                            isBalanceHidden
                                ? '••••••••'
                                : WalletDummyData.formatIdr(availableBalance),
                            key: ValueKey<bool>(isBalanceHidden),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.balanceDisplay(screenWidth),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                PrimaryPillButton(label: 'Isi Saldo', onTap: onTopUpTap),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          LayoutBuilder(
            builder: (context, constraints) {
              final stackSingleColumn = screenWidth <= 340;
              final spendingStat = _StatItem(
                icon: HugeIcons.strokeRoundedCalendar03,
                iconBg: AppColors.spendingBg,
                iconColor: AppColors.spendingIcon,
                label: 'Pengeluaran Bulanan',
                value: 'Rp ${WalletDummyData.formatIdr(monthlySpending)}',
              );
              final incomeStat = _StatItem(
                icon: HugeIcons.strokeRoundedMoneyReceive01,
                iconBg: AppColors.incomeBg,
                iconColor: AppColors.accentDarkGreen,
                label: 'Pemasukan Bulan Ini',
                value: 'Rp ${WalletDummyData.formatIdr(monthlyIncome)}',
              );

              if (stackSingleColumn) {
                return Column(
                  children: [
                    spendingStat,
                    const SizedBox(height: AppSpacing.md),
                    incomeStat,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: spendingStat),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: incomeStat),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final List<List<dynamic>> icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: iconBg,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: HugeIcon(icon: icon, size: 19, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.caption,
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.itemAmount.copyWith(fontSize: 13),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
