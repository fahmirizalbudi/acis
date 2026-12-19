import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import 'design_system.dart';

class DebtSummaryCard extends StatelessWidget {
  const DebtSummaryCard({
    super.key,
    required this.store,
    required this.screenWidth,
    required this.onDebtTap,
    required this.onReceivableTap,
  });

  final WalletStore store;
  final double screenWidth;
  final VoidCallback onDebtTap;
  final VoidCallback onReceivableTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: 'Hutang & Piutang', screenWidth: screenWidth),
        Row(
          children: [
            Expanded(
              child: _SeparateDebtCard(
                screenWidth: screenWidth,
                icon: HugeIcons.strokeRoundedArrowUpRight01,
                iconBg: AppColors.spendingBg,
                iconColor: AppColors.spendingIcon,
                title: 'Hutang',
                countLabel: '${store.activeDebtCount} Aktif',
                amount:
                    'Rp ${WalletDummyData.formatIdr(store.totalOutstandingDebt)}',
                onTap: onDebtTap,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _SeparateDebtCard(
                screenWidth: screenWidth,
                icon: HugeIcons.strokeRoundedArrowDownLeft01,
                iconBg: AppColors.incomeBg,
                iconColor: AppColors.accentDarkGreen,
                title: 'Piutang',
                countLabel: '${store.activeReceivableCount} Aktif',
                amount:
                    'Rp ${WalletDummyData.formatIdr(store.totalOutstandingReceivables)}',
                onTap: onReceivableTap,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _SeparateDebtCard extends StatelessWidget {
  const _SeparateDebtCard({
    required this.screenWidth,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.countLabel,
    required this.amount,
    required this.onTap,
  });

  final double screenWidth;
  final List<List<dynamic>> icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String countLabel;
  final String amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(AppRadii.cardItem),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.cardItem),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: iconBg,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: HugeIcon(icon: icon, size: 18, color: iconColor),
                  ),
                  Text(
                    countLabel,
                    style: AppTypography.caption.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: AppTypography.itemTitle),
              const SizedBox(height: 2),
              Text(
                amount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.itemAmount,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
