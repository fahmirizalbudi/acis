import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';
import 'design_system.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({
    super.key,
    required this.screenWidth,
    required this.onSeeAllTap,
    required this.onTransactionTap,
  });

  final double screenWidth;
  final VoidCallback onSeeAllTap;
  final ValueChanged<WalletTransactionData> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final isDesktop = screenWidth >= 960;
    final recentItems = WalletDummyData.transactions.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: 'Transaksi Terbaru',
          screenWidth: screenWidth,
          trailing: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              onTap: onSeeAllTap,
              borderRadius: BorderRadius.circular(8),
              hoverColor: const Color(0xFFEEF5F1),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Lihat Semua',
                      style: AppTypography.buttonLabel.copyWith(
                        color: AppColors.accentDarkGreen,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    const HugeIcon(
                      icon: HugeIcons.strokeRoundedArrowRight01,
                      size: 15,
                      color: AppColors.accentDarkGreen,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (isDesktop)
          Row(
            children: [
              for (var i = 0; i < recentItems.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(
                  child: TransactionListTile(
                    item: recentItems[i],
                    isCard: true,
                    onTap: () => onTransactionTap(recentItems[i]),
                  ),
                ),
              ],
            ],
          )
        else
          Column(
            children: [
              for (var i = 0; i < recentItems.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                TransactionListTile(
                  item: recentItems[i],
                  isCard: false,
                  onTap: () => onTransactionTap(recentItems[i]),
                ),
              ],
            ],
          ),
      ],
    );
  }
}
