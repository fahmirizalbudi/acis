import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';
import 'custom_marks.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.isBalanceHidden,
    required this.onToggleVisibility,
    required this.onTopUpTap,
    required this.cardPadding,
    required this.screenWidth,
  });

  final bool isBalanceHidden;
  final VoidCallback onToggleVisibility;
  final VoidCallback onTopUpTap;
  final double cardPadding;
  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    final codeSize = (screenWidth * 0.035).clamp(14.0, 16.0);
    final nominalSize = (screenWidth * 0.062).clamp(23.0, 30.0);
    final statValueSize = (screenWidth * 0.032).clamp(12.0, 13.0);

    return Container(
      padding: EdgeInsets.all(cardPadding),
      decoration: BoxDecoration(
        color: AppColors.surfaceWhite,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderCard, width: 1),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F141715),
            blurRadius: 30,
            offset: Offset(0, 10),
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
                padding: const EdgeInsets.fromLTRB(9, 7, 14, 7),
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
                          icon: isBalanceHidden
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
            'Saldo Tersedia',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.only(bottom: 18),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.borderLight, width: 1),
              ),
            ),
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Row(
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
                              isBalanceHidden
                                  ? '••••••••'
                                  : WalletDummyData.formatIdr(
                                      WalletDummyData.availableMainBalance,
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
                    _TopUpButton(onTap: onTopUpTap),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final stackSingleColumn = screenWidth <= 340;
              final spendingStat = _StatItem(
                icon: HugeIcons.strokeRoundedCalendar03,
                iconSize: 19,
                iconBg: AppColors.spendingBg,
                iconColor: AppColors.spendingIcon,
                label: 'Pengeluaran Bulanan',
                value:
                    'Rp ${WalletDummyData.formatIdr(WalletDummyData.monthlySpending)}',
                valueFontSize: statValueSize,
              );
              final savedStat = _StatItem(
                icon: HugeIcons.strokeRoundedPiggyBank,
                iconSize: 20,
                iconBg: AppColors.savedBg,
                iconColor: AppColors.savedIcon,
                label: 'Tersimpan',
                value:
                    'Rp ${WalletDummyData.formatIdr(WalletDummyData.totalSaved)}',
                valueFontSize: statValueSize,
              );

              if (stackSingleColumn) {
                return Column(
                  children: [
                    spendingStat,
                    const SizedBox(height: 12),
                    savedStat,
                  ],
                );
              }

              return Row(
                children: [
                  Expanded(child: spendingStat),
                  const SizedBox(width: 12),
                  Expanded(child: savedStat),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TopUpButton extends StatelessWidget {
  const _TopUpButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.accentOlive,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        hoverColor: AppColors.accentOliveHover,
        splashColor: AppColors.accentOliveHover.withValues(alpha: 0.3),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Center(
              child: Text(
                'Isi Saldo',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.surfaceWhite,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
    required this.icon,
    required this.iconSize,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueFontSize,
  });

  final List<List<dynamic>> icon;
  final double iconSize;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final double valueFontSize;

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
          child: HugeIcon(icon: icon, size: iconSize, color: iconColor),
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
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: valueFontSize,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
