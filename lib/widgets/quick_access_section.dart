import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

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
      label: 'Kirim',
      icon: HugeIcons.strokeRoundedMoneySend01,
    ),
    QuickAccessItemData(
      label: 'Terima',
      icon: HugeIcons.strokeRoundedDownload04,
    ),
    QuickAccessItemData(
      label: 'Tarik Tunai',
      icon: HugeIcons.strokeRoundedDollarCircle,
    ),
    QuickAccessItemData(
      label: 'Bayar Tagihan',
      icon: HugeIcons.strokeRoundedReceipt,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = screenWidth >= 960;
    final isTabletOrLarger = screenWidth >= 640;
    final columns = (isTabletOrLarger || screenWidth <= 330) ? 2 : 4;
    final gap = (screenWidth * 0.025).clamp(8.0, 16.0);
    final titleSize = (screenWidth * 0.038).clamp(15.0, 17.0);

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Text(
            'Akses Cepat',
            style: TextStyle(
              fontSize: titleSize,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        _buildGrid(columns: columns, gap: gap),
      ],
    );

    if (isDesktop) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.quickBoxBg,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.borderSubtle, width: 1),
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
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 82),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: double.infinity,
                height: 58,
                decoration: BoxDecoration(
                  color: AppColors.quickBoxBg,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.borderSubtle, width: 1),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x05141715),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: HugeIcon(
                  icon: item.icon,
                  size: 23,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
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
