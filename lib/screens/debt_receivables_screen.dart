import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';

import '../data/debt_models.dart';
import '../data/wallet_dummy_data.dart';
import '../data/wallet_store.dart';
import '../theme/app_theme.dart';
import '../widgets/design_system.dart';

class DebtReceivablesScreen extends StatefulWidget {
  const DebtReceivablesScreen({
    super.key,
    required this.store,
    required this.type,
  });

  final WalletStore store;
  final DebtType type;

  @override
  State<DebtReceivablesScreen> createState() => _DebtReceivablesScreenState();
}

class _DebtReceivablesScreenState extends State<DebtReceivablesScreen> {
  DebtPaymentStatus? _selectedStatus;

  bool get _isDebt => widget.type == DebtType.debt;
  String get _title => _isDebt ? 'Hutang' : 'Piutang';

  String _formatDate(int ms) {
    final dt = DateTime.fromMillisecondsSinceEpoch(ms);
    final month = WalletDummyData.monthNames[dt.month] ?? '';
    final shortMonth = month.length >= 3 ? month.substring(0, 3) : month;
    return '${dt.day} $shortMonth ${dt.year}';
  }

  List<DebtRecordData> _allTypeRecords() {
    return widget.store.debtRecords
        .where((record) => record.type == widget.type)
        .toList();
  }

  List<DebtRecordData> _filteredRecords() {
    return widget.store.debtRecords.where((record) {
      final matchesType = record.type == widget.type;
      final matchesStatus =
          _selectedStatus == null || record.status == _selectedStatus;
      return matchesType && matchesStatus;
    }).toList();
  }

