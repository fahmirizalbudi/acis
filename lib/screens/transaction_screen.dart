import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../theme/app_theme.dart';

enum TxFilterType { all, income, expense }

class TxHistoryGroup {
  const TxHistoryGroup({
    required this.dateLabel,
    required this.items,
  });

  final String dateLabel;
  final List<WalletTransactionData> items;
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
  final ValueChanged<WalletTransactionData> onTransactionTap;

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  TxFilterType _activeFilter = TxFilterType.all;
  int? _selectedMonth;
  int? _selectedYear;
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

  List<WalletTransactionData> _periodTransactions() {
    return WalletDummyData.transactions.where((tx) {
      final matchesMonth =
          _selectedMonth == null || tx.month == _selectedMonth;
      final matchesYear = _selectedYear == null || tx.year == _selectedYear;
      return matchesMonth && matchesYear;
    }).toList();
  }

  List<TxHistoryGroup> _filteredGroups(
    List<WalletTransactionData> periodTransactions,
  ) {
    final query = _searchQuery.trim().toLowerCase();
    final groupedMap = <String, List<WalletTransactionData>>{};

    for (final tx in periodTransactions) {
      final matchesType = switch (_activeFilter) {
        TxFilterType.all => true,
        TxFilterType.income => tx.isIncome,
        TxFilterType.expense => !tx.isIncome,
      };
      final category = WalletDummyData.categoryById(tx.categoryId);
      final matchesQuery = query.isEmpty ||
          tx.title.toLowerCase().contains(query) ||
          category.name.toLowerCase().contains(query);

      if (matchesType && matchesQuery) {
        groupedMap.putIfAbsent(tx.dateGroup, () => []).add(tx);
      }
    }

    return groupedMap.entries
        .map((e) => TxHistoryGroup(dateLabel: e.key, items: e.value))
        .toList();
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

    final periodTx = _periodTransactions();
    final totalIncome = periodTx
        .where((t) => t.isIncome)
        .fold(0, (sum, t) => sum + t.amountValue);
    final totalSpending = periodTx
        .where((t) => !t.isIncome)
        .fold(0, (sum, t) => sum + t.amountValue);
    final filteredGroups = _filteredGroups(periodTx);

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
                      'Riwayat Transaksi',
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
                    label: 'Unduh Mutasi',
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
                  _SummaryCard(
                    screenWidth: screenWidth,
                    totalIncome: totalIncome,
                    totalSpending: totalSpending,
                  ),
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
                        'Tidak ada transaksi yang sesuai filter.',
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
    final availableYears = WalletDummyData.transactions
        .map((t) => t.year)
        .toSet()
        .toList()
      ..sort((a, b) => b.compareTo(a));

    final searchField = Container(
      constraints: widget.isDesktop
          ? const BoxConstraints(maxWidth: 340, minHeight: 46)
          : const BoxConstraints(minHeight: 46),
      decoration: BoxDecoration(
        color:
            _isSearchFocused ? AppColors.surfaceWhite : AppColors.quickBoxBg,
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
          hintText: 'Cari nama atau kategori...',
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
            label: 'Semua',
            isActive: _activeFilter == TxFilterType.all,
            onTap: () => setState(() => _activeFilter = TxFilterType.all),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Pemasukan',
            isActive: _activeFilter == TxFilterType.income,
            onTap: () => setState(() => _activeFilter = TxFilterType.income),
          ),
          const SizedBox(width: 8),
          _FilterPill(
            label: 'Pengeluaran',
            isActive: _activeFilter == TxFilterType.expense,
            onTap: () => setState(() => _activeFilter = TxFilterType.expense),
          ),
        ],
      ),
    );

    final periodFilters = Row(
      children: [
        Expanded(
          child: _PeriodDropdownPill<int>(
            label: _selectedMonth == null
                ? 'Semua Bulan'
                : WalletDummyData.monthNames[_selectedMonth]!,
            isActive: _selectedMonth != null,
            items: [
              const PopupMenuItem<int>(
                value: 0,
                child: Text('Semua Bulan'),
              ),
              for (final entry in WalletDummyData.monthNames.entries)
                PopupMenuItem<int>(
                  value: entry.key,
                  child: Text(entry.value),
                ),
            ],
            onSelected: (value) =>
                setState(() => _selectedMonth = value == 0 ? null : value),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _PeriodDropdownPill<int>(
            label: _selectedYear == null
                ? 'Semua Tahun'
                : _selectedYear.toString(),
            isActive: _selectedYear != null,
            items: [
              const PopupMenuItem<int>(
                value: 0,
                child: Text('Semua Tahun'),
              ),
              for (final year in availableYears)
                PopupMenuItem<int>(
                  value: year,
                  child: Text(year.toString()),
                ),
            ],
            onSelected: (value) =>
                setState(() => _selectedYear = value == 0 ? null : value),
          ),
        ),
      ],
    );

    if (widget.isDesktop) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: searchField,
                ),
              ),
              const SizedBox(width: 16),
              filterPills,
            ],
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: periodFilters,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        searchField,
        const SizedBox(height: 12),
        periodFilters,
        const SizedBox(height: 12),
        filterPills,
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.screenWidth,
    required this.totalIncome,
    required this.totalSpending,
  });

  final double screenWidth;
  final int totalIncome;
  final int totalSpending;

  @override
  Widget build(BuildContext context) {
    final padding = (screenWidth * 0.04).clamp(16.0, 22.0);
    final valueSize = (screenWidth * 0.036).clamp(13.5, 15.5);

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
      child: Column(
        children: [
          _SummaryBox(
            icon: HugeIcons.strokeRoundedArrowDownLeft01,
            iconBg: const Color(0xFFEDF7F1),
            iconColor: AppColors.accentDarkGreen,
            label: 'Total Pemasukan',
            value: '+Rp ${WalletDummyData.formatIdr(totalIncome)}',
            valueSize: valueSize,
          ),
          const SizedBox(height: 12),
          _SummaryBox(
            icon: HugeIcons.strokeRoundedArrowUpRight01,
            iconBg: AppColors.spendingBg,
            iconColor: AppColors.amountRed,
            label: 'Total Pengeluaran',
            value: '-Rp ${WalletDummyData.formatIdr(totalSpending)}',
            valueSize: valueSize,
          ),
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

class _PeriodDropdownPill<T> extends StatelessWidget {
  const _PeriodDropdownPill({
    required this.label,
    required this.isActive,
    required this.items,
    required this.onSelected,
  });

  final String label;
  final bool isActive;
  final List<PopupMenuEntry<T>> items;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<T>(
      onSelected: onSelected,
      itemBuilder: (context) => items,
      color: AppColors.surfaceWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(minHeight: 44),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFEEF4E6) : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: isActive ? AppColors.accentOlive : const Color(0xFFEAEDEB),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  HugeIcon(
                    icon: HugeIcons.strokeRoundedCalendar03,
                    size: 16,
                    color: isActive
                        ? AppColors.accentOlive
                        : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: isActive
                            ? AppColors.accentOlive
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            HugeIcon(
              icon: HugeIcons.strokeRoundedArrowDown01,
              size: 16,
              color:
                  isActive ? AppColors.accentOlive : AppColors.textSecondary,
            ),
          ],
        ),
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
  final ValueChanged<WalletTransactionData> onTransactionTap;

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

  final WalletTransactionData item;
  final bool isCard;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final category = WalletDummyData.categoryById(item.categoryId);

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
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: category.bgColor,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: HugeIcon(
                        icon: category.icon,
                        size: 20,
                        color: category.fgColor,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.title,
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
                            '${item.timeLabel} – ${category.name}',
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
                    item.formattedAmount,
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
}
