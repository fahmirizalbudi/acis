import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';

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
    required this.store,
    required this.screenWidth,
    required this.topInset,
    required this.isDesktop,
    required this.bottomPadding,
    required this.onDownloadTap,
    required this.onTransactionTap,
    this.onRefresh,
  });

  final WalletStore store;
  final double screenWidth;
  final double topInset;
  final bool isDesktop;
  final double bottomPadding;
  final VoidCallback onDownloadTap;
  final ValueChanged<WalletTransactionData> onTransactionTap;
  final Future<void> Function()? onRefresh;

  @override
  State<TransactionHistoryView> createState() => _TransactionHistoryViewState();
}

class _TransactionHistoryViewState extends State<TransactionHistoryView> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  TxFilterType _activeFilter = TxFilterType.all;
  int? _selectedMonth = DateTime.now().month;
  int? _selectedYear = DateTime.now().year;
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
    final groupedMap = <String, List<WalletTransactionData>>{};

    for (final tx in widget.store.transactions) {
      final matchesMonth =
          _selectedMonth == null || tx.month == _selectedMonth;
      final matchesYear = _selectedYear == null || tx.year == _selectedYear;
      final matchesType = switch (_activeFilter) {
        TxFilterType.all => true,
        TxFilterType.income => tx.isIncome,
        TxFilterType.expense => !tx.isIncome,
      };
      final category = widget.store.categoryById(tx.categoryId);
      final matchesQuery = query.isEmpty ||
          tx.title.toLowerCase().contains(query) ||
          category.name.toLowerCase().contains(query);

      if (matchesMonth && matchesYear && matchesType && matchesQuery) {
        groupedMap.putIfAbsent(tx.dateGroup, () => []).add(tx);
      }
    }

    return groupedMap.entries
        .map((e) => TxHistoryGroup(dateLabel: e.key, items: e.value))
        .toList();
  }

  void _openPeriodFilterSheet() {
    final yearSet = widget.store.transactions.map((t) => t.year).toSet()
      ..add(DateTime.now().year);
    if (_selectedYear != null) {
      yearSet.add(_selectedYear!);
    }
    final availableYears = yearSet.toList()..sort((a, b) => b.compareTo(a));

    int? tempMonth = _selectedMonth;
    int? tempYear = _selectedYear;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.cardHero),
        ),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final bottomInset = MediaQuery.paddingOf(context).bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl + bottomInset,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.borderInput,
                        borderRadius: BorderRadius.circular(AppRadii.pill),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Filter Periode',
                        style: AppTypography.sectionTitle(widget.screenWidth),
                      ),
                      TextButton(
                        onPressed: () {
                          setSheetState(() {
                            tempMonth = null;
                            tempYear = null;
                          });
                        },
                        child: Text(
                          'Reset',
                          style: AppTypography.buttonLabel.copyWith(
                            color: AppColors.accentDarkGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Bulan', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdownField<int>(
                    value: tempMonth ?? 0,
                    items: [
                      const DropdownMenuItem<int>(
                        value: 0,
                        child: Text('Semua Bulan'),
                      ),
                      for (final entry in WalletDummyData.monthNames.entries)
                        DropdownMenuItem<int>(
                          value: entry.key,
                          child: Text(entry.value),
                        ),
                    ],
                    onChanged: (value) {
                      setSheetState(
                        () => tempMonth = (value == null || value == 0)
                            ? null
                            : value,
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('Tahun', style: AppTypography.itemTitle),
                  const SizedBox(height: AppSpacing.sm),
                  _SheetDropdownField<int>(
                    value: tempYear ?? 0,
                    items: [
                      const DropdownMenuItem<int>(
                        value: 0,
                        child: Text('Semua Tahun'),
                      ),
                      for (final year in availableYears)
                        DropdownMenuItem<int>(
                          value: year,
                          child: Text(year.toString()),
                        ),
                    ],
                    onChanged: (value) {
                      setSheetState(
                        () => tempYear = (value == null || value == 0)
                            ? null
                            : value,
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  PrimaryPillButton(
                    label: 'Terapkan Filter',
                    onTap: () {
                      setState(() {
                        _selectedMonth = tempMonth;
                        _selectedYear = tempYear;
                      });
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = widget.screenWidth;
    final filteredGroups = _filteredGroups();
    final hasPeriodFilter = _selectedMonth != null || _selectedYear != null;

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
              'Riwayat Transaksi',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.pageTitle(screenWidth),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HeaderCircleButton(
                semanticLabel: 'Filter Bulan dan Tahun',
                icon: HugeIcons.strokeRoundedCalendar03,
                showBadgeDot: hasPeriodFilter,
                onTap: _openPeriodFilterSheet,
              ),
              const SizedBox(width: AppSpacing.sm),
              HeaderCircleButton(
                semanticLabel: 'Unduh Mutasi',
                icon: HugeIcons.strokeRoundedDownload01,
                onTap: widget.onDownloadTap,
              ),
            ],
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MonthlyAnalyticsCard(
            transactions: widget.store.transactions,
            screenWidth: screenWidth,
            selectedYear: _selectedYear ??
                (widget.store.transactions.isNotEmpty
                    ? widget.store.transactions
                        .map((t) => t.year)
                        .reduce((a, b) => a > b ? a : b)
                    : DateTime.now().year),
            selectedMonth: _selectedMonth,
            onMonthTap: (month) {
              setState(() {
                _selectedMonth = _selectedMonth == month ? null : month;
              });
            },
          ),
          const SizedBox(height: AppSpacing.xxl),
          _buildControls(),
          const SizedBox(height: AppSpacing.xxl),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: widget.store.transactions.isEmpty
                ? const EmptyStateCard(
                    key: ValueKey<String>('empty-all-tx'),
                    icon: HugeIcons.strokeRoundedArrowDataTransferHorizontal,
                    title: 'Belum ada riwayat transaksi',
                    subtitle:
                        'Transaksi yang kamu catat dari Beranda atau Scan QR akan muncul di sini.',
                  )
                : filteredGroups.isEmpty
                    ? const EmptyStateCard(
                        key: ValueKey<String>('empty-filter-tx'),
                        icon: HugeIcons.strokeRoundedSearch01,
                        title: 'Tidak ada transaksi yang sesuai filter',
                        subtitle:
                            'Coba ubah kata kunci pencarian atau filter periode.',
                      )
                    : Column(
                    key: ValueKey<String>(
                      '${_activeFilter.name}-$_selectedMonth-$_selectedYear-${filteredGroups.length}',
                    ),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < filteredGroups.length; i++) ...[
                        if (i > 0) const SizedBox(height: AppSpacing.xxl),
                        _TransactionGroupSection(
                          store: widget.store,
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
    );
  }

  Widget _buildControls() {
    final searchField = Container(
      constraints: widget.isDesktop
          ? const BoxConstraints(maxWidth: 340, minHeight: 46)
          : const BoxConstraints(minHeight: 46),
      decoration: BoxDecoration(
        color:
            _isSearchFocused ? AppColors.surfaceWhite : AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: Border.all(
          color: _isSearchFocused
              ? AppColors.accentOlive
              : AppColors.borderInput,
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
            padding: EdgeInsets.only(left: 14, right: AppSpacing.sm),
            child: HugeIcon(
              icon: HugeIcons.strokeRoundedSearch01,
              size: 19,
              color: AppColors.textMuted,
            ),
          ),
          prefixIconConstraints: BoxConstraints(minWidth: 42, minHeight: 46),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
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
          const SizedBox(width: AppSpacing.sm),
          _FilterPill(
            label: 'Pemasukan',
            isActive: _activeFilter == TxFilterType.income,
            onTap: () => setState(() => _activeFilter = TxFilterType.income),
          ),
          const SizedBox(width: AppSpacing.sm),
          _FilterPill(
            label: 'Pengeluaran',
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
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: searchField,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          filterPills,
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        searchField,
        const SizedBox(height: AppSpacing.md),
        filterPills,
      ],
    );
  }
}

class _MonthlyAnalyticsCard extends StatelessWidget {
  const _MonthlyAnalyticsCard({
    required this.transactions,
    required this.screenWidth,
    required this.selectedYear,
    required this.selectedMonth,
    required this.onMonthTap,
  });

  final List<WalletTransactionData> transactions;
  final double screenWidth;
  final int selectedYear;
  final int? selectedMonth;
  final ValueChanged<int> onMonthTap;

  static const Map<int, String> _shortMonthNames = {
    1: 'Jan',
    2: 'Feb',
    3: 'Mar',
    4: 'Apr',
    5: 'Mei',
    6: 'Jun',
    7: 'Jul',
    8: 'Agu',
    9: 'Sep',
    10: 'Okt',
    11: 'Nov',
    12: 'Des',
  };

  @override
  Widget build(BuildContext context) {
    final anchorMonth = selectedMonth ?? DateTime.now().month;
    final months = anchorMonth <= 6
        ? const [1, 2, 3, 4, 5, 6]
        : const [7, 8, 9, 10, 11, 12];

    final incomeByMonth = <int, int>{};
    final expenseByMonth = <int, int>{};
    var maxValue = 1;

    for (final m in months) {
      var inc = 0;
      var exp = 0;
      for (final tx in transactions) {
        if (tx.year == selectedYear && tx.month == m) {
          if (tx.isIncome) {
            inc += tx.amountValue;
          } else {
            exp += tx.amountValue;
          }
        }
      }
      incomeByMonth[m] = inc;
      expenseByMonth[m] = exp;
      if (inc > maxValue) maxValue = inc;
      if (exp > maxValue) maxValue = exp;
    }

    final activeMonth = selectedMonth != null && months.contains(selectedMonth)
        ? selectedMonth!
        : months.last;
    final activeIncome = incomeByMonth[activeMonth] ?? 0;
    final activeExpense = expenseByMonth[activeMonth] ?? 0;
    final activeMonthName = WalletDummyData.monthNames[activeMonth] ?? '';

    return HeroCardContainer(
      screenWidth: screenWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Analitik Bulanan',
                    style: AppTypography.itemTitle,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Tahun $selectedYear',
                    style: AppTypography.caption,
                  ),
                ],
              ),
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _LegendDot(
                    color: AppColors.accentDarkGreen,
                    label: 'Masuk',
                  ),
                  SizedBox(width: AppSpacing.md),
                  _LegendDot(
                    color: AppColors.amountRed,
                    label: 'Keluar',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 118,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final m in months)
                  Expanded(
                    child: _MonthBarColumn(
                      label: _shortMonthNames[m] ?? '',
                      income: incomeByMonth[m] ?? 0,
                      expense: expenseByMonth[m] ?? 0,
                      maxValue: maxValue,
                      isSelected: m == activeMonth,
                      onTap: () => onMonthTap(m),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadii.innerBox),
              border: AppBorders.subtle,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$activeMonthName $selectedYear',
                  style: AppTypography.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                Flexible(
                  child: Text(
                    '+Rp ${WalletDummyData.formatIdr(activeIncome)} – -Rp ${WalletDummyData.formatIdr(activeExpense)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTypography.caption.copyWith(
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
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

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: AppTypography.caption),
      ],
    );
  }
}

class _MonthBarColumn extends StatelessWidget {
  const _MonthBarColumn({
    required this.label,
    required this.income,
    required this.expense,
    required this.maxValue,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final int income;
  final int expense;
  final int maxValue;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const maxBarHeight = 84.0;
    final incomeHeight = income == 0
        ? 4.0
        : (income / maxValue * maxBarHeight).clamp(6.0, maxBarHeight);
    final expenseHeight = expense == 0
        ? 4.0
        : (expense / maxValue * maxBarHeight).clamp(6.0, maxBarHeight);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.accentOliveTint
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 8,
                  height: incomeHeight,
                  decoration: BoxDecoration(
                    color: income == 0
                        ? AppColors.borderInput
                        : AppColors.accentDarkGreen,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
                const SizedBox(width: 4),
                AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutCubic,
                  width: 8,
                  height: expenseHeight,
                  decoration: BoxDecoration(
                    color: expense == 0
                        ? AppColors.borderInput
                        : AppColors.amountRed,
                    borderRadius: BorderRadius.circular(AppRadii.pill),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: AppTypography.caption.copyWith(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? AppColors.accentDarkGreen
                    : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SheetDropdownField<T> extends StatelessWidget {
  const _SheetDropdownField({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        border: AppBorders.input,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(AppRadii.innerBox),
          icon: const HugeIcon(
            icon: HugeIcons.strokeRoundedArrowDown01,
            size: 18,
            color: AppColors.textSecondary,
          ),
          style: AppTypography.itemTitle.copyWith(fontSize: 13.5),
          items: items,
          onChanged: onChanged,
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
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadii.pill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.pill),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          decoration: BoxDecoration(
            color: isActive ? AppColors.accentOlive : AppColors.surfaceWhite,
            borderRadius: BorderRadius.circular(AppRadii.pill),
            border: Border.all(
              color: isActive ? AppColors.accentOlive : AppColors.borderInput,
              width: 1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppTypography.buttonLabel.copyWith(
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
    required this.store,
    required this.group,
    required this.screenWidth,
    required this.onTransactionTap,
  });

  final WalletStore store;
  final TxHistoryGroup group;
  final double screenWidth;
  final ValueChanged<WalletTransactionData> onTransactionTap;

  @override
  Widget build(BuildContext context) {
    final isDesktop = screenWidth >= 960;
    final isTablet = screenWidth >= 640 && screenWidth < 960;
    final columns = isDesktop ? 3 : (isTablet ? 2 : 1);
    final gap = isDesktop ? 14.0 : (isTablet ? AppSpacing.md : 10.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: Text(
            group.dateLabel,
            style: AppTypography.subtitle.copyWith(
              fontWeight: FontWeight.w700,
              letterSpacing: 0.12,
            ),
          ),
        ),
        if (columns == 1)
          Column(
            children: [
              for (var i = 0; i < group.items.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                TransactionListTile(
                  item: group.items[i],
                  category: store.categoryById(group.items[i].categoryId),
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
              child: TransactionListTile(
                item: item,
                category: store.categoryById(item.categoryId),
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