  Future<void> _openFilterSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.cardHero),
        ),
      ),
      builder: (sheetContext) {
        final bottomInset = MediaQuery.paddingOf(sheetContext).bottom;
        final options = <(DebtPaymentStatus?, String)>[
          (null, 'Semua Status'),
          (DebtPaymentStatus.unpaid, 'Belum Bayar'),
          (DebtPaymentStatus.partiallyPaid, 'Sebagian'),
          (DebtPaymentStatus.overdue, 'Jatuh Tempo'),
          (DebtPaymentStatus.paid, 'Lunas'),
        ];

        return Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.xl + bottomInset,
          ),
          child: SingleChildScrollView(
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
                Text(
                  'Filter Status $_title',
                  style: AppTypography.sectionTitle(
                    MediaQuery.sizeOf(sheetContext).width,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                for (final opt in options) ...[
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.listTile),
                    ),
                    tileColor: _selectedStatus == opt.$1
                        ? AppColors.accentOliveTint
                        : Colors.transparent,
                    title: Text(
                      opt.$2,
                      style: AppTypography.itemTitle.copyWith(
                        color: _selectedStatus == opt.$1
                            ? AppColors.accentOlive
                            : AppColors.textPrimary,
                      ),
                    ),
                    trailing: _selectedStatus == opt.$1
                        ? const HugeIcon(
                            icon: HugeIcons.strokeRoundedTick01,
                            size: 18,
                            color: AppColors.accentOlive,
                          )
                        : null,
                    onTap: () {
                      setState(() => _selectedStatus = opt.$1);
                      Navigator.of(sheetContext).pop();
                    },
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final screenWidth = mediaQuery.size.width;
    final topInset = mediaQuery.padding.top;
    final bottomInset = mediaQuery.padding.bottom;
    final isDesktop = screenWidth >= 960;

    return Scaffold(
      backgroundColor: isDesktop ? AppColors.bgOuter : AppColors.bgApp,
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          final typeRecords = _allTypeRecords();
          final records = _filteredRecords();
          final totalOutstanding = _isDebt
              ? widget.store.totalOutstandingDebt
              : widget.store.totalOutstandingReceivables;
          final activeCount = _isDebt
              ? widget.store.activeDebtCount
              : widget.store.activeReceivableCount;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppSizes.maxShellWidth,
              ),
              child: Padding(
                padding: EdgeInsets.only(
                  top: isDesktop ? AppSpacing.xxl : 0,
                ),
                child: Container(
                  decoration: isDesktop
                      ? BoxDecoration(
                          color: AppColors.bgApp,
                          borderRadius:
                              BorderRadius.circular(AppRadii.desktopShell),
                          boxShadow: AppShadows.desktopShell,
                        )
                      : const BoxDecoration(color: AppColors.bgApp),
                  clipBehavior: isDesktop ? Clip.antiAlias : Clip.none,
                  child: WalletBackdropPage(
                    screenWidth: screenWidth,
                    topInset: isDesktop ? 0 : topInset,
                    isDesktop: isDesktop,
                    bottomPadding: AppSpacing.xxxl + bottomInset,
                    onRefresh: widget.store.reloadFromDatabase,
                    header: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              HeaderCircleButton(
                                semanticLabel: 'Kembali',
                                icon: HugeIcons.strokeRoundedArrowLeft01,
                                onTap: () => Navigator.of(context).pop(),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Text(
                                  _title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: AppTypography.pageTitle(screenWidth),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        HeaderCircleButton(
                          semanticLabel: 'Filter Status',
                          icon: HugeIcons.strokeRoundedFilterHorizontal,
                          showBadgeDot: _selectedStatus != null,
                          onTap: _openFilterSheet,
                        ),
                      ],
                    ),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        HeroCardContainer(
                          screenWidth: screenWidth,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const CurrencyFlagPill(),
                                  Text(
                                    '$activeCount Aktif',
                                    style: AppTypography.caption.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.lg),
                              Text(
                                _isDebt
                                    ? 'Total Hutang Aktif'
                                    : 'Total Piutang Aktif',
                                style: AppTypography.subtitle,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Flexible(
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.baseline,
                                      textBaseline: TextBaseline.alphabetic,
                                      children: [
                                        const Text(
                                          'Rp',
                                          style: AppTypography.currencyPrefix,
                                        ),
                                        const SizedBox(width: 6),
                                        Flexible(
                                          child: Text(
                                            WalletDummyData.formatIdr(
                                              totalOutstanding,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style:
                                                AppTypography.balanceDisplay(
                                              screenWidth,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.md),
                                  PrimaryPillButton(
                                    label: _isDebt
                                        ? 'Catat Hutang'
                                        : 'Catat Piutang',
                                    leadingIcon: HugeIcons.strokeRoundedAdd01,
                                    onTap: () => _openRecordFormSheet(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        SectionHeader(
                          title: 'Daftar $_title',
                          screenWidth: screenWidth,
                          trailing: Text(
                            '${records.length} Catatan',
                            style: AppTypography.subtitle.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (typeRecords.isEmpty)
                          EmptyStateCard(
                            icon: HugeIcons.strokeRoundedReceipt,
                            title: _isDebt
                                ? 'Belum ada catatan hutang'
                                : 'Belum ada catatan piutang',
                            subtitle: _isDebt
                                ? 'Catat pinjamanmu secara terpisah dari saldo utama.'
                                : 'Catat piutang yang dipinjamkan secara terpisah dari saldo utama.',
                            actionLabel:
                                _isDebt ? 'Catat Hutang' : 'Catat Piutang',
                            onActionTap: () => _openRecordFormSheet(),
                          )
                        else if (records.isEmpty)
                          const EmptyStateCard(
                            icon: HugeIcons.strokeRoundedSearch01,
                            title: 'Tidak ada catatan yang sesuai filter',
                            subtitle:
                                'Ubah filter status dari menu kanan atas.',
                          )
                        else
                          for (var i = 0; i < records.length; i++) ...[
                            if (i > 0) const SizedBox(height: AppSpacing.md),
                            _DebtRecordCard(
                              record: records[i],
                              dueDateText: records[i].dueDateMs != null
                                  ? _formatDate(records[i].dueDateMs!)
                                  : null,
                              onTap: () => _openDetailSheet(records[i]),
                            ),
                          ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _openRecordFormSheet({DebtRecordData? existing}) async {
    final isEditing = existing != null;
    final personController =
        TextEditingController(text: existing?.personName ?? '');
    final amountController = TextEditingController(
      text: existing != null ? existing.originalAmount.toString() : '',
    );
    final noteController = TextEditingController(text: existing?.note ?? '');
    DateTime? selectedDueDate = existing?.dueDateMs != null
        ? DateTime.fromMillisecondsSinceEpoch(existing!.dueDateMs!)
        : null;
    String? errorText;

    await showModalBottomSheet<void>(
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
            final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
                MediaQuery.paddingOf(context).bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl + bottomInset,
              ),
              child: SingleChildScrollView(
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
                    Text(
                      isEditing ? 'Edit $_title' : 'Catat $_title',
                      style: AppTypography.sectionTitle(
                        MediaQuery.sizeOf(context).width,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _DebtInputField(
                      controller: personController,
                      label: _isDebt
                          ? 'Nama Pemberi Pinjaman'
                          : 'Nama Peminjam',
                      hint: 'Contoh: Budi Santoso',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DebtInputField(
                      controller: amountController,
                      label: 'Nominal Awal (Rp)',
                      hint: 'Contoh: 500000',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DebtInputField(
                      controller: noteController,
                      label: 'Catatan (Opsional)',
                      hint: 'Contoh: Pinjaman modal usaha',
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Text(
                      'Jatuh Tempo (Opsional)',
                      style: AppTypography.itemTitle,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Material(
                            color: AppColors.surfaceMuted,
                            borderRadius:
                                BorderRadius.circular(AppRadii.innerBox),
                            child: InkWell(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.innerBox),
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate:
                                      selectedDueDate ?? DateTime.now(),
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2035),
                                );
                                if (picked != null) {
                                  setSheetState(
                                    () => selectedDueDate = picked,
                                  );
                                }
                              },
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 46),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                ),
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  selectedDueDate != null
                                      ? _formatDate(
                                          selectedDueDate!
                                              .millisecondsSinceEpoch,
                                        )
                                      : 'Pilih tanggal jatuh tempo',
                                  style: AppTypography.itemTitle.copyWith(
                                    fontSize: 13.5,
                                    color: selectedDueDate != null
                                        ? AppColors.textPrimary
                                        : AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (selectedDueDate != null) ...[
                          const SizedBox(width: AppSpacing.sm),
                          TextButton(
                            onPressed: () =>
                                setSheetState(() => selectedDueDate = null),
                            child: const Text('Hapus'),
                          ),
                        ],
                      ],
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        errorText!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.amountRed,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryPillButton(
                      label: isEditing ? 'Simpan Perubahan' : 'Simpan Catatan',
                      onTap: () async {
                        final person = personController.text.trim();
                        final amount = int.tryParse(amountController.text) ?? 0;
                        if (person.isEmpty || amount <= 0) {
                          setSheetState(() {
                            errorText =
                                'Lengkapi nama dan nominal lebih dari 0.';
                          });
                          return;
                        }
                        if (isEditing && amount < existing.totalPaid) {
                          setSheetState(() {
                            errorText =
                                'Nominal tidak boleh lebih kecil dari total yang sudah dibayar.';
                          });
                          return;
                        }
                        if (isEditing) {
                          await widget.store.updateDebtRecord(
                            existing.copyWith(
                              type: widget.type,
                              personName: person,
                              originalAmount: amount,
                              note: noteController.text.trim(),
                              dueDateMs:
                                  selectedDueDate?.millisecondsSinceEpoch,
                              clearDueDate: selectedDueDate == null,
                            ),
                          );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          if (mounted) {
                            showAppToast(this.context, 'Catatan diperbarui');
                          }
                        } else {
                          await widget.store.addDebtRecord(
                            type: widget.type,
                            personName: person,
                            originalAmount: amount,
                            note: noteController.text,
                            dueDate: selectedDueDate,
                          );
                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }
                          if (mounted) {
                            showAppToast(this.context, 'Catatan disimpan');
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _openDetailSheet(DebtRecordData initialRecord) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceWhite,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadii.cardHero),
        ),
      ),
      builder: (sheetContext) {
        return AnimatedBuilder(
          animation: widget.store,
          builder: (context, _) {
            final record = widget.store.debtRecords.firstWhere(
              (r) => r.id == initialRecord.id,
              orElse: () => initialRecord,
            );
            final bottomInset = MediaQuery.paddingOf(context).bottom;
            final screenWidth = MediaQuery.sizeOf(context).width;
            final isPaid = record.remainingAmount == 0;

            return DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.78,
              minChildSize: 0.5,
              maxChildSize: 0.92,
              builder: (context, scrollController) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.xl,
                    AppSpacing.md,
                    AppSpacing.xl,
                    AppSpacing.xl + bottomInset,
                  ),
                  child: ListView(
                    controller: scrollController,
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
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  record.personName,
                                  style:
                                      AppTypography.sectionTitle(screenWidth),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  record.typeLabel,
                                  style: AppTypography.subtitle,
                                ),
                              ],
                            ),
                          ),
                          _StatusBadge(
                            status: record.status,
                            label: record.statusLabel,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceMuted,
                          borderRadius:
                              BorderRadius.circular(AppRadii.innerBox),
                        ),
                        child: Column(
                          children: [
                            _SheetDetailRow(
                              label: 'Nominal Awal',
                              value:
                                  'Rp ${WalletDummyData.formatIdr(record.originalAmount)}',
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _SheetDetailRow(
                              label: _isDebt
                                  ? 'Sudah Dibayar'
                                  : 'Sudah Diterima',
                              value:
                                  'Rp ${WalletDummyData.formatIdr(record.totalPaid)}',
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _SheetDetailRow(
                              label: 'Sisa Tagihan',
                              value:
                                  'Rp ${WalletDummyData.formatIdr(record.remainingAmount)}',
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _SheetDetailRow(
                              label: 'Tanggal Dibuat',
                              value: _formatDate(record.createdAtMs),
                            ),
                            if (record.dueDateMs != null) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _SheetDetailRow(
                                label: 'Jatuh Tempo',
                                value: _formatDate(record.dueDateMs!),
                              ),
                            ],
                            if (record.note.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.sm),
                              _SheetDetailRow(
                                label: 'Catatan',
                                value: record.note,
                              ),
                            ],
                          ],
                        ),
                      ),
                      if (!isPaid) ...[
                        const SizedBox(height: AppSpacing.lg),
                        PrimaryPillButton(
                          label: _isDebt
                              ? 'Catat Pembayaran'
                              : 'Catat Penerimaan',
                          onTap: () => _openPaymentSheet(record),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton(
                          onPressed: () async {
                            await widget.store.recordDebtPayment(
                              recordId: record.id,
                              amount: record.remainingAmount,
                              note: 'Pelunasan penuh',
                            );
                            if (mounted) {
                              showAppToast(
                                this.context,
                                'Catatan ditandai Lunas',
                              );
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(
                              double.infinity,
                              AppSizes.tapTarget,
                            ),
                            side: const BorderSide(
                              color: AppColors.accentOlive,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadii.pill),
                            ),
                          ),
                          child: Text(
                            'Tandai Lunas',
                            style: AppTypography.buttonLabel.copyWith(
                              color: AppColors.accentOlive,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      SectionHeader(
                        title: 'Riwayat Pembayaran',
                        screenWidth: screenWidth,
                      ),
                      if (record.payments.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                          child: Text(
                            'Belum ada pembayaran tercatat.',
                            style: AppTypography.subtitle,
                          ),
                        )
                      else
                        for (final pay in record.payments) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceMuted,
                              borderRadius:
                                  BorderRadius.circular(AppRadii.listTile),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        pay.formattedAmount,
                                        style: AppTypography.itemAmount,
                                      ),
                                      if (pay.note.isNotEmpty)
                                        Text(
                                          pay.note,
                                          style: AppTypography.caption,
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  _formatDate(pay.paidAtMs),
                                  style: AppTypography.caption,
                                ),
                              ],
                            ),
                          ),
                        ],
                      const SizedBox(height: AppSpacing.lg),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.of(sheetContext).pop();
                                _openRecordFormSheet(existing: record);
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(
                                  double.infinity,
                                  AppSizes.tapTarget,
                                ),
                                side: const BorderSide(
                                  color: AppColors.borderInput,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                              ),
                              child: Text(
                                'Edit',
                                style: AppTypography.buttonLabel.copyWith(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () async {
                                await widget.store.deleteDebtRecord(record.id);
                                if (sheetContext.mounted) {
                                  Navigator.of(sheetContext).pop();
                                }
                                if (mounted) {
                                  showAppToast(
                                    this.context,
                                    'Catatan dihapus',
                                  );
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                minimumSize: const Size(
                                  double.infinity,
                                  AppSizes.tapTarget,
                                ),
                                side: const BorderSide(
                                  color: AppColors.amountRed,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(AppRadii.pill),
                                ),
                              ),
                              child: Text(
                                'Hapus',
                                style: AppTypography.buttonLabel.copyWith(
                                  color: AppColors.amountRed,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Future<void> _openPaymentSheet(DebtRecordData record) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();
    String? errorText;

    await showModalBottomSheet<void>(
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
            final bottomInset = MediaQuery.viewInsetsOf(context).bottom +
                MediaQuery.paddingOf(context).bottom;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.xl + bottomInset,
              ),
              child: SingleChildScrollView(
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
                    Text(
                      _isDebt ? 'Catat Pembayaran' : 'Catat Penerimaan',
                      style: AppTypography.sectionTitle(
                        MediaQuery.sizeOf(context).width,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Sisa tagihan: Rp ${WalletDummyData.formatIdr(record.remainingAmount)}',
                      style: AppTypography.subtitle,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    _DebtInputField(
                      controller: amountController,
                      label: 'Nominal (Rp)',
                      hint: 'Contoh: 100000',
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _DebtInputField(
                      controller: noteController,
                      label: 'Catatan (Opsional)',
                      hint: 'Contoh: Cicilan 1',
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        errorText!,
                        style: AppTypography.caption.copyWith(
                          color: AppColors.amountRed,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    PrimaryPillButton(
                      label: 'Simpan Pembayaran',
                      onTap: () async {
                        final amount = int.tryParse(amountController.text) ?? 0;
                        if (amount <= 0) {
                          setSheetState(() {
                            errorText = 'Nominal harus lebih dari 0.';
                          });
                          return;
                        }
                        if (amount > record.remainingAmount) {
                          setSheetState(() {
                            errorText =
                                'Nominal tidak boleh melebihi sisa tagihan.';
                          });
                          return;
                        }
                        final ok = await widget.store.recordDebtPayment(
                          recordId: record.id,
                          amount: amount,
                          note: noteController.text,
                        );
                        if (ok && sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                          if (mounted) {
                            showAppToast(
                              this.context,
                              'Pembayaran Rp ${WalletDummyData.formatIdr(amount)} dicatat',
                            );
                          }
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _DebtRecordCard extends StatelessWidget {
  const _DebtRecordCard({
    required this.record,
    required this.dueDateText,
    required this.onTap,
  });

  final DebtRecordData record;
  final String? dueDateText;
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
          child: Row(
            children: [
              Container(
                width: AppSizes.listAvatar,
                height: AppSizes.listAvatar,
                decoration: BoxDecoration(
                  color: record.type == DebtType.debt
                      ? AppColors.spendingBg
                      : AppColors.incomeBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: HugeIcon(
                  icon: record.type == DebtType.debt
                      ? HugeIcons.strokeRoundedArrowUpRight01
                      : HugeIcons.strokeRoundedArrowDownLeft01,
                  size: 20,
                  color: record.type == DebtType.debt
                      ? AppColors.spendingIcon
                      : AppColors.accentDarkGreen,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            record.personName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.itemTitle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        _StatusBadge(
                          status: record.status,
                          label: record.statusLabel,
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      dueDateText != null
                          ? '${record.typeLabel} – Jatuh tempo $dueDateText'
                          : record.typeLabel,
                      style: AppTypography.mutedSubtitle,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Awal: Rp ${WalletDummyData.formatIdr(record.originalAmount)}',
                          style: AppTypography.caption,
                        ),
                        Text(
                          'Sisa: Rp ${WalletDummyData.formatIdr(record.remainingAmount)}',
                          style: AppTypography.itemAmount,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.label});

  final DebtPaymentStatus status;
  final String label;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (status) {
      DebtPaymentStatus.unpaid => (
          AppColors.surfaceMuted,
          AppColors.textSecondary,
        ),
      DebtPaymentStatus.partiallyPaid => (
          AppColors.accentOliveTint,
          AppColors.accentOlive,
        ),
      DebtPaymentStatus.paid => (
          AppColors.incomeBg,
          AppColors.accentDarkGreen,
        ),
      DebtPaymentStatus.overdue => (
          AppColors.spendingBg,
          AppColors.amountRed,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadii.pill),
      ),
      child: Text(
        label,
        style: AppTypography.caption.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: fg,
        ),
      ),
    );
  }
}

class _DebtInputField extends StatelessWidget {
  const _DebtInputField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTypography.itemTitle),
        const SizedBox(height: AppSpacing.sm),
        Container(
          constraints: const BoxConstraints(minHeight: 46),
          decoration: BoxDecoration(
            color: AppColors.surfaceMuted,
            borderRadius: BorderRadius.circular(AppRadii.innerBox),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            inputFormatters: inputFormatters,
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 13.5,
                color: AppColors.textMuted,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.md,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SheetDetailRow extends StatelessWidget {
  const _SheetDetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppTypography.subtitle),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: AppTypography.itemTitle,
          ),
        ),
      ],
    );
  }
}
