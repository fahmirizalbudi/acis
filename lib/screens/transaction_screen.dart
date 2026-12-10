import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/custom_marks.dart';

enum TxFilterType { all, income, expense }

enum TxHistoryAvatarType {
  initials,
  photo,
  amazonBrand,
  topupIcon,
  billIcon,
}

class TxHistoryItem {
  const TxHistoryItem({
    required this.name,
    required this.searchKeywords,
    required this.subtitle,
    required this.amount,
    required this.status,
    required this.isIncome,
    required this.avatarType,
    this.initials,
    this.initialsBgColor,
    this.imageUrl,
  });

  final String name;
  final String searchKeywords;
  final String subtitle;
  final String amount;
  final String status;
  final bool isIncome;
  final TxHistoryAvatarType avatarType;
  final String? initials;
  final Color? initialsBgColor;
  final String? imageUrl;
}

class TxHistoryGroup {
  const TxHistoryGroup({
    required this.dateLabel,
    required this.items,
  });

  final String dateLabel;
  final List<TxHistoryItem> items;
}

class TransactionHistoryView extends StatefulWidget {
  const TransactionHistoryView({
    super.key,
    required this.screenWidth,
    required this.topInset,
    required this.isDesktop,
    required this.onDownloadTap,
    required this.onTransactionTap,
  });

  final double screenWidth;
  final double topInset;
  final bool isDesktop;
  final VoidCallback onDownloadTap;
  final ValueChanged<TxHistoryItem> onTransactionTap;

  static const List<TxHistoryGroup> groups = [
    TxHistoryGroup(
      dateLabel: 'Today • Aug 15, 2025',
      items: [
        TxHistoryItem(
          name: 'Armando Broja',
          searchKeywords: 'armando broja transfer receive',
          subtitle: '11:40 AM • Transfer',
          amount: '+\$350.00',
          status: 'Receive',
          isIncome: true,
          avatarType: TxHistoryAvatarType.initials,
          initials: 'AB',
          initialsBgColor: AppColors.initialsAvatarBg,
        ),
        TxHistoryItem(
          name: 'Amanda G.',
          searchKeywords: 'amanda g. send money paid',
          subtitle: '11:55 AM • Send Money',
          amount: '-\$100.00',
          status: 'Paid',
          isIncome: false,
          avatarType: TxHistoryAvatarType.photo,
          initials: 'AG',
          imageUrl:
              'https://images.unsplash.com/photo-1438761681033-6461ffad8d80?auto=format&fit=crop&w=150&q=80',
        ),
        TxHistoryItem(
          name: 'Amazon Shopping',
          searchKeywords: 'amazon shopping e-commerce paid',
          subtitle: '1:30 PM • E-Commerce',
          amount: '-\$96.00',
          status: 'Paid',
          isIncome: false,
          avatarType: TxHistoryAvatarType.amazonBrand,
        ),
      ],
    ),
    TxHistoryGroup(
      dateLabel: 'Yesterday • Aug 14, 2025',
      items: [
        TxHistoryItem(
          name: 'BCA Virtual Account',
          searchKeywords: 'bca virtual account top up receive',
          subtitle: '04:15 PM • Top Up',
          amount: '+\$900.00',
          status: 'Receive',
          isIncome: true,
          avatarType: TxHistoryAvatarType.topupIcon,
        ),
        TxHistoryItem(
          name: 'PLN Electricity Bill',
          searchKeywords: 'pln electricity bill pay bills paid',
          subtitle: '09:20 AM • Pay Bills',
          amount: '-\$145.00',
          status: 'Paid',
          isIncome: false,
          avatarType: TxHistoryAvatarType.billIcon,
        ),
        TxHistoryItem(
          name: 'Starbucks Reserve',
          searchKeywords: 'starbucks coffee reserve qris payment paid',
          subtitle: '08:05 AM • QRIS Payment',
          amount: '-\$145.00',
          status: 'Paid',
          isIncome: false,
          avatarType: TxHistoryAvatarType.initials,
          initials: 'SB',
          initialsBgColor: AppColors.accentDarkGreen,
        ),
      ],
    ),
  ];

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  TxFilterType _activeFilter = TxFilterType.all;
  String _searchQuery = '';
  bool _isSearchFocused = false;

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      if (mounted) {
        setState(() => _isSearchFocused = _searchFocusNode.hasFocus);
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  List<TxHistoryGroup> _filteredGroups() {
    final query = _searchQuery.trim().toLowerCase();
    final result = <TxHistoryGroup>[];

    for (final group in TransactionHistoryView.groups) {
      final matched = group.items.where((item) {
        final matchesType = switch (_activeFilter) {
          TxFilterType.all => true,
          TxFilterType.income => item.isIncome,
          TxFilterType.expense => !item.isIncome,
        };
        final matchesQuery = query.isEmpty ||
            item.name.toLowerCase().contains(query) ||
            item.searchKeywords.contains(query);
        return matchesType && matchesQuery;
      }).toList();

      if (matched.isNotEmpty) {
        result.add(TxHistoryGroup(dateLabel: group.dateLabel, items: matched));
      }
    }

    return result;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = widget.screenWidth;
    final horizontalPad = (screenWidth * 0.04).clamp(16.0, 32.0);
    final headerTopPad =
        widget.topInset + (screenWidth * 0.04).clamp(20.0, 28.0);
    final overlapAmount = (screenWidth * 0.13).clamp(96.0, 112.0);
    final backdropBottomExtra = (screenWidth * 0.03).clamp(16.0, 24.0);
    final sectionGap = (screenWidth * 0.035).clamp(18.0, 24.0);
    final titleSize = (screenWidth * 0.045).clamp(18.0, 22.0);

    final filteredGroups = _filteredGroups();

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
                      'Transaction History',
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
                    label: 'Download Statement',
                    child: Material(
                      color: AppColors.surfaceWhite,
                      shape: CircleBorder(
                        side: BorderSide(
                          color: AppColors.textPrimary.withValues(alpha: 0.04),
                          width: 1,
                        ),
                      ),
                      child: InkWell(
                        onTap: widget.onDownloadTap,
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
                            icon: HugeIcons.strokeRoundedDownload01,
                            size: 20,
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
                  _SummaryCard(screenWidth: screenWidth),
                  SizedBox(height: sectionGap),
                  _buildControls(screenWidth),
                  SizedBox(height: sectionGap),
                  if (filteredGroups.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: 36,
                        horizontal: 16,
                      ),
                      child: Text(
                        'No transactions match your filter.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    for (var i = 0; i < filteredGroups.length; i++) ...[
                      if (i > 0) SizedBox(height: sectionGap),
                      _TransactionGroupSection(
                        group: filteredGroups[i],
                        screenWidth: screenWidth,
                        onTransactionTap: widget.onTransactionTap,
                      ),
                    ],
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: widget.isDesktop ? 36 : 16),
      ],
    );
  }

