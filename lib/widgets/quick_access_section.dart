import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'design_system.dart';

class QuickAccessItemData {
  const QuickAccessItemData({
    required this.label,
    required this.icon,
  });

  final String label;
  final List<List<dynamic>> icon;
}

class QuickAccessSection extends StatelessWidget {
  const QuickAccessSection({
    super.key,
    required this.screenWidth,
    required this.onItemTap,
  });

  final double screenWidth;
  final ValueChanged<String> onItemTap;

  static const List<QuickAccessItemData> items = [
    QuickAccessItemData(
      label: 'Pindah Saldo',
      icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal,
    ),
    QuickAccessItemData(
      label: 'Pengeluaran',
      icon: HugeIcons.strokeRoundedArrowUpRight01,
    ),
    QuickAccessItemData(
      label: 'Pemasukan',
      icon: HugeIcons.strokeRoundedArrowDownLeft01,
    ),
    QuickAccessItemData(
      label: 'Anggaran',
      icon: HugeIcons.strokeRoundedPiggyBank,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = screenWidth >= 960;
    final isTabletOrLarger = screenWidth >= 640;
    final columns = (isTabletOrLarger || screenWidth <= 330) ? 2 : 4;
    final gap = isTabletOrLarger ? AppSpacing.lg : AppSpacing.md;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title: 'Akses Cepat', screenWidth: screenWidth),
        _buildGrid(columns: columns, gap: gap),
      ],
    );

    if (isDesktop) {
      return Container(
        padding: const EdgeInsets.all(AppSpacing.xl),
        decoration: BoxDecoration(
          color: AppColors.surfaceMuted,
          borderRadius: BorderRadius.circular(AppRadii.cardHero),
          border: AppBorders.subtle,
        ),
        child: content,
      );
    }

    return content;
  }

  Widget _buildGrid({required int columns, required double gap}) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < columns; j++) {
        final index = i + j;
        if (j > 0) rowChildren.add(SizedBox(width: gap));
        if (index < items.length) {
          final item = items[index];
          rowChildren.add(
            Expanded(
              child: _QuickAccessTile(
                item: item,
                onTap: () => onItemTap(item.label),
              ),
            ),
          );
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: gap));
      rows.add(Row(children: rowChildren));
    }
    return Column(children: rows);
  }
}

class _QuickAccessTile extends StatelessWidget {
  const _QuickAccessTile({
    required this.item,
    required this.onTap,
  });

  final QuickAccessItemData item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.cardItem),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.cardItem),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 82),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(28),
                  border: AppBorders.subtle,
                  boxShadow: AppShadows.subtleCard,
                ),
                alignment: Alignment.center,
                child: HugeIcon(
                  icon: item.icon,
                  size: 22,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                item.label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTypography.subtitle.copyWith(
                  fontSize: 11.5,
                  color: AppColors.textQuickLabel,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
