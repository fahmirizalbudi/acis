import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'custom_marks.dart';

enum TransactionAvatarType { initials, photo, amazonBrand }

class TransactionItemData {
  const TransactionItemData({
    required this.name,
    required this.timestamp,
    required this.amount,
    required this.status,
    required this.isPositive,
    required this.avatarType,
    this.initials,
    this.imageUrl,
  });

  final String name;
  final String timestamp;
  final String amount;
  final String status;
  final bool isPositive;
  final TransactionAvatarType avatarType;
  final String? initials;
  final String? imageUrl;
}

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({
    super.key,
    required this.screenWidth,
    required this.onSeeAllTap,
    required this.onTransactionTap,
  });

  final double screenWidth;
  final VoidCallback onSeeAllTap;
  final ValueChanged<TransactionItemData> onTransactionTap;

  static const List<TransactionItemData> items = [
    TransactionItemData(
      name: 'Armando Broja',
      timestamp: 'Aug 15, 2025 • 11:40 AM',
      amount: '+\$350.00',
      status: 'Receive',
      isPositive: true,
      avatarType: TransactionAvatarType.initials,
      initials: 'AB',
    ),
    TransactionItemData(
      name: 'Amanda G.',
      timestamp: 'Aug 15, 2025 • 11:55 AM',
      amount: '-\$100.00',
      status: 'Paid',
      isPositive: false,
      avatarType: TransactionAvatarType.photo,
      initials: 'AG',
      imageUrl:
          'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&w=150&q=80',
    ),
    TransactionItemData(
      name: 'Amazon Shopping',
      timestamp: 'Aug 15, 2025 • 1:30 PM',
      amount: '-\$96.00',
      status: 'Paid',
      isPositive: false,
      avatarType: TransactionAvatarType.amazonBrand,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = screenWidth >= 960;
    final titleSize = (screenWidth * 0.038).clamp(15.0, 17.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Recent Transaction',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: titleSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                child: InkWell(
                  onTap: onSeeAllTap,
                  borderRadius: BorderRadius.circular(8),
                  hoverColor: const Color(0xFFEEF5F1),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'See All',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.accentDarkGreen,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(
                            FluentIcons.arrow_right_16_regular,
                            size: 15,
                            color: AppColors.accentDarkGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (isDesktop)
          Row(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(width: 14),
                Expanded(
                  child: _TransactionTile(
                    item: items[i],
                    isDesktopCard: true,
                    onTap: () => onTransactionTap(items[i]),
                  ),
                ),
              ],
            ],
          )
        else
          Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _TransactionTile(
                  item: items[i],
                  isDesktopCard: false,
                  onTap: () => onTransactionTap(items[i]),
                ),
              ],
            ],
          ),
      ],
    );
  }
}

class _TransactionTile extends StatelessWidget {
  const _TransactionTile({
    required this.item,
    required this.isDesktopCard,
    required this.onTap,
  });

  final TransactionItemData item;
  final bool isDesktopCard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDesktopCard ? AppColors.surfaceWhite : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        hoverColor: const Color(0xFFF8FAF9),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: EdgeInsets.symmetric(
            horizontal: isDesktopCard ? 14 : 8,
            vertical: isDesktopCard ? 14 : 6,
          ),
          decoration: isDesktopCard
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderSubtle, width: 1),
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    _buildAvatar(),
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
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.timestamp,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11.5,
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
                    item.amount,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: item.isPositive
                          ? AppColors.textPrimary
                          : AppColors.amountRed,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.status,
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

  Widget _buildAvatar() {
    switch (item.avatarType) {
      case TransactionAvatarType.initials:
        return Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.initialsAvatarBg,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Text(
            item.initials ?? '',
            style: const TextStyle(
              color: AppColors.surfaceWhite,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        );
      case TransactionAvatarType.photo:
        return NetworkOrInitialsAvatar(
          imageUrl: item.imageUrl ?? '',
          initials: item.initials ?? '',
          size: 44,
          backgroundColor: const Color(0xFFECEFEE),
        );
      case TransactionAvatarType.amazonBrand:
        return Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.surfaceWhite,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFEEF0EF), width: 1),
          ),
          alignment: Alignment.center,
          child: const AmazonLogoMark(size: 24),
        );
    }
  }
}