  Widget _buildControls(double screenWidth) {
    final searchField = Container(
      constraints: widget.isDesktop
          ? const BoxConstraints(maxWidth: 340, minHeight: 46)
          : const BoxConstraints(minHeight: 46),
      decoration: BoxDecoration(
        color: _isSearchFocused
            ? AppColors.surfaceWhite
            : AppColors.quickBoxBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: _isSearchFocused
              ? AppColors.accentOlive
              : const Color(0xFFEAEDEB),
          width: 1,
        ),
      ),
      child: TextField(
        controller: _searchController,
        focusNode: _searchFocusNode,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: const TextStyle(
          fontSize: 13.5,
          color: AppColors.textPrimary,
        ),
        decoration: const InputDecoration(
          hintText: 'Search name or merchant...',
          hintStyle: TextStyle(
            fontSize: 13.5,
            color: AppColors.textMuted,
          ),
          prefixIcon: Padding(
            padding: EdgeInsets.only(left: 14, right: 8),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              size: 19,
              color: AppColors.textMuted,
            ),
          ),
          prefixIconConstraints: BoxConstraints(minWidth: 42, minHeight: 46),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
    );

    final filterPills = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _FilterPill(
            label: 'All',
            isActive: _activeFilter == TxFilterType.all,
            onTap: () => setState(() => _activeFilter = TxFilterType.all),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Income',
            isActive: _activeFilter == TxFilterType.income,
            onTap: () => setState(() => _activeFilter = TxFilterType.income),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Expense',
            isActive: _activeFilter == TxFilterType.expense,
            onTap: () => setState(() => _activeFilter = TxFilterType.expense),
          ),
        ],
      ),
    );

    if (widget.isDesktop) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Align(alignment: Alignment.centerLeft, child: searchField)),
          const SizedBox(width: 16),
          filterPills,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        searchField,
        const SizedBox(height: 12),
        filterPills,
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.screenWidth});

  final double screenWidth;

  @override
  Widget build(BuildContext context) {
    final padding = (screenWidth * 0.04).clamp(16.0, 22.0);
    final valueSize = (screenWidth * 0.036).clamp(13.5, 15.5);
    final stackSingle = screenWidth <= 340;

    final incomeBox = _SummaryBox(
      icon: HugeIcons.strokeRoundedArrowDownLeft01,
      iconBg: const Color(0xFFEDF7F1),
      iconColor: AppColors.accentDarkGreen,
      label: 'Total Income',
      value: '+\$1,250.00',
      valueSize: valueSize,
    );

    final expenseBox = _SummaryBox(
      icon: HugeIcons.strokeRoundedArrowUpRight01,
      iconBg: AppColors.spendingBg,
      iconColor: AppColors.amountRed,
      label: 'Total Spending',
      value: '-\$486.00',
      valueSize: valueSize,
    );

    return Container(
      padding: EdgeInsets.all(padding),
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
      child: stackSingle
          ? Column(
              children: [
                incomeBox,
                const SizedBox(height: 14),
                expenseBox,
              ],
            )
          : Row(
              children: [
                Expanded(child: incomeBox),
                const SizedBox(width: 14),
                Expanded(child: expenseBox),
              ],
            ),
    );
  }
}

class _SummaryBox extends StatelessWidget {
  const _SummaryBox({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.value,
    required this.valueSize,
  });

  final List<List<dynamic>> icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String value;
  final double valueSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.quickBoxBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSubtle, width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: iconBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: HugeIcon(icon: icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: valueSize,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isActive ? AppColors.accentOlive : AppColors.surfaceWhite,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color:
                  isActive ? AppColors.accentOlive : const Color(0xFFEAEDEB),
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color:
                  isActive ? AppColors.surfaceWhite : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _TransactionGroupSection extends StatelessWidget {
  const _TransactionGroupSection({
    required this.group,
    required this.screenWidth,
    required this.onTransactionTap,
  });

  final TxHistoryGroup group;
  final double screenWidth;
  final ValueChanged<TxHistoryItem> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final isDesktop = screenWidth >= 960;
    final isTablet = screenWidth >= 640 && screenWidth < 960;
    final columns = isDesktop ? 3 : (isTablet ? 2 : 1);
    final gap = isDesktop ? 14.0 : (isTablet ? 12.0 : 10.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            group.dateLabel,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textSecondary,
              letterSpacing: 0.12,
            ),
          ),
        ),
        if (columns == 1)
          Column(
            children: [
              for (var i = 0; i < group.items.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _TxHistoryTile(
                  item: group.items[i],
                  isCard: false,
                  onTap: () => onTransactionTap(group.items[i]),
                ),
              ],
            ],
          )
        else
          _buildGrid(columns: columns, gap: gap),
      ],
    );
  }

  Widget _buildGrid({required int columns, required double gap}) {
    final rows = <Widget>[];
    for (var i = 0; i < group.items.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < columns; j++) {
        final index = i + j;
        if (j > 0) rowChildren.add(SizedBox(width: gap));
        if (index < group.items.length) {
          final item = group.items[index];
          rowChildren.add(
            Expanded(
              child: _TxHistoryTile(
                item: item,
                isCard: true,
                onTap: () => onTransactionTap(item),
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

class _TxHistoryTile extends StatelessWidget {
  const _TxHistoryTile({
    required this.item,
    required this.isCard,
    required this.onTap,
  });

  final TxHistoryItem item;
  final bool isCard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isCard ? AppColors.surfaceWhite : Colors.transparent,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        hoverColor: const Color(0xFFF8FAF9),
        child: Container(
          constraints: const BoxConstraints(minHeight: 60),
          padding: EdgeInsets.symmetric(
            horizontal: isCard ? 14 : 10,
            vertical: isCard ? 12 : 8,
          ),
          decoration: isCard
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
                            item.subtitle,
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
                      color: item.isIncome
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
      case TxHistoryAvatarType.initials:
        return Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: item.initialsBgColor ?? AppColors.initialsAvatarBg,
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
      case TxHistoryAvatarType.photo:
        return NetworkOrInitialsAvatar(
          imageUrl: item.imageUrl ?? '',
          initials: item.initials ?? '',
          size: 44,
          backgroundColor: const Color(0xFFECEFEE),
        );
      case TxHistoryAvatarType.amazonBrand:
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
      case TxHistoryAvatarType.topupIcon:
        return Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: Color(0xFFEEF4E6),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedWallet02,
            size: 21,
            color: AppColors.accentOlive,
          ),
        );
      case TxHistoryAvatarType.billIcon:
        return Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            color: AppColors.savedBg,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const HugeIcon(
            icon: HugeIcons.strokeRoundedFlash,
            size: 21,
            color: AppColors.savedIcon,
          ),
        );
    }
  }
}
